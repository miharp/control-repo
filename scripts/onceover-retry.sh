#!/usr/bin/env bash
#
# Runs onceover, and runs it again if it could not fetch the modules.
#
# On every run, onceover fetches each Git module in the Puppetfile from GitHub.
# One refused connection fails the whole run, which happens now and then on
# GitHub's runners. A failure for any other reason, such as a role that does
# not compile, is not tried again.
#
# Usage: scripts/onceover-retry.sh run spec --auto_vendored
#
# ONCEOVER_ATTEMPTS sets how often to try, 3 by default.

set -u -o pipefail

attempts="${ONCEOVER_ATTEMPTS:-3}"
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

  echo "::warning::onceover could not fetch the modules (attempt $attempt of $attempts), trying again"
  sleep $((attempt * 10))
  attempt=$((attempt + 1))
done
