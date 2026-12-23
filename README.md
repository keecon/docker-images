# docker-images

## OpenTelemetry Java Agent

[![JDK 25](https://ghcr-badge.egpl.dev/keecon/open-telemetry/latest_tag?label=JDK%2025&ignore=2-*,*-jre*,*-alpine,*-ffmpeg,*tomcat*,*-jdk17*,*-jdk21*)](https://github.com/orgs/keecon/packages/container/package/open-telemetry)
[![JDK 21](https://ghcr-badge.egpl.dev/keecon/open-telemetry/latest_tag?label=JDK%2021&ignore=2-*,*-jre*,*-alpine,*-ffmpeg,*tomcat*,*-jdk17*,*-jdk25*)](https://github.com/orgs/keecon/packages/container/package/open-telemetry)
[![JDK 17](https://ghcr-badge.egpl.dev/keecon/open-telemetry/latest_tag?label=JDK%2017&ignore=2-*,*-jre*,*-alpine,*-ffmpeg,*tomcat*,*-jdk21*,*-jdk25*)](https://github.com/orgs/keecon/packages/container/package/open-telemetry)

- Agent 2.x와 Temurin Java LTS 25·21·17을 관리합니다.
  - 각 버전은 JDK·JRE 기본(Debian 13 slim) 이미지와 FFmpeg 이미지를 제공합니다.
  - 기본 이미지의 JDK는 distroless와 같은 Adoptium Debian 저장소의 Temurin이며, 셸과 coreutils를 포함합니다.
  - JRE는 Debian 13 기반 distroless 이미지도 제공합니다: `2-jre25-distroless`, `2-jre21-distroless`, `2-jre17-distroless`.
  - Distroless 이미지에는 셸이 없으며, 베이스 이미지 갱신을 반영하려면 재빌드해야 합니다.
- 모든 이미지의 기본 사용자는 root이며, `nonroot`(uid/gid 65532) 사용자가 함께 존재합니다.
  - 필요하면 `USER nonroot`, `docker run --user 65532` 또는 Kubernetes `runAsUser: 65532`로 전환하세요.
- 배지는 각 JDK 기본 이미지의 최신 배포 태그입니다.
  - `2-jdk25`, `2-jdk21`, `2-jdk17` 태그도 사용할 수 있습니다.
- 새 Java LTS를 추가하면 가장 오래된 LTS의 신규 빌드와 배포를 중단합니다.
  - 기존 Temurin JDK와 JRE는 같은 패치·빌드 버전으로 함께 갱신합니다. Distroless는 베이스 이미지(`:latest`) 갱신을 반영하려면 재빌드가 필요하며, Temurin 버전은 distroless와 일치시킵니다.
- OpenTelemetry 이미지를 갱신할 때는 Google distroless(`gcr.io/distroless/java*-debian*`)를 기준으로 Debian 릴리스, Temurin 버전, 사용자(nonroot 65532)·`LANG` 등 관련 설정을 맞춥니다.
- Tomcat 이미지는 제공하지 않습니다. 지원되는 Tomcat 이미지에 [Java Agent](https://opentelemetry.io/docs/zero-code/java/agent/getting-started/)를 직접 설치하세요.
- FFmpeg 이미지는 Debian 13 distroless와 Debian FFmpeg 패키지를 사용합니다.
- `jdkXX-alpine`, `jreXX-alpine`, `jdkXX-ffmpeg` 태그의 신규 배포는 중단했으며 기존 태그는 갱신되지 않습니다.

## Microsoft SQL Server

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

## Gradle 빌드 이미지

- NCP SourceBuild에서 `./gradlew jib`을 실행하는 `linux/amd64` 이미지입니다: `ghcr.io/keecon/gradle:9.9.0-jdk25`, `ghcr.io/keecon/gradle:8.14.7-jdk21`.
  - `9-jdk25`, `8-jdk21`은 각 최신 배포 이미지를 가리키는 이동 태그입니다. Gradle 버전을 wrapper와 맞추려면 전체 버전 태그를 사용하세요.
- Debian 13 slim에 Temurin JDK, Git, curl, `envsubst`, `ncp-iam-authenticator`를 포함합니다. `kubectl`은 포함하지 않습니다.
- 태그의 Gradle 배포판(`-bin`)을 미리 담아, 앱의 `distributionUrl`이 같으면 `./gradlew`가 Gradle을 내려받지 않습니다.
  - 버전이 다르면 wrapper가 해당 버전을 내려받아 실행합니다.
- 이미지 태그는 jib과 같은 axion-release 값을 사용하세요.

```sh
export IMAGE_TAG=$(./gradlew currentVersion -q -Prelease.quiet --no-daemon)
```
