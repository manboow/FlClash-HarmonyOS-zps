#!/usr/bin/env bash
set -euo pipefail
flutter analyze --no-fatal-infos
cp pubspec.yaml pubspec.yaml.bak
trap 'mv pubspec.yaml.bak pubspec.yaml' EXIT
yq -i '.hooks.user_defines.setup.build_assets = false' pubspec.yaml
suite() {
  local label=$1 min=$2 skips=$3
  shift 3
  local file="$RUNNER_TEMP/flutter-$label.log"
  flutter test --reporter expanded "$@" 2>&1 | tee "$file"
  python3 - "$file" "$min" "$skips" <<'PY'
import re, sys
m = re.search(r'\+(\d+)(?: ~(\d+))?: All tests passed!',open(sys.argv[1]).read())
assert m and int(m[1]) >= int(sys.argv[2]) and int(m[2] or 0) == int(sys.argv[3]), m
print('Verified',sys.argv[1],m[0])
PY
}
suite schema 1 0 test/features/clash_schema_test.dart --plain-name 'the Concord tiers are generated from the core schema'
suite recovery 6 0 test/providers/ohos_recovery_test.dart
suite vpn 5 0 test/providers/setup_ohos_test.dart
suite targeted 5 0 test/lint/length_ratchet_test.dart test/common/release_version_test.dart test/database/backup_task_test.dart
suite personal 5 0 --dart-define=FLCLASH_PERSONAL=true test/widgets/personal_build_test.dart
suite home 1 0 test/pages/home_test.dart --plain-name 'pending profile save blocks reentry and back'
suite full 6853 86
