#!/usr/bin/env bash
# makes the game that people get, in builds/. needs godot 4.7.2 and its export templates.
#
#   GODOT=/path/to/godot tools/build.sh          all three
#   GODOT=/path/to/godot tools/build.sh linux    only this one: windows linux web
set -u
cd "$(dirname "$0")/.."
godot=${GODOT:-godot}
log=$(mktemp)
trap 'rm -f "$log"' EXIT

bash tests/run.sh import || exit 1
mkdir -p builds
# or the next import takes the pictures of the web build for pictures of the game
touch builds/.gdignore
for preset in ${*:-windows linux web}; do
	rm -rf "builds/$preset"
	mkdir "builds/$preset"
	# the engine ends with 0 after most things that can go wrong here
	if ! "$godot" --headless --path . --export-release "$preset" >"$log" 2>&1 || grep -E '^\s*(SCRIPT )?ERROR' "$log"; then
		tail -40 "$log"
		echo "FAILED  $preset"
		exit 1
	fi
	echo "ok      $preset: $(du -sm "builds/$preset" | cut -f 1) mb"
done
