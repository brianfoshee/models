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
  Components and build transforms are unsupported.

This checks the exported mesh. It cannot detect self-intersections or verify
the intended part dimensions. Run `swift -O tools/printcheck.swift` on each
part in print orientation for printer limits, overhangs and supports.

Run `tools/test-validate-export.sh` to test the validator.
