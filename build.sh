#!/bin/bash
# A script for preparing binaries of Banana Cursors, created by Abdulkaiz Khatri.

set -euo pipefail

version="${VERSION:-v2.0.0}"

with_version() {
	local comment="${1}"
	echo "$comment ($version)"
}

if ! command -v ctgen >/dev/null 2>&1; then
	echo "error: ctgen not found. Install it with: pip install clickgen" >&2
	exit 127 # exit program with "command not found" error code
fi

# Keep a fixed order so builds (and logs) are reproducible; associative
# array iteration order is unspecified.
colors=("Banana" "Banana-Green" "Banana-Blue" "Banana-Red")

declare -A names
names["Banana"]=$(with_version "The Banana")
names["Banana-Green"]=$(with_version "The Green Banana")
names["Banana-Blue"]=$(with_version "The Blue Banana")
names["Banana-Red"]=$(with_version "The Red Banana")

# Run a command in the background and remember its PID, so that wait_all
# below can wait for *every* job (and fail if any of them fails) instead of
# only the last one launched.
pids=()
run_bg() {
	"$@" &
	pids+=($!)
}

wait_all() {
	local pid
	for pid in "${pids[@]}"; do
		wait "$pid"
	done
	pids=()
}

# Cleanup old builds
rm -rf themes bin

# Building Banana XCursor binaries
for key in "${colors[@]}"; do
	comment="${names[$key]}"

	run_bg ctgen "configs/x.build.toml" -p x11 -d "bitmaps/$key" -n "$key" -c "$comment XCursors"
done
wait_all

# Building Banana Windows binaries
for key in "${colors[@]}"; do
	comment="${names[$key]}"

	run_bg ctgen "configs/win_rg.build.toml" -d "bitmaps/$key" -n "$key-Regular" -c "$comment Regular Windows Cursors"
	run_bg ctgen "configs/win_lg.build.toml" -d "bitmaps/$key" -n "$key-Large" -c "$comment Large Windows Cursors"
	run_bg ctgen "configs/win_xl.build.toml" -d "bitmaps/$key" -n "$key-Extra-Large" -c "$comment Extra Large Windows Cursors"
	wait_all
done

# Compressing Binaries
mkdir -p bin
cd themes || exit

for key in "${colors[@]}"; do
	run_bg tar -cJvf "../bin/${key}.tar.xz" "${key}"
done
wait_all

# Compressing banana-all.tar.xz
cp ../LICENSE .
run_bg tar -cJvf "../bin/banana-all.tar.xz" --exclude="*-Windows" .
wait_all

# Compressing Banana-*-Windows
for key in "${colors[@]}"; do
	run_bg zip -rv "../bin/${key}-Windows.zip" "${key}-Regular-Windows" "${key}-Large-Windows" "${key}-Extra-Large-Windows"
done
wait_all

cd ..

# Copying License File for 'bitmaps'
cp LICENSE bitmaps/
zip -rv bin/bitmaps.zip bitmaps
