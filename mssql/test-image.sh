#!/bin/bash
# Smoke test for a built mssql image: one-time init, no rerun on restart, failure handling,
# clean docker stop, and the legacy sqlcmd path.
set -euo pipefail

if [[ $# -ne 1 ]]; then
	echo "usage: $0 <image>" >&2
	exit 2
fi

image=$1
password='Smoke-Test-Passw0rd'
run_id="mssql-test-$$"
init_dir=$(mktemp -d)
bad_dir=$(mktemp -d)

cleanup() {
	docker rm -f "$run_id-ok" "$run_id-bad" "$run_id-empty" >/dev/null 2>&1 || true
	docker volume rm "$run_id-ok" "$run_id-bad" >/dev/null 2>&1 || true
	rm -rf "$init_dir" "$bad_dir"
}
trap cleanup EXIT

fail() {
	echo "FAIL: $*" >&2
	exit 1
}

# The container user (uid 10001) must be able to read the bind-mounted scripts.
cat >"$init_dir/01-create.sql" <<'SQL'
CREATE DATABASE InitTest;
GO
CREATE TABLE InitTest.dbo.runs (id INT IDENTITY PRIMARY KEY, script SYSNAME NOT NULL);
INSERT INTO InitTest.dbo.runs (script) VALUES ('01');
GO
SQL
cat >"$init_dir/02-insert.sql" <<'SQL'
INSERT INTO InitTest.dbo.runs (script) VALUES ('02');
GO
SQL
printf "RAISERROR('expected failure', 16, 1);\nGO\n" >"$bad_dir/01-fail.sql"
chmod 755 "$init_dir" "$bad_dir"
chmod 644 "$init_dir"/*.sql "$bad_dir"/*.sql

start() {
	local name=$1
	shift
	docker run -d --platform linux/amd64 --name "$name" \
		-e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD="$password" "$@" "$image" >/dev/null
}

query() {
	docker exec "$1" /opt/mssql-tools18/bin/sqlcmd -C -S localhost -U sa -P "$password" -b -h -1 -Q "SET NOCOUNT ON; $2" 2>/dev/null | tr -d '[:space:]'
}

# Waits until the query returns the expected value; fails if the container stops first.
wait_for() {
	local name=$1 sql=$2 expected=$3 waited
	for (( waited = 0; waited < 240; waited += 3 )); do
		[[ $(docker inspect -f '{{.State.Running}}' "$name") == true ]] ||
			{ docker logs "$name" | tail -20 >&2; fail "$name stopped while waiting for: $sql"; }
		[[ $(query "$name" "$sql" || true) == "$expected" ]] && return 0
		sleep 3
	done
	docker logs "$name" | tail -20 >&2
	fail "$name: '$sql' did not return '$expected' within 240s"
}

wait_exit() {
	local name=$1 waited
	for (( waited = 0; waited < 240; waited += 3 )); do
		[[ $(docker inspect -f '{{.State.Running}}' "$name") == false ]] && return 0
		sleep 3
	done
	fail "$name did not exit within 240s"
}

stop_cleanly() {
	local name=$1 started code
	started=$(date +%s)
	docker stop -t 30 "$name" >/dev/null
	code=$(docker inspect -f '{{.State.ExitCode}}' "$name")
	[[ $code != 137 ]] || fail "$name was killed on docker stop (exit 137)"
	echo "ok: $name stopped in $(( $(date +%s) - started ))s with exit $code"
}

echo "== init runs once, in order, without a restart"
start "$run_id-ok" -v "$run_id-ok:/var/opt/mssql" -v "$init_dir:/usr/local/mssql/init.d:ro"
wait_for "$run_id-ok" "SELECT STRING_AGG(script, ',') WITHIN GROUP (ORDER BY id) FROM InitTest.dbo.runs" "01,02"
[[ $(docker inspect -f '{{.RestartCount}}' "$run_id-ok") == 0 ]] || fail "container restarted during init"
echo "ok: init scripts ran in order"

echo "== legacy sqlcmd path"
docker exec "$run_id-ok" /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P "$password" -b -Q "SELECT 1" >/dev/null ||
	fail "/opt/mssql-tools/bin/sqlcmd did not connect"
echo "ok: /opt/mssql-tools/bin/sqlcmd works"

echo "== clean stop and no rerun on restart"
stop_cleanly "$run_id-ok"
docker start "$run_id-ok" >/dev/null
wait_for "$run_id-ok" "SELECT COUNT(*) FROM InitTest.dbo.runs" "2"
echo "ok: init did not rerun"

echo "== failing init stops the container and blocks later starts"
start "$run_id-bad" -v "$run_id-bad:/var/opt/mssql" -v "$bad_dir:/usr/local/mssql/init.d:ro"
wait_exit "$run_id-bad"
[[ $(docker inspect -f '{{.State.ExitCode}}' "$run_id-bad") != 0 ]] || fail "failing init exited with 0"
docker start "$run_id-bad" >/dev/null
wait_exit "$run_id-bad"
docker logs "$run_id-bad" 2>&1 | grep -q 'previous initialization did not finish' ||
	fail "second start did not report the unfinished init"
echo "ok: failed init is reported on every start"

echo "== no init scripts behaves like the base image"
start "$run_id-empty"
wait_for "$run_id-empty" "SELECT 1" "1"
stop_cleanly "$run_id-empty"

echo "PASS: $image"
