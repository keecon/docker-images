# Gradle 빌드 이미지

[![JDK 25](https://ghcr-badge.egpl.dev/keecon/gradle/latest_tag?label=JDK%2025&ignore=9-*,*-jdk21,*-jdk8,main-*)](https://github.com/orgs/keecon/packages/container/package/gradle)
[![JDK 21](https://ghcr-badge.egpl.dev/keecon/gradle/latest_tag?label=JDK%2021&ignore=8-*,*-jdk25,*-jdk8,main-*)](https://github.com/orgs/keecon/packages/container/package/gradle)

- NCP SourceBuild에서 `./gradlew jib`을 실행하는 `linux/amd64` 이미지입니다: `ghcr.io/keecon/gradle:9.9.0-jdk25`, `ghcr.io/keecon/gradle:8.14.7-jdk21`.
  - `9-jdk25`, `8-jdk21`은 각 최신 배포 이미지를 가리키는 이동 태그입니다. Gradle 버전을 wrapper와 맞추려면 전체 버전 태그를 사용하세요.
- Debian 13 slim에 Temurin JDK, Git, curl, `envsubst`, `ncp-iam-authenticator`를 포함합니다. `kubectl`은 포함하지 않습니다.
- 태그의 Gradle 배포판(`-bin`)을 미리 담아, 앱의 `distributionUrl`이 같으면 `./gradlew`가 Gradle을 내려받지 않습니다.
  - 버전이 다르면 wrapper가 해당 버전을 내려받아 실행합니다.
- 이미지 태그는 jib과 같은 axion-release 값을 사용하세요.

```sh
export IMAGE_TAG=$(./gradlew currentVersion -q -Prelease.quiet --no-daemon)
```

## 다른 레지스트리에 올리기

사내 레지스트리나 NCP Container Registry에서 이미지를 받아야 할 때 사용합니다. `ghcr.io/keecon/gradle`은 공개 이미지이므로 원본 쪽 로그인은 필요 없습니다.

1. 대상 레지스트리에 로그인합니다. NCP Container Registry는 사용자 이름에 Access Key ID, 비밀번호에 Secret Key를 사용합니다.

   ```sh
   TARGET=<registry-name>.<region-code>.ncr.ntruss.com
   docker login -u <access-key-id> "$TARGET"
   ```

2. 이미지를 복사합니다. 로컬에 내려받지 않고 레지스트리 사이에서 복사하며, 다이제스트가 원본과 같습니다.

   ```sh
   TAG=9.9.0-jdk25
   docker buildx imagetools create --tag "$TARGET/gradle:$TAG" "ghcr.io/keecon/gradle:$TAG"
   ```

3. 다이제스트가 원본과 같은지 확인합니다.

   ```sh
   docker buildx imagetools inspect "ghcr.io/keecon/gradle:$TAG" | grep Digest
   docker buildx imagetools inspect "$TARGET/gradle:$TAG" | grep Digest
   ```

`buildx`를 쓸 수 없으면 내려받아 올립니다. 이때는 다이제스트가 원본과 다를 수 있습니다.

```sh
docker pull --platform linux/amd64 "ghcr.io/keecon/gradle:$TAG"
docker tag "ghcr.io/keecon/gradle:$TAG" "$TARGET/gradle:$TAG"
docker push "$TARGET/gradle:$TAG"
```

- 복사한 이미지는 자동으로 갱신되지 않습니다. 새 버전이 나오면 다시 복사하세요.
- SourceBuild에서 사용하려면 빌드 환경 이미지 출처를 Container Registry로 선택합니다.
