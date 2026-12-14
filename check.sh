#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/north"
godot --headless --import
for suite in test.gd test12.gd test13.gd test14.gd test17.gd test18.gd test19.gd test22.gd test24.gd test25.gd test_touch25.gd test26.gd test_edges26.gd test_corners26.gd test27.gd test_layout27.gd test_themes27.gd test28.gd test_base16.gd test_batch23.gd test_beasts.gd test_bulletin20.gd test_dogs.gd test_exit.gd test_fit23.gd test_horde.gd test_inventory.gd test_lab23.gd test_legacy.gd test_locator.gd test_mesh22.gd test_recovery.gd test_save23.gd test_tech20.gd test_update.gd test_work.gd; do
  echo "$suite"
  timeout 120 godot --headless --script "$suite" -- test 2>&1 | tee /dev/stderr | awk '/SCRIPT ERROR|ERROR:/{failed=1} END{exit failed}'
done
