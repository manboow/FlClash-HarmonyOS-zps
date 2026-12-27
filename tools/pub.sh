#!/usr/bin/env bash
set -euo pipefail
for attempt in 1 2 3 4 5; do
  if flutter pub get | tee "$RUNNER_TEMP/pub.log"; then
    python3 - "$RUNNER_TEMP/pub.log" <<'PY'
import re,sys
changes = dict(re.findall(r'^[+<>*-] (\w+) (\S+)(?= |$)',open(sys.argv[1]).read(),re.M))
expected = dict(dbus='0.7.15',image_picker_ohos='0.8.13+7',path_provider_foundation='2.5.1',
                path_provider_ohos='2.2.17',shared_preferences_ohos='2.5.4',url_launcher_ohos='6.3.2',objective_c='9.5.0')
assert changes == expected, changes
lock = open('pubspec.lock').read()
for name, rev in [('image_picker_ohos','1af985'),('path_provider_ohos','d4e49d'),('shared_preferences_ohos','143d83'),('url_launcher_ohos','ae4494')]:
    assert re.search(r'^  '+name+r':\n(?:    .*\n)*?      resolved-ref: "?'+rev,lock,re.M),name
PY
    sha256sum pubspec.lock
    exit 0
  fi
  sleep 20
done
exit 1
