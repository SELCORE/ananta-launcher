#!/bin/bash
# ./smoke.sh [app] -> starts the built app 40 times with its own data folder, without bringing it to the front, and fails when
# one start ends by itself. Everything else can pass while the app crashes at its start, and not every time: an early build did in one
# of five at times, in the first second, once the video was there.
set -euo pipefail
cd "$(dirname "$0")"
APP="${1:-build/app.noindex/Ananta Launcher.app}"
DATA="$(mktemp -d)"; trap 'rm -rf "$DATA"' EXIT
bad=0
for run in $(seq 40); do
  before=" $(pgrep -x AnantaLauncher | tr '\n' ' ' || true)"
  open -n -g --env ANANTA_HOME="$DATA" "$APP"
  sleep 0.4; pid=""
  for p in $(pgrep -x AnantaLauncher || true); do case "$before" in *" $p "*) ;; *) pid=$p ;; esac; done
  if [ "$run" = 1 ]; then for _ in $(seq 60); do compgen -G "$DATA/cache/art/*.mp4" >/dev/null && break; sleep 0.5; done; fi
  sleep 1.4
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then kill "$pid"; else echo "start $run ended by itself" >&2; bad=$((bad + 1)); fi
  sleep 0.3
  # the second half with the icon in the menu bar
  if [ "$run" = 20 ]; then echo '{"menuBar":true}' > "$DATA/settings.json"; fi
done
[ $bad = 0 ] || { echo "$bad of 40 starts failed" >&2; exit 1; }
echo "40 starts stayed open"
