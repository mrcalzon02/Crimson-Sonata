#!/usr/bin/env bash
# Run on a clean checkout with an existing Godot 4.8 installation.
set -euo pipefail
cd "$(dirname "$0")/../prototype"
engine=${GODOT:-godot}
version=$("$engine" --version)
[[ $version == 4.8.* ]] || { echo "Expected Godot 4.8, got $version" >&2; exit 2; }
printf 'Engine %s | %s | revision %s\n' "$version" "$(uname -sm)" "$(git rev-parse HEAD 2>/dev/null || echo unversioned)"
work=$(mktemp -d)
export XDG_DATA_HOME="$work/data" XDG_CONFIG_HOME="$work/config" XDG_CACHE_HOME="$work/cache"
echo "Isolated logs: $work"
for test in area_check character_check menu_check decision_check controller_check world_check combat_check atlas_check checkpoint_check check; do
  log="$work/$test.log"
  timeout 120 "$engine" --headless --fixed-fps 60 --script "$test.gd" 2>&1 | tee "$log"
  grep -q '^PASS ' "$log"
  if grep -Eq '^(FAIL|SCRIPT ERROR|ERROR:)' "$log"; then exit 1; fi
done
printf 'Checks passed: '
grep -h '^PASS ' "$work"/*.log | wc -l
