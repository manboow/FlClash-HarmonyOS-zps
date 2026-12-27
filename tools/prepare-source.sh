#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${1:?pass a fresh FlClash-ohos checkout}"
test "$(git rev-parse HEAD)" = 178e263dd23200ca2ebd667a0f850e8867f6650f
test "$(git -C concord rev-parse HEAD)" = 75f4014f32e149732979cf167485820199263400
test "$(git -C plugins/prism_ui rev-parse HEAD)" = c661c8040033daac613f12e8bedae0f4d061e69f
test -z "$(git status --porcelain --ignore-submodules=none)"
# Normalize the upstream trailing spaces on the removed callback line.
sed -i 's/^    })    $/    })/' ohos/entry/src/main/ets/managers/NotificationManager.ets
for part in app network background lifecycle; do
  git apply --check --whitespace=error-all "$root/patches/$part.patch"
  git apply "$root/patches/$part.patch"
done
cp "$root/patches/ai-guard.patch" .github/patches/
git -C concord apply ../.github/patches/concord_ohos.patch
git -C concord apply --check --whitespace=error-all ../.github/patches/ai-guard.patch
git -C concord apply ../.github/patches/ai-guard.patch
git -C plugins/prism_ui apply ../../.github/patches/prism_ui_ohos.patch
python3 - "$root/version/v0.97-zps-2/modified-files.sha256" <<'PY'
import hashlib, pathlib, sys
files = pathlib.Path(sys.argv[1]).read_text().splitlines()
assert len(files) >= 35
for row in files:
    expected, path = row.split('  ', 1)
    if hashlib.sha256(pathlib.Path(path).read_bytes()).hexdigest() != expected:
        raise SystemExit('Source differs: ' + path)
print('Checked', len(files), 'modified application and Concord source files')
PY
