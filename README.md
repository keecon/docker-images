# docker-images

`ghcr.io/keecon`에 배포하는 도커 이미지를 관리합니다. 태그와 사용 방법은 각 이미지의 문서를 참고하세요.

## [OpenTelemetry Java Agent](open-telemetry/agent/README.md)

[![JDK 25](https://ghcr-badge.egpl.dev/keecon/open-telemetry/latest_tag?label=JDK%2025&ignore=2-*,*-jre*,*-alpine,*-ffmpeg,*tomcat*,*-jdk17*,*-jdk21*)](https://github.com/orgs/keecon/packages/container/package/open-telemetry)
[![JDK 21](https://ghcr-badge.egpl.dev/keecon/open-telemetry/latest_tag?label=JDK%2021&ignore=2-*,*-jre*,*-alpine,*-ffmpeg,*tomcat*,*-jdk17*,*-jdk25*)](https://github.com/orgs/keecon/packages/container/package/open-telemetry)
[![JDK 17](https://ghcr-badge.egpl.dev/keecon/open-telemetry/latest_tag?label=JDK%2017&ignore=2-*,*-jre*,*-alpine,*-ffmpeg,*tomcat*,*-jdk21*,*-jdk25*)](https://github.com/orgs/keecon/packages/container/package/open-telemetry)

OpenTelemetry Java Agent를 포함한 Temurin JDK·JRE 이미지입니다.

## [Microsoft SQL Server](mssql/README.md)

[![2025](https://ghcr-badge.egpl.dev/keecon/mssql/latest_tag?label=2025&ignore=2025,2022*,2019*,2017*,*ubuntu*)](https://github.com/orgs/keecon/packages/container/package/mssql)
[![2022](https://ghcr-badge.egpl.dev/keecon/mssql/latest_tag?label=2022&ignore=2022,2025*,2019*,2017*,*ubuntu*)](https://github.com/orgs/keecon/packages/container/package/mssql)
[![2019](https://ghcr-badge.egpl.dev/keecon/mssql/latest_tag?label=2019&ignore=2019,2025*,2022*,2017*,*ubuntu*)](https://github.com/orgs/keecon/packages/container/package/mssql)

공식 이미지에 최초 기동 시 SQL 초기화 기능을 더한 이미지입니다.

## [Gradle 빌드 이미지](gradle/README.md)

[![JDK 25](https://ghcr-badge.egpl.dev/keecon/gradle/latest_tag?label=JDK%2025&ignore=9-*,*-jdk21,*-jdk8,main-*)](https://github.com/orgs/keecon/packages/container/package/gradle)
[![JDK 21](https://ghcr-badge.egpl.dev/keecon/gradle/latest_tag?label=JDK%2021&ignore=8-*,*-jdk25,*-jdk8,main-*)](https://github.com/orgs/keecon/packages/container/package/gradle)

NCP SourceBuild에서 `./gradlew jib`을 실행하는 이미지입니다.
