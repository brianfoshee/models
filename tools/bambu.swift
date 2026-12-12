// Export one validated STL or positioned OpenSCAD plate as an editable Bambu Studio P2S project.
import Foundation

let usage = "swift -O tools/bambu.swift [--fine] [--tree-supports] [--keep-layout] input.stl|input.3mf output.3mf"
let app = URL(fileURLWithPath: "/Applications/BambuStudio.app/Contents")
let cli = app.appendingPathComponent("MacOS/BambuStudio")
let profiles = app.appendingPathComponent("Resources/profiles/BBL")
let validator = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent(
  "validate-export.swift")
let fm = FileManager.default

struct Failure: Error, CustomStringConvertible {
  let description: String
  init(_ message: String) { description = message }
}

typealias Settings = [String: Any]

// Bambu's CLI expects resolved settings. The installed presets inherit and include other presets.
func preset(_ kind: String, _ name: String, parents: Set<String> = []) throws -> Settings {
  guard !parents.contains(name) else { throw Failure("cyclic preset: \(name)") }
  let url = profiles.appendingPathComponent(kind).appendingPathComponent(name + ".json")
  guard var settings = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? Settings else {
    throw Failure("invalid profile: \(url.path)")
  }
  let parent = settings.removeValue(forKey: "inherits") as? String
  let includes = settings.removeValue(forKey: "include") as? [String] ?? []
  var result = Settings()
  for base in [parent].compactMap({ $0 }) + includes {
    result.merge(try preset(kind, base, parents: parents.union([name]))) { _, new in new }
  }
  return result.merging(settings) { _, new in new }
}

func run(_ executable: URL, _ args: [String], in directory: URL) throws -> Data {
  let task = Process()
  task.executableURL = executable
  task.currentDirectoryURL = directory
  task.arguments = args
  let pipe = Pipe()
  task.standardOutput = pipe
  task.standardError = pipe
  try task.run()
  let output = pipe.fileHandleForReading.readDataToEndOfFile()
  task.waitUntilExit()
  guard task.terminationStatus == 0 else {
    throw Failure("\(executable.lastPathComponent) failed: \(String(decoding: output.suffix(3000), as: UTF8.self))")
  }
  return output
}

struct Part: Decodable {
  let triangles: Int
  let member: String?
  let low: SIMD3<Double>
  let high: SIMD3<Double>
}

func validate(_ file: URL, in tmp: URL) throws -> [Part] {
  let output = try run(URL(fileURLWithPath: "/usr/bin/swift"), ["-O", validator.path, "--json", file.path], in: tmp)
  return try JSONDecoder().decode([Part].self, from: output)
}

func export() throws {
  let args = CommandLine.arguments.dropFirst()
  let flags = Set(args.dropLast(2))
  guard args.count >= 2, flags.isSubset(of: ["--fine", "--tree-supports", "--keep-layout"]) else {
    throw Failure(usage)
  }
  let input = URL(fileURLWithPath: args.dropLast().last!)
  let output = URL(fileURLWithPath: args.last!)
  guard ["3mf", "stl"].contains(input.pathExtension.lowercased()), output.pathExtension.lowercased() == "3mf",
    !output.hasDirectoryPath, input.resolvingSymlinksInPath() != output.resolvingSymlinksInPath()
  else { throw Failure(usage) }
  if let attributes = try? fm.attributesOfItem(atPath: output.path),
    attributes[.type] as? FileAttributeType != .typeRegular
  {
    throw Failure("expected a regular output file")
  }
  guard fm.isExecutableFile(atPath: cli.path) else { throw Failure("Bambu Studio not found at \(cli.path)") }

  let tmp = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  try fm.createDirectory(at: tmp, withIntermediateDirectories: false)
  defer { try? fm.removeItem(at: tmp) }
  let original = try validate(input, in: tmp)
  guard original.allSatisfy({ $0.member == nil }) else { throw Failure("expected an STL or OpenSCAD plate") }

  func write(_ kind: String, _ settings: Settings) throws -> String {
    let url = tmp.appendingPathComponent(kind + ".json")
    try JSONSerialization.data(withJSONObject: settings).write(to: url)
    return url.path
  }
  let machine = try write("machine", preset("machine", "Bambu Lab P2S 0.4 nozzle"))
  let filament = try write("filament", preset("filament", "Generic PLA @BBL P2S"))
  let quality = flags.contains("--fine") ? "0.12mm High Quality" : "0.20mm Standard"
  var process = try preset("process", quality + " @BBL P2S")
  process["curr_bed_type"] = "Textured PEI Plate"
  if flags.contains("--tree-supports") {
    process["enable_support"] = "1"
    process["support_type"] = "tree(auto)"
    process["support_on_build_plate_only"] = "1"
  }
  let settings = try write("process", process)
  let common = ["--datadir", tmp.appendingPathComponent("data").path, "--debug", "1", "--outputdir", tmp.path]
  let project = tmp.appendingPathComponent("project.3mf")
  let keep = flags.contains("--keep-layout")
  _ = try run(
    cli,
    common + [
      "--load-settings", machine + ";" + settings, "--load-filaments", filament,
      "--orient", "0", "--arrange", keep ? "0" : "1", "--export-3mf", project.lastPathComponent, input.path,
    ], in: tmp)

  let exported = try validate(project, in: tmp)
  let counts = original.map(\.triangles).sorted()
  guard exported.allSatisfy({ $0.member != nil }), exported.map(\.triangles).sorted() == counts else {
    throw Failure("Bambu changed the part or triangle counts")
  }
  if keep {
    for (a, b) in zip(original, exported) {
      for i in 0..<3 where abs(a.low[i] - b.low[i]) > 0.001 || abs(a.high[i] - b.high[i]) > 0.001 {
        throw Failure("Bambu changed the plate layout")
      }
    }
  }

  // Reopen the saved project. Keep slice data in the temporary directory.
  _ = try run(cli, common + ["--slice", "0", project.path], in: tmp)
  let result = try Data(contentsOf: tmp.appendingPathComponent("result.json"))
  guard let report = try JSONSerialization.jsonObject(with: result) as? Settings,
    report["return_code"] as? Int == 0, let plates = report["sliced_plates"] as? [Settings],
    plates.count == 1, let parts = plates[0]["objects"] as? [Settings],
    parts.count == counts.count, parts.compactMap({ $0["triangle_count"] as? Int }).sorted() == counts
  else { throw Failure("expected one sliced plate containing all parts") }
  if let warning = plates[0]["warning_message"] as? String, !warning.isEmpty {
    FileHandle.standardError.write(Data("Bambu Studio: \(warning)\n".utf8))
  }
  try Data(contentsOf: project, options: .mappedIfSafe).write(to: output, options: .atomic)
  print("Saved \(output.path) (P2S, \(quality), \(counts.count) parts, one plate)")
}

do {
  try export()
} catch {
  FileHandle.standardError.write(Data("bambu: \(error)\n".utf8))
  exit(1)
}
