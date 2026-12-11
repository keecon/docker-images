ARG BASE_IMAGE
FROM ${BASE_IMAGE}

USER root
COPY --chmod=755 bin/entrypoint.sh /usr/local/mssql/bin/entrypoint.sh
COPY --chmod=755 bin/sqlcmd-compat.sh /opt/mssql-tools/bin/sqlcmd
RUN mkdir -p /usr/local/mssql/init.d
USER mssql

WORKDIR /usr/local/mssql
ENTRYPOINT ["/usr/local/mssql/bin/entrypoint.sh"]
CMD []
