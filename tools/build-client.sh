#!/bin/sh
# For maintainers, not part of the plugin. Builds ServerGuardianClient.zip, the BeamMP client mod, from the
# client/ folder, with scripts/ and lua/ at the root of the zip.
# Usage: tools/build-client.sh [output.zip]     (default: dist/ServerGuardianClient.zip at the top of the repository)
# Uses zip when it is installed, otherwise python3's zipfile. Nothing else is needed.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-"$root/dist/ServerGuardianClient.zip"}
case $out in
  /*) ;;
  *) out="$PWD/$out" ;;
esac

mkdir -p "$(dirname "$out")"
rm -f "$out"
cd "$root/client"

if command -v zip >/dev/null 2>&1; then
  zip -X -D -q -r "$out" scripts lua -x '*.DS_Store'
elif command -v python3 >/dev/null 2>&1; then
  python3 -I - "$out" scripts lua <<'PY'
import os
import sys
import zipfile

out, roots = sys.argv[1], sys.argv[2:]
names = []
for root in roots:
    for folder, dirs, files in os.walk(root):
        dirs.sort()
        for name in sorted(files):
            if not name.startswith("."):
                names.append(os.path.join(folder, name).replace(os.sep, "/"))
names.sort()
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as archive:
    for name in names:
        info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
        info.compress_type = zipfile.ZIP_DEFLATED
        info.external_attr = 0o644 << 16
        with open(name, "rb") as handle:
            archive.writestr(info, handle.read())
PY
else
  echo "build-client.sh needs either zip or python3" >&2
  exit 1
fi

echo "built $out"
