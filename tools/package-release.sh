#!/bin/sh
# For maintainers, not part of the plugin. Builds the two files a release carries, into the folder given
# (default: dist/ at the top of the repository):
#
#   serverguardian-beammp.zip   unzip into Resources/Server/ on the BeamMP server (it holds a ServerGuardian/ folder)
#   ServerGuardianClient.zip    the optional client mod: put the zip, as it is, in Resources/Client/
#
# The names are fixed on purpose: the portal links to .../releases/latest/download/<name>, so a new release
# is picked up without anyone changing an address. The release workflow runs this; so can you.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/.." && pwd)
out=${1:-"$root/dist"}
mkdir -p "$out"
out=$(cd "$out" && pwd)

command -v zip >/dev/null 2>&1 || { echo "zip is needed (apt install zip)" >&2; exit 1; }

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/ServerGuardian"
for f in main.lua sg_core.lua config.example.json README.md; do
  cp "$root/$f" "$stage/ServerGuardian/$f"
done
rm -f "$out/serverguardian-beammp.zip"
(cd "$stage" && zip -X -q -r "$out/serverguardian-beammp.zip" ServerGuardian)

"$here/build-client.sh" "$out/ServerGuardianClient.zip"

echo "Built in $out:"
ls -l "$out"/serverguardian-beammp.zip "$out"/ServerGuardianClient.zip
