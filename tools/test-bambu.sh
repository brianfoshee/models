#!/bin/sh
# Exercise the installed Bambu Studio CLI with a single STL and a positioned 3MF.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
fail() {
  echo "FAIL: $*" >&2
  cat log >&2
  exit 1
}

printf 'cube([10,20,3]);\n' >box.scad
printf 'translate([100,100,0]) cube([10,20,3]); translate([130,100,0]) cube([10,20,3]);\n' >plate.scad
openscad --backend manifold -q --export-format binstl -o box.stl box.scad
openscad --backend manifold -q --enable=lazy-union -o plate.3mf plate.scad
swift -O "$here/bambu.swift" --fine --tree-supports --keep-layout plate.3mf kit.3mf >log 2>&1 || fail "export plate"
swift -O "$here/bambu.swift" box.stl single.3mf >log 2>&1 || fail "export STL"
swift -O "$here/validate-export.swift" kit.3mf single.3mf >log 2>&1 || fail "validate projects"
grep -q 'kit.3mf.*2 objects, 24 triangles, 40.00 x 20.00 x 3.00 mm' log || fail "plate layout"
grep -q 'single.3mf.*1 object, 12 triangles' log || fail "STL geometry"

python3 - <<'PY'
from zipfile import ZipFile
import json
import xml.etree.ElementTree as ET
for path, height, supports in [('kit.3mf', '0.12', '1'), ('single.3mf', '0.2', '0')]:
    with ZipFile(path) as z:
        assert not any(n.endswith('.gcode') for n in z.namelist())
        assert len(ET.fromstring(z.read('Metadata/model_settings.config')).findall('plate')) == 1
        settings = json.loads(z.read('Metadata/project_settings.config'))
        assert settings['printer_settings_id'] == 'Bambu Lab P2S 0.4 nozzle'
        assert settings['filament_settings_id'] == ['Generic PLA @BBL P2S']
        assert settings['curr_bed_type'] == 'Textured PEI Plate'
        assert settings['layer_height'] == height and settings['enable_support'] == supports
        if supports == '1':
            assert settings['support_type'] == 'tree(auto)' and settings['support_on_build_plate_only'] == '1'
PY

swift -O "$here/usdz.swift" kit.3mf >log 2>&1 || fail "preview native plate"
usdchecker --arkit kit.usdz >log 2>&1 || fail "ARKit validation"
usdcat kit.usdz | python3 -c '
import re, sys
s = sys.stdin.read()
assert s.count("def Mesh ") == 2
points = [tuple(map(float, p.split(","))) for block in re.findall(r"point3f\[\] points = \[([^]]+)\]", s)
          for p in re.findall(r"\(([^)]+)\)", block)]
assert [(min(a), max(a)) for a in zip(*points)] == [(-20, 20), (0, 3), (-10, 10)]
' || fail "native preview bounds"

cp kit.3mf before.3mf
printf 'solid bad\nendsolid\n' >bad.stl
if swift -O "$here/bambu.swift" bad.stl kit.3mf >log 2>&1; then fail "accepted broken STL"; fi
grep -q 'no triangles' log || fail "expected input validation"
cmp -s before.3mf kit.3mf || fail "failed export replaced project"
echo PASS
