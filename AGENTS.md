# AGENTS.md

## OpenTelemetry 이미지 갱신 정책

OpenTelemetry 이미지를 갱신할 때는 Google distroless(`gcr.io/distroless/java<major>-debian13`)를 기준으로 관련 설정과 버전을 맞춥니다.

- 맞출 항목: Debian 릴리스, Temurin 버전, 사용자 `nonroot` 65532:65532, `LANG=C.UTF-8`
- 기준값 확인: `docker run --rm gcr.io/distroless/java<major>-debian13 -version`, `docker image inspect --format '{{json .Config.Env}}' <image>` (`JAVA_VERSION` 포함)
- 버전 위치
  - Agent 버전·SHA256: `open-telemetry/agent/otel-v2.env`
  - Temurin 버전: `.github/workflows/open-telemetry2-jdk{17,21,25}.yml`의 `build-java-images.sh` 인자
- 새 파일을 추가하면 워크플로 3개의 `paths:`(push, pull_request)에도 넣습니다. 빠지면 CI가 실행되지 않습니다.
- 검증
  - `python3 -m unittest discover -s open-telemetry/agent/tests` (Docker 불필요)
  - `open-telemetry/agent/build-java-images.sh <major> <temurin-version> false <variant>` (로컬은 `publish=false`)

## Microsoft SQL Server 이미지 갱신 정책

- 관리 버전은 2025, 2022, 2019입니다. 베이스 태그는 `.github/workflows/mssql.yml`의 `matrix.base` 한 곳에서 관리합니다.
- 베이스 태그는 버전별 최신 CU·GDR로 맞춥니다. 확인: `curl -s https://mcr.microsoft.com/v2/mssql/server/tags/list`
- Dockerfile은 `mssql/Dockerfile` 하나이며 `BASE_IMAGE` 인자로 버전을 고릅니다.
- 검증: `docker build --platform linux/amd64 --build-arg BASE_IMAGE=mcr.microsoft.com/mssql/server:<base> -t mssql:test mssql && mssql/test-image.sh mssql:test`

## Gradle 빌드 이미지 갱신 정책

- JDK·Gradle 버전은 `.github/workflows/gradle.yml`의 `matrix.include` 한 곳에서 관리합니다.
  - Gradle: 사용하는 앱의 `main` 브랜치 `gradle-wrapper.properties`와 맞춥니다. SHA256 확인: `curl -sL https://services.gradle.org/distributions/gradle-<version>-bin.zip.sha256`
  - Temurin: OpenTelemetry 이미지와 같은 버전을 사용합니다.
- 태그는 `<gradle>-jdk<major>`와 이동 태그 `<gradle-major>-jdk<major>`입니다. 이동 태그가 겹치지 않도록 같은 조합은 `matrix`에 하나만 둡니다.
- `ncp-iam-authenticator` 버전·SHA256은 `gradle/Dockerfile`의 `ARG` 기본값입니다.
- 버전을 바꾸면 `gradle/README.md`의 태그도 갱신합니다.
- 검증: `docker build --platform linux/amd64 --build-arg JAVA_MAJOR=<major> --build-arg TEMURIN_VERSION=<temurin> --build-arg GRADLE_VERSION=<gradle> --build-arg GRADLE_SHA256=<sha256> -t gradle:test gradle && gradle/test-image.sh gradle:test <major> <gradle>`

## 문서

- 최상위 `README.md`에는 이미지별 배지와 한 줄 설명만 둡니다. 상세 내용은 각 이미지 디렉터리의 `README.md`에 씁니다.

## 커밋

Conventional Commits 형식에 설명은 한국어로 씁니다. 예: `docs: README 이미지 안내 정리`
