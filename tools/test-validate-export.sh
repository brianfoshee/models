#!/bin/sh
# Exercise the validator against real OpenSCAD exports and damaged copies.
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

printf 'cube([10,20,30]);\n' >box.scad
printf 'cube(10); color("red") translate([20,0,0]) cube(10);\n' >plate.scad
for format in binstl asciistl; do
  openscad -q --backend manifold --export-format "$format" -o "$format.stl" box.scad
done
openscad -q --backend manifold --enable=lazy-union -o plate.3mf plate.scad

swift -O "$here/validate-export.swift" binstl.stl asciistl.stl plate.3mf >log 2>&1 || fail "valid exports"
[ "$(grep -c '^OK .*stl.*12 triangles.*10.00 x 20.00 x 30.00 mm' log)" -eq 2 ] || fail "STL summaries"
grep -q '^OK .*plate.3mf.*2 objects.*24 triangles.*30.00 x 10.00 x 10.00 mm' log || fail "3MF summary"

python3 - <<'PY'
from pathlib import Path
from zipfile import ZipFile
import re, struct
data = Path("binstl.stl").read_bytes()
def mesh(name, faces):
    Path(name + ".stl").write_bytes(data[:80] + struct.pack("<I", len(faces)) + b"".join(faces))
faces = [data[i:i+50] for i in range(84, len(data), 50)]
f = faces[0]
mesh("open", faces[1:])
mesh("repeated", faces + faces[:1])
mesh("flipped", [f[:12]+f[24:36]+f[12:24]+f[36:]] + faces[1:])
mesh("collapsed", [f[:12]+f[24:36]+f[24:]] + faces[1:])
mesh("nan", [f[:12]+struct.pack("<f", float("nan"))+f[16:]] + faces[1:])
Path("short.stl").write_bytes(data[:-1])
Path("bad.stl").write_text(Path("asciistl.stl").read_text().replace("vertex ", "vertex invalid ", 1))
with ZipFile("plate.3mf") as z:
    entries = {n:z.read(n) for n in z.namelist()}
model = "3D/3dmodel.model"
xml = entries[model]
def package(name, contents, skip=None):
    with ZipFile(name+".3mf","w") as out:
        for n, blob in entries.items():
            if n != skip:
                out.writestr(n, contents if n == model else blob)
package("index", re.sub(rb'v1="\d+"', b'v1="999"', xml, count=1))
package("build", re.sub(rb'objectid="\d+"', b'objectid="999"', xml, count=1))
package("material", re.sub(rb'pindex="\d+"', b'pindex="999"', xml, count=1))
package("unused", re.sub(rb'<item [^>]+/>', b'', xml, count=1))
package("transform", xml.replace(b'<item ', b'<item transform="1 0 0 0 1 0 0 0 1 1 0 0" ', 1))
package("units", xml.replace(b'millimeter', b'inch'))
package("missing", xml, "_rels/.rels")
package("broken", xml[:-14])
PY

status=0
swift -O "$here/validate-export.swift" open.stl repeated.stl flipped.stl collapsed.stl nan.stl short.stl bad.stl \
  index.3mf build.3mf material.3mf unused.3mf transform.3mf units.3mf missing.3mf broken.3mf plate.3mf >log 2>&1 || status=$?
[ "$status" -eq 1 ] || fail "bad exports should exit 1"
expect() {
  grep -Eq "^ERROR .*$1.*$2" log || fail "$1: expected $2"
}
expect open.stl 'open edge'
expect repeated.stl 'duplicate'
expect flipped.stl 'winding'
expect collapsed.stl 'degenerate'
expect nan.stl 'non-finite'
expect short.stl 'size'
expect bad.stl 'vertex'
expect index.3mf 'index'
expect build.3mf 'object'
expect material.3mf 'material'
expect unused.3mf 'unused'
expect transform.3mf 'transform'
expect units.3mf 'millimeter'
expect missing.3mf 'rels'
expect broken.3mf 'XML'
grep -q '^OK .*plate.3mf' log || fail "continue after invalid files"
# Check the print layouts both on disk and after re-exporting from source.
mkdir rendered
set --
for model in led-control-box/led-control-box planetary-gearbox/planetary-gearbox planetary-gearbox/two-speed-gearbox; do
  source_path="$here/../$model"
  plate="rendered/${model##*/}.3mf"
  openscad --backend manifold --enable=lazy-union --hardwarnings -D 'view="print"' \
    -o "$plate" "$source_path.scad" >log 2>&1 || fail "render $model"
  set -- "$@" "$source_path.3mf" "$plate"
done
swift -O "$here/validate-export.swift" "$@" >log 2>&1 || fail "print layouts"

echo PASS
