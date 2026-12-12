#!/usr/bin/env bash
# Applies supabase/migrations to a throwaway Supabase Postgres container and
# runs the pgTAP files in supabase/tests/database. Nothing outside the
# container is touched, and the container is removed on exit.
#
# Usage: tool/db_test.sh [test-file ...]
#   DOCKER        docker command to use (default: docker)
#   BOOP_DB_IMAGE image to test against (default below; match your project)
set -euo pipefail

cd "$(dirname "$0")/.."

DOCKER=${DOCKER:-docker}
IMAGE=${BOOP_DB_IMAGE:-supabase/postgres:17.12.0.006}
NAME="boop-db-test-$$"

if [ "$#" -gt 0 ]; then
  TESTS=("$@")
else
  TESTS=(supabase/tests/database/*.test.sql)
fi

cleanup() { $DOCKER rm -f "$NAME" >/dev/null 2>&1 || true; }
trap cleanup EXIT

echo "starting $IMAGE"
$DOCKER run -d --name "$NAME" -e POSTGRES_PASSWORD=postgres "$IMAGE" >/dev/null

psql_as() {
  local user=$1
  shift
  $DOCKER exec -i "$NAME" psql -h localhost -U "$user" -d postgres \
    -v ON_ERROR_STOP=1 -X -q "$@"
}

# The image restarts once after its init scripts; wait for the real server.
ready=0
for _ in $(seq 1 90); do
  if psql_as postgres -At -c 'select 1' >/dev/null 2>&1; then
    sleep 2
    if psql_as postgres -At -c 'select 1' >/dev/null 2>&1; then
      ready=1
      break
    fi
  fi
  sleep 1
done
if [ "$ready" -ne 1 ]; then
  echo "database did not become ready" >&2
  exit 1
fi

psql_as supabase_admin <tool/db_test/auth_shim.sql
for migration in supabase/migrations/*.sql; do
  echo "migrate $(basename "$migration")"
  psql_as postgres -1 <"$migration" >/dev/null
done

failed=0
for test in "${TESTS[@]}"; do
  if ! output=$(psql_as postgres -At <"$test" 2>&1); then
    echo "FAIL $test (psql error)"
    echo "$output"
    failed=1
    continue
  fi
  planned=$(printf '%s\n' "$output" | sed -n 's/^1\.\.\([0-9]*\)$/\1/p' | head -1)
  passed=$(printf '%s\n' "$output" | grep -c '^ok ' || true)
  if printf '%s\n' "$output" | grep -q '^not ok' || [ -z "$planned" ] || [ "$passed" != "$planned" ]; then
    echo "FAIL $test ($passed/${planned:-?} passed)"
    printf '%s\n' "$output" | grep -E -A6 '^(not ok|# )' || printf '%s\n' "$output"
    failed=1
  else
    echo "ok   $test ($passed/$planned)"
  fi
done

exit "$failed"
