#!/usr/bin/env bash
# Local CI: the same jobs as .github/workflows/ci.yml, run on this machine (hosted minutes are spent only on demand).
#
#   scripts/ci-local.sh            core on Node 20.19 / 22 / 24, then UI on 22, then the pinned-container e2e
#   scripts/ci-local.sh --quick    core on the current Node only (scripts/verify.sh --no-ui)
#   scripts/ci-local.sh --no-e2e   skip the container e2e
#
# Needs nvm (~/.nvm) for the Node matrix and docker/podman for the e2e. Run on a quiet machine: the timing tests flake under heavy load.
set -uo pipefail
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)" || exit 2

QUICK=0; E2E=1
for a in "$@"; do case "$a" in --quick) QUICK=1 ;; --no-e2e) E2E=0 ;; *) echo "ci-local: unknown option $a" >&2; exit 2 ;; esac; done

FAIL=0
# nvm version if installed, else the system Node when its major matches (e.g. a distro-packaged 22).
use_node() { nvm use "$1" >/dev/null 2>&1 && return 0; nvm use system >/dev/null 2>&1 && [ "$(node -p 'process.versions.node.split(".")[0]')" = "${1%%.*}" ]; }
step() { echo; echo "=== ci-local: $1 ==="; }
run() { "$@" || { echo "ci-local: FAILED: $*" >&2; FAIL=1; }; }

if [ "$QUICK" = 1 ]; then
  step "core ($(node -v))"; run scripts/verify.sh --no-ui
  [ "$FAIL" = 0 ] && echo "ci-local: PASS (quick)"; exit "$FAIL"
fi

# shellcheck disable=SC1091
[ -s "$HOME/.nvm/nvm.sh" ] && . "$HOME/.nvm/nvm.sh" || { echo "ci-local: nvm not found; use --quick" >&2; exit 2; }
for v in 20.19 22 24; do
  if use_node "$v"; then step "core on Node $(node -v)"; run scripts/verify.sh --no-ui
  else echo "ci-local: Node $v not installed (nvm install $v)" >&2; FAIL=1; fi
done
use_node 22
step "ui on Node $(node -v)"; run scripts/verify.sh --no-e2e
if [ "$E2E" = 1 ]; then step "e2e (pinned container)"; run npm run ui:e2e:container; fi

[ "$FAIL" = 0 ] && echo "ci-local: PASS" || echo "ci-local: FAIL"
exit "$FAIL"
