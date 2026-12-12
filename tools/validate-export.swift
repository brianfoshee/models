// Validate STL, OpenSCAD 3MF and Bambu Studio plate exports in millimetres, independently of print orientation.
// Usage: swift -O tools/validate-export.swift [--json] <file.stl|file.3mf> ...
import Foundation
import simd

struct Invalid: Error, CustomStringConvertible {
  let description: String
  init(_ message: String) { description = message }
}

typealias Point = SIMD3<Double>

struct Summary: Encodable {
  var member: String?
  var transform: [SIMD4<Double>]?
  var low = Point(repeating: .infinity)
  var high = Point(repeating: -.infinity)
  var triangles = 0

  mutating func include(_ p: Point) {
    low = min(low, p)
    high = max(high, p)
  }
}

// Each undirected edge of a closed mesh must occur twice, in opposite directions.
struct Mesh {
  var points: [Point] = []
  var faces = Set<SIMD3<Int>>()
  var edges: [SIMD2<Int>: (count: Int, balance: Int)] = [:]
  var volume6 = 0.0
  var summary = Summary()

  mutating func vertex(_ p: Point) throws {
    guard p.x.isFinite, p.y.isFinite, p.z.isFinite else { throw Invalid("non-finite vertex") }
    points.append(p)
  }

  mutating func triangle(_ a: Int, _ b: Int, _ c: Int) throws {
    guard [a, b, c].allSatisfy(points.indices.contains) else { throw Invalid("triangle index out of range") }
    let p = points[a]
    let q = points[b]
    let r = points[c]
    let normal = cross(q - p, r - p)
    guard normal != .zero else { throw Invalid("degenerate triangle \(summary.triangles + 1)") }
    let key = SIMD3([a, b, c].sorted())
    guard faces.insert(key).inserted else { throw Invalid("duplicate triangle \(summary.triangles + 1)") }
    for (u, v) in [(a, b), (b, c), (c, a)] {
      let edge = SIMD2(min(u, v), max(u, v))
      var use = edges[edge] ?? (0, 0)
      use.count += 1
      use.balance += u < v ? 1 : -1
      edges[edge] = use
    }
    volume6 += dot(p - points[0], normal)
    for v in [p, q, r] { summary.include(v) }
    summary.triangles += 1
  }

  func checked() throws -> Summary {
    guard !faces.isEmpty else { throw Invalid("no triangles") }
    if edges.values.contains(where: { $0.count == 1 }) { throw Invalid("open edge") }
    if edges.values.contains(where: { $0.count > 2 }) { throw Invalid("non-manifold edge") }
    if edges.values.contains(where: { $0.balance != 0 }) { throw Invalid("inconsistent winding") }
    guard volume6.isFinite && volume6 > 0 else { throw Invalid("non-positive volume; check winding") }
    return summary
  }
}

// STL stores three positions per facet. Weld equal positions to recover the edges.
func readSTL(_ url: URL) throws -> Summary {
  let data = try Data(contentsOf: url, options: .mappedIfSafe)
  var mesh = Mesh()
  var indices: [Point: Int] = [:]
  func index(_ p: Point) throws -> Int {
    if let i = indices[p] { return i }
    let i = mesh.points.count
    try mesh.vertex(p)
    indices[p] = i
    return i
  }

  if data.count >= 84 {
    let count = data.withUnsafeBytes { Int($0.loadUnaligned(fromByteOffset: 80, as: UInt32.self)) }
    if data.count == 84 + count * 50 {
      try data.withUnsafeBytes { bytes in
        func vector(_ offset: Int) -> Point {
          Point((0..<3).map { Double(bytes.loadUnaligned(fromByteOffset: offset + 4 * $0, as: Float.self)) })
        }
        for i in 0..<count {
          let start = 84 + i * 50
          let normal = vector(start)
          guard normal.x.isFinite, normal.y.isFinite, normal.z.isFinite else { throw Invalid("non-finite normal") }
          try mesh.triangle(index(vector(start + 12)), index(vector(start + 24)), index(vector(start + 36)))
        }
      }
      return try mesh.checked()
    }
  }

  guard let text = String(data: data, encoding: .utf8), !text.contains("\0") else {
    throw Invalid("invalid binary STL size or encoding")
  }
  var lines = text.split(whereSeparator: \.isNewline).makeIterator()
  func next() -> [Substring] {
    while let line = lines.next() {
      let fields = line.split(whereSeparator: \.isWhitespace)
      if !fields.isEmpty { return fields }
    }
    return []
  }
  func vector(_ fields: [Substring], _ prefix: [Substring]) throws -> Point {
    let values = fields.dropFirst(prefix.count).compactMap { Double($0) }
    guard fields.starts(with: prefix), fields.count == prefix.count + 3, values.count == 3,
      values.allSatisfy(\.isFinite)
    else { throw Invalid("invalid STL \(prefix[0])") }
    return Point(values)
  }
  guard next().first == "solid" else { throw Invalid("invalid STL header or binary size") }
  while true {
    let line = next()
    if line.first == "endsolid" { break }
    _ = try vector(line, ["facet", "normal"])
    guard next() == ["outer", "loop"] else { throw Invalid("missing outer loop") }
    let ids = try (0..<3).map { _ in try index(vector(next(), ["vertex"])) }
    guard next() == ["endloop"], next() == ["endfacet"] else { throw Invalid("unfinished STL facet") }
    try mesh.triangle(ids[0], ids[1], ids[2])
  }
  guard next().isEmpty else { throw Invalid("unexpected data after endsolid") }
  return try mesh.checked()
}

// Read the 3MF package members without extracting paths from the archive.
func member(_ name: String, in archive: URL) throws -> Data {
  let process = Process()
  process.executableURL = URL(fileURLWithPath: "/usr/bin/unzip")
  let output = Pipe()
  process.arguments = ["-p", archive.path, name.replacingOccurrences(of: "[", with: "\\[")]
  process.standardOutput = output
  process.standardError = FileHandle.nullDevice
  process.standardInput = FileHandle.nullDevice
  try process.run()
  let data = output.fileHandleForReading.readDataToEndOfFile()
  process.waitUntilExit()
  guard process.terminationStatus == 0 && !data.isEmpty else { throw Invalid("missing or corrupt \(name)") }
  return data
}

// 3MF lists the three basis vectors followed by the translation.
func transform(_ text: String?) throws -> simd_double4x4 {
  guard let text else { return matrix_identity_double4x4 }
  let fields = text.split(whereSeparator: \.isWhitespace)
  let v = fields.compactMap { Double($0) }
  guard fields.count == 12, v.count == 12, v.allSatisfy(\.isFinite) else { throw Invalid("invalid transform") }
  let m = simd_double4x4(
    SIMD4(v[0], v[1], v[2], 0), SIMD4(v[3], v[4], v[5], 0),
    SIMD4(v[6], v[7], v[8], 0), SIMD4(v[9], v[10], v[11], 1))
  guard m.determinant.isFinite, m.determinant > 0 else { throw Invalid("singular or mirrored transform") }
  return m
}

// Bambu Studio exports one external mesh per object for our single-material plates.
struct Component {
  let member: String
  let id: Int
  let placement: simd_double4x4
}

enum Object {
  case direct(Summary)
  case external(Component)
}

final class Model: NSObject, XMLParserDelegate {
  var objects: [Int: Object] = [:]
  var items: [(Int, simd_double4x4)] = []
  var placement: simd_double4x4?
  var component: Component?
  var hasMesh = false
  var mesh = Mesh()
  var objectID: Int?
  var used = Set<Int>()
  var materialID: Int?
  var materials: [Int: Int] = [:]
  var path: [String] = []
  var failure: Error?

  func parser(
    _ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?,
    attributes a: [String: String] = [:]
  ) {
    do {
      func number(_ key: String) throws -> Int {
        guard let value = a[key].flatMap(Int.init), value >= 0 else { throw Invalid("invalid \(name) \(key)") }
        return value
      }
      func coordinate(_ key: String) throws -> Double {
        guard let value = a[key].flatMap(Double.init) else { throw Invalid("invalid vertex \(key)") }
        return value
      }
      func checkMaterial(_ key: String) throws {
        guard a["pid"] != nil || a[key] != nil else { return }
        let id = try number("pid")
        let index = try number(key)
        guard let count = materials[id], index < count else { throw Invalid("invalid material reference") }
      }
      switch name {
      case "model":
        guard namespaceURI == "http://schemas.microsoft.com/3dmanufacturing/core/2015/02" else {
          throw Invalid("expected a 3MF core model")
        }
        guard path.isEmpty, (a["unit"] ?? "millimeter") == "millimeter" else {
          throw Invalid("expected millimeter units")
        }
      case "resources", "build":
        guard path == ["model"] else { throw Invalid("unexpected \(name)") }
      case "basematerials":
        let id = try number("id")
        guard path == ["model", "resources"], id > 0, materials[id] == nil, objects[id] == nil else {
          throw Invalid("invalid material resource")
        }
        materialID = id
        materials[id] = 0
      case "base":
        guard path.last == "basematerials", let id = materialID else { throw Invalid("unexpected base material") }
        materials[id, default: 0] += 1
      case "object":
        let id = try number("id")
        guard path == ["model", "resources"], id > 0, objects[id] == nil, materials[id] == nil else {
          throw Invalid("invalid object \(id)")
        }
        try checkMaterial("pindex")
        objectID = id
        mesh = Mesh()
        component = nil
        hasMesh = false
      case "mesh":
        guard path.last == "object", !hasMesh, component == nil else { throw Invalid("unexpected mesh") }
        hasMesh = true
      case "vertices", "triangles":
        guard path.last == "mesh" else { throw Invalid("unexpected \(name)") }
      case "vertex":
        guard path.last == "vertices" else { throw Invalid("unexpected vertex") }
        var p = try Point(coordinate("x"), coordinate("y"), coordinate("z"))
        if let placement {
          let world = placement * SIMD4(p, 1)
          p = Point(world.x, world.y, world.z)
        }
        try mesh.vertex(p)
      case "triangle":
        guard path.last == "triangles" else { throw Invalid("unexpected triangle") }
        try checkMaterial("p1")
        try mesh.triangle(number("v1"), number("v2"), number("v3"))
      case "components":
        guard path.last == "object", placement == nil, !hasMesh else { throw Invalid("unexpected components") }
      case "component":
        guard path.last == "components", component == nil, let file = a["p:path"],
          file.wholeMatch(of: #/\/3D\/Objects\/object_[0-9]+\.model/#) != nil
        else { throw Invalid("expected one external Bambu component") }
        component = try Component(
          member: String(file.dropFirst()), id: number("objectid"), placement: transform(a["transform"]))
      case "item":
        let id = try number("objectid")
        guard path == ["model", "build"], let object = objects[id], placement == nil else {
          throw Invalid("missing build object \(id)")
        }
        if case .direct = object, a["transform"] != nil {
          throw Invalid("direct mesh build transforms are unsupported")
        }
        used.insert(id)
        items.append((id, try transform(a["transform"])))
      default: break
      }
      path.append(name)
    } catch {
      failure = objectID.map { Invalid("object \($0): \(error)") } ?? error
      parser.abortParsing()
    }
  }

  func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
    if name == "object", let id = objectID {
      do {
        if let component {
          objects[id] = .external(component)
        } else {
          objects[id] = .direct(try mesh.checked())
        }
      } catch {
        failure = Invalid("object \(id): \(error)")
        parser.abortParsing()
      }
      objectID = nil
    }
    path.removeLast()
  }
}

func parseModel(_ data: Data, placement: simd_double4x4? = nil) throws -> Model {
  let parser = XMLParser(data: data)
  let model = Model()
  model.placement = placement
  parser.shouldProcessNamespaces = true
  parser.delegate = model
  let parsed = parser.parse()
  if let failure = model.failure { throw failure }
  guard parsed, parser.parserError == nil else { throw Invalid("invalid model XML at line \(parser.lineNumber)") }
  return model
}

func read3MF(_ url: URL) throws -> [Summary] {
  let rels = try XMLDocument(data: member("_rels/.rels", in: url), options: .nodeLoadExternalEntitiesNever)
  let types = try XMLDocument(data: member("[Content_Types].xml", in: url), options: .nodeLoadExternalEntitiesNever)
  guard
    try rels.nodes(
      forXPath:
        "//*[local-name()='Relationship' and @Type='http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel' and @Target='/3D/3dmodel.model']"
    ).count == 1,
    try types.nodes(
      forXPath: "//*[@Extension='model' and @ContentType='application/vnd.ms-package.3dmanufacturing-3dmodel+xml']"
    ).count == 1
  else { throw Invalid("invalid 3MF package relationships or content types") }
  let model = try parseModel(member("3D/3dmodel.model", in: url))
  guard !model.items.isEmpty else { throw Invalid("empty build") }
  guard model.used.count == model.objects.count else { throw Invalid("unused object missing from build") }
  return try model.items.map { id, placement in
    switch model.objects[id]! {
    case .direct(let summary): return summary
    case .external(let component):
      let matrix = placement * component.placement
      let part = try parseModel(member(component.member, in: url), placement: matrix)
      guard part.objects.count == 1, case .direct(var summary) = part.objects[component.id] else {
        throw Invalid("expected object \(component.id) in \(component.member)")
      }
      summary.member = component.member
      summary.transform = (0..<4).map { matrix[$0] }
      return summary
    }
  }
}

var files = CommandLine.arguments.dropFirst()
let json = files.first == "--json"
if json { files = files.dropFirst() }
if files.isEmpty || (json && files.count != 1) {
  FileHandle.standardError.write(
    Data("usage: swift -O tools/validate-export.swift [--json] <file.stl|file.3mf> ...\n".utf8))
  exit(1)
}
var failed = false
for file in files {
  do {
    let url = URL(fileURLWithPath: file)
    let objects: [Summary]
    switch url.pathExtension.lowercased() {
    case "3mf": objects = try read3MF(url)
    case "stl": objects = [try readSTL(url)]
    default: throw Invalid("expected .stl or .3mf")
    }
    if json {
      FileHandle.standardOutput.write(try JSONEncoder().encode(objects))
      continue
    }
    var total = Summary()
    for object in objects {
      total.include(object.low)
      total.include(object.high)
      total.triangles += object.triangles
    }
    let size = total.high - total.low
    let dimensions = String(format: "%.2f x %.2f x %.2f mm", size.x, size.y, size.z)
    let noun = objects.count == 1 ? "object" : "objects"
    print("OK \(file): \(objects.count) \(noun), \(total.triangles) triangles, \(dimensions)")
  } catch {
    let log = json ? FileHandle.standardError : FileHandle.standardOutput
    log.write(Data("ERROR \(file): \(error)\n".utf8))
    failed = true
  }
}
exit(failed ? 1 : 0)
