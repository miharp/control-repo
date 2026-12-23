#!/usr/bin/env bash
#
# Runs onceover, and runs it again if it could not fetch the modules.
#
# On every run, onceover fetches each Git module in the Puppetfile from GitHub.
# One refused connection fails the whole run. GitHub refuses connections now
# and then, in bursts that can last a few minutes, so the pauses between the
# attempts grow: 30, 60 and 120 seconds. A failure for any other reason, such
# as a role that does not compile, is not tried again.
#
# Usage: scripts/onceover-retry.sh run spec --auto_vendored
#
# ONCEOVER_ATTEMPTS sets how often to try, 4 by default.

set -u -o pipefail

attempts="${ONCEOVER_ATTEMPTS:-4}"
fetch_failed='r10k could not install all required modules'

log="$(mktemp)"
trap 'rm -f "$log"' EXIT

# The catalog_diff plugin keeps the output of its two onceover runs in files.
logs=("$log")
case " $* " in
  *' catalog_diff '*) logs+=(.onceover/catalog_diff/old.log .onceover/catalog_diff/new.log) ;;
esac

attempt=1
while true; do
  bundle exec onceover "$@" 2>&1 | tee "$log"
  status="${PIPESTATUS[0]}"

  [ "$status" -eq 0 ] && exit 0
  grep -qsF "$fetch_failed" "${logs[@]}" || exit "$status"
  [ "$attempt" -ge "$attempts" ] && exit "$status"

  pause=$((30 * 2 ** (attempt - 1)))
  echo "::warning::onceover could not fetch the modules (attempt $attempt of $attempts), trying again in $pause seconds"
  sleep "$pause"
  attempt=$((attempt + 1))
done
