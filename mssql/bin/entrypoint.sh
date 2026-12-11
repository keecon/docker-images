#!/bin/bash
# Runs /usr/local/mssql/init.d/*.sql once, when the data directory is empty, against a
# temporary server on a private port, so clients and healthchecks reach the server only after init.
# Then execs sqlservr as PID 1 so docker stop shuts it down cleanly.
set -euo pipefail

SQLSERVR=/opt/mssql/bin/sqlservr
SQLCMD=/opt/mssql-tools18/bin/sqlcmd
INIT_DIR=/usr/local/mssql/init.d
DATA_DIR=/var/opt/mssql/data
PENDING=/var/opt/mssql/.init-pending
READY_TIMEOUT=120
INIT_PORT=14339

sqlcmd_sa() {
	SQLCMDPASSWORD="$MSSQL_SA_PASSWORD" "$SQLCMD" -C -S "localhost,$INIT_PORT" -U sa -b "$@"
}

is_ready() {
	local state
	state=$(sqlcmd_sa -h -1 -Q 'SET NOCOUNT ON; SELECT SUM(state) FROM sys.databases' 2>/dev/null) &&
		[[ ${state//[[:space:]]/} == 0 ]]
}

if [[ -e $PENDING ]]; then
	echo "init: a previous initialization did not finish; remove the /var/opt/mssql volume and start again" >&2
	exit 1
fi

shopt -s nullglob
scripts=("$INIT_DIR"/*.sql)

if (( ${#scripts[@]} > 0 )) && [[ -z $(ls -A "$DATA_DIR" 2>/dev/null) ]]; then
	touch "$PENDING"
	MSSQL_TCP_PORT=$INIT_PORT "$SQLSERVR" &
	pid=$!
	trap 'kill -TERM "$pid"; wait "$pid"; exit 143' TERM INT

	for (( waited = 0; ; waited += 2 )); do
		kill -0 "$pid" 2>/dev/null || { echo "init: SQL Server exited during startup" >&2; exit 1; }
		is_ready && break
		(( waited < READY_TIMEOUT )) || { echo "init: SQL Server was not ready within ${READY_TIMEOUT}s" >&2; exit 1; }
		sleep 2
	done

	for script in "${scripts[@]}"; do
		echo "init: running $script"
		sqlcmd_sa -i "$script" || { echo "init: $script failed" >&2; exit 1; }
	done

	sqlcmd_sa -Q 'SHUTDOWN' || kill -TERM "$pid" 2>/dev/null || true
	wait "$pid" || true
	trap - TERM INT
	rm -f "$PENDING"
	echo "init: done"
fi

exec "$SQLSERVR"
