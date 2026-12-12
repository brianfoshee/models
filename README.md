I want to be a cool-kid 3D printer so I'm trying to learn modeling. This is my scratchpad.

## Check an export

Run the Swift validator on one or more files on macOS.

```sh
swift -O tools/validate-export.swift pinspot-stand/pinspot-stand.3mf lilliecube/cube.stl
swift -O tools/validate-export.swift */*.3mf */*.stl
```

It prints object and triangle counts and overall dimensions in millimetres.
It checks every file and exits 1 if any fail. Each mesh must have finite
coordinates, closed edges with consistent winding, positive signed volume
and no duplicate or zero-area triangles.

- Binary and ASCII STL coordinates are assumed to be millimetres. The checker
  welds identical positions. Touching objects in a GitHub preview can therefore
  fail the edge check.
- For OpenSCAD 3MF files, it checks the package, millimetre units, mesh indices,
  base material references and build items. It checks each object separately.
  Each mesh must appear directly in the build without a transform.
- For Bambu Studio projects produced by the workflow below, it follows one
  external mesh per object and applies both component and build transforms.
  Nested assemblies, mirrored transforms and multi-part objects are unsupported.

Use `--json` with one file to get each build item's bounds and triangle count.
The report includes the archive path and placement matrix for external meshes.

This checks the exported mesh. It cannot detect self-intersections or verify
the intended part dimensions. Run `swift -O tools/printcheck.swift` on each
part in print orientation for printer limits, overhangs and supports.

Run `tools/test-validate-export.sh` to test the validator.

## Export a Bambu Studio project

With Bambu Studio installed in `/Applications` on macOS, run

```sh
swift -O tools/bambu.swift pinspot-stand/pinspot-stand.3mf /tmp/stand-p2s.3mf
swift -O tools/usdz.swift /tmp/stand-p2s.3mf
```

The first command creates an editable, single-filament P2S project with a
0.4 mm nozzle, textured PEI plate, Generic PLA and 0.20 mm Standard process.
It validates the input and output, then reopens and slices the saved project
locally. It only replaces the destination if every part slices on one plate
and the per-part triangle counts match. The temporary slice stays out of the
project. Nothing goes to a printer.

Use an STL for a single part. To keep parts individually selectable, export
a 3MF from OpenSCAD with `--backend manifold --enable=lazy-union`. Start with
the parts in print orientation. Bambu arranges them on the bed by default.

- `--keep-layout` preserves an existing layout in P2S bed coordinates
  (centre at 128, 128 mm) and checks each part's bounds.
- `--fine` selects 0.12 mm High Quality for small details such as threads.
- `--tree-supports` enables automatic tree supports from the build plate only.

The second command writes a real-size Quick Look preview beside the project.
Use the Bambu 3MF to preview the final arrangement in the default preview
colour. Use the original OpenSCAD 3MF to retain the design colours and layout.
Both paths keep separate objects as separate meshes.

Run `tools/test-bambu.sh` for the Bambu Studio integration test and
`tools/test-usdz.sh` for the preview tests.
