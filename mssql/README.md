# Microsoft SQL Server

[![2025](https://ghcr-badge.egpl.dev/keecon/mssql/latest_tag?label=2025&ignore=2025,2022*,2019*,2017*,*ubuntu*)](https://github.com/orgs/keecon/packages/container/package/mssql)
[![2022](https://ghcr-badge.egpl.dev/keecon/mssql/latest_tag?label=2022&ignore=2022,2025*,2019*,2017*,*ubuntu*)](https://github.com/orgs/keecon/packages/container/package/mssql)
[![2019](https://ghcr-badge.egpl.dev/keecon/mssql/latest_tag?label=2019&ignore=2019,2025*,2022*,2017*,*ubuntu*)](https://github.com/orgs/keecon/packages/container/package/mssql)

- 2025, 2022, 2019를 관리합니다. 공식 이미지(`mcr.microsoft.com/mssql/server`)에 초기화 SQL 기능을 더한 이미지입니다.
  - 태그는 `2025`, `2025-CU11`, `2025-CU11-GDR1-ubuntu-24.04` 형식입니다. 버전별 최신 CU·GDR을 따릅니다.
  - 2017의 신규 빌드와 배포는 중단했으며 기존 `2017*` 태그는 갱신되지 않습니다.
- 데이터 디렉터리(`/var/opt/mssql/data`)가 비어 있는 최초 기동에서만 `/usr/local/mssql/init.d/*.sql`을 파일 이름 순서로 한 번 실행합니다.
  - 초기화는 내부 포트의 임시 서버에서 실행하므로, 1433 포트는 초기화가 끝난 뒤에 열립니다. 재시작이나 스크립트의 "이미 생성됨" 검사가 필요 없습니다.
  - SQL 오류가 하나라도 나면 컨테이너가 종료합니다. 이후 기동도 실패하므로 데이터 볼륨을 지우고 다시 시작하세요.
  - 기존 데이터가 있는 볼륨에서는 초기화를 실행하지 않습니다.
- `sqlservr`가 PID 1로 실행되어 `docker stop` 시 정상 종료합니다.
- `sqlcmd`는 `/opt/mssql-tools18/bin/sqlcmd -C`를 사용하세요. 이전 경로 `/opt/mssql-tools/bin/sqlcmd`는 호환용으로 남겨 두었습니다.

```yaml
services:
  mssql:
    image: ghcr.io/keecon/mssql:2022
    stop_grace_period: 30s # 종료 시 checkpoint에 10초 이상 걸릴 수 있습니다
    environment:
    - ACCEPT_EULA=Y
    - MSSQL_SA_PASSWORD=${MSSQL_SA_PASSWORD}
    volumes:
    - ./data:/var/opt/mssql
    - ./setup.sql:/usr/local/mssql/init.d/setup.sql:ro
```
