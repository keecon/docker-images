#!/bin/sh
# shortcut: keeps the pre-CU28 /opt/mssql-tools/bin/sqlcmd path working; remove once callers use /opt/mssql-tools18/bin/sqlcmd -C
exec /opt/mssql-tools18/bin/sqlcmd -C "$@"
