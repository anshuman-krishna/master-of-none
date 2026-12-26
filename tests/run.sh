#!/usr/bin/env bash
# everything that has to hold before a change goes in. needs godot 4.7.2 and nothing else.
#
#   GODOT=/path/to/godot tests/run.sh              all of it, a few minutes
#   GODOT=/path/to/godot tests/run.sh lint skip    only these: import lint systems boy girl mash skip touch pad curious
set -u
cd "$(dirname "$0")/.."
godot=${GODOT:-godot}
log=$(mktemp)
trap 'rm -f "$log"' EXIT
failed=0

run() {
	"$godot" --headless --audio-driver Dummy --path . "$@" >"$log" 2>&1
}

# the engine leaves with 0 after a script error, and with things still in memory, so what it says counts
# as much as how it ends.
clean() {
	! grep -E '^\s*(SCRIPT ERROR|ERROR|WARNING|USER ERROR|USER WARNING)' "$log"
}

# on github the log of a run is only for people who are signed in. the notes on a commit are for everybody.
fail() {
	echo "FAILED  $1"
	tail -40 "$log"
	if [ -n "${GITHUB_ACTIONS:-}" ]; then
		local why
		why=$(grep -E 'FAIL|ERROR|WARNING|^res://' "$log" | head -20)
		why=${why:-$(tail -5 "$log")}
		why=${why//%/%25}
		why=${why//$'\r'/}
		echo "::error title=${1//,/}::${why//$'\n'/%0A}"
	fi
}

check() {
	local name=$1
	shift
	if run "$@" && clean; then
		echo "ok      $name: $(grep -E 'all clear|finished' "$log" | tail -1)"
	else
		fail "$name"
		failed=1
	fi
}

import() {
	# about one import in ten crashes while the editor closes, after everything has been imported. the
	# second one finds nothing left to do. if that fails as well, something is really wrong.
	run --import || run --import
	if [ $? -eq 0 ] && clean; then
		echo "ok      import"
	else
		fail import
		exit 1
	fi
}

playthrough() {
	check "playthrough, $*" --fixed-fps 60 res://tests/playthrough.tscn -- "$@"
}

for part in ${*:-import lint systems boy girl mash skip touch pad curious}; do
	case $part in
		import) import ;;
		lint) check lint -s res://tests/lint_dialogue.gd ;;
		systems) check systems res://tests/system_tests.tscn ;;
		boy) playthrough boy ;;
		girl) playthrough girl resume ;;
		mash) playthrough boy mash ;;
		skip) playthrough girl skip ;;
		touch) playthrough boy touch mash curious ;;
		pad) playthrough girl pad ;;
		curious) playthrough girl curious ;;
		*) echo "there is no '$part' here"; exit 2 ;;
	esac
done
exit $failed
