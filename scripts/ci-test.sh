#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
root=$PWD
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
godot --version
run() {
  local data
  data=$(mktemp -d "$work/qa.XXXXXX")
  XDG_DATA_HOME="$data" XDG_CONFIG_HOME="$data/config" godot --headless "$@"
}
run --path "Falkenwacht-6.0" --import
run --path "Rosentor" --import
run --path "Falkenwacht-6.0" --script "$root/Tests/qa_battle6.gd"
run --path "Falkenwacht-6.0" --script "$root/Tests/qa_empire.gd"
run --path "Rosentor" --script "$root/Tests/rosentor.gd"
