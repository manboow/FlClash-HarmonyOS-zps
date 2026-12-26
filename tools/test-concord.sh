#!/usr/bin/env bash
set -euo pipefail
cd "${1:?applied Concord checkout required}"
rustc -Vv
cargo -V
report="${RUNNER_TEMP:-${TMPDIR:-/tmp}}"
cargo test --locked -p concord-config --test tiers 2>&1 | tee "$report/tiers.log"
grep -Fq 'guarded_pair_is_an_explicit_group_tier ... ok' "$report/tiers.log"
cargo test --locked -p concord-group 2>&1 | tee "$report/groups.log"
python3 - "$report" <<'PY'
from pathlib import Path
import re, sys
root = Path(sys.argv[1])
log = (root / 'groups.log').read_text()
tests = re.findall(r'fn (guarded_pair_\w+)\(', Path('crates/group/src/tests/guarded_pair.rs').read_text())
tests.append('guarded_pair_uses_complete_rounds_and_holds_the_backup')
assert len(tests) >= 10, tests
for name in tests:
    assert f'::{name} ... ok' in log, name
counts = re.findall(r'test result: ok\. (\d+) passed; 0 failed; (\d+) ignored;', log)
assert counts and sum(int(n) for n, _ in counts) >= 359, counts
assert sum(int(n) for _, n in counts) == 3, counts
print('Verified guarded pair tests:', len(tests))
PY
