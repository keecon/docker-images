FROM debian:13-slim

ARG JAVA_MAJOR
ARG TEMURIN_VERSION
ARG GRADLE_VERSION
ARG GRADLE_SHA256
ARG NCP_IAM_AUTHENTICATOR_VERSION=v1.3.0
ARG NCP_IAM_AUTHENTICATOR_SHA256=995897224a5b4cfebac22d12ebc1b10fa735602ef332f46c3a56a7f161327add

LABEL org.opencontainers.image.source=https://github.com/keecon/docker-images
LABEL org.opencontainers.image.version=${GRADLE_VERSION}-jdk${JAVA_MAJOR}
LABEL org.opencontainers.image.base.name=debian:13-slim

ENV LANG=C.UTF-8
ENV GRADLE_USER_HOME=/opt/gradle-home

# TEMURIN_VERSION uses the Docker tag form (25.0.5.1_2); the .deb version is 25.0.5.1.0+2-0.
RUN test -n "${JAVA_MAJOR}" \
    && test -n "${TEMURIN_VERSION}" \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl gettext-base git \
    && install -d -m 0755 /etc/apt/keyrings \
    && curl --fail --show-error --silent --location --retry 3 \
        https://packages.adoptium.net/artifactory/api/gpg/key/public --output /etc/apt/keyrings/adoptium.asc \
    && echo "deb [signed-by=/etc/apt/keyrings/adoptium.asc] https://packages.adoptium.net/artifactory/deb $(. /etc/os-release && echo "${VERSION_CODENAME}") main" \
        > /etc/apt/sources.list.d/adoptium.list \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        "temurin-${JAVA_MAJOR}-jdk=${TEMURIN_VERSION%_*}.0+${TEMURIN_VERSION#*_}-0" \
    && rm -rf /var/lib/apt/lists/*

RUN curl --fail --show-error --silent --location --retry 3 \
        "https://github.com/NaverCloudPlatform/ncp-iam-authenticator/releases/download/${NCP_IAM_AUTHENTICATOR_VERSION}/ncp-iam-authenticator_linux_amd64" \
        --output /usr/local/bin/ncp-iam-authenticator \
    && echo "${NCP_IAM_AUTHENTICATOR_SHA256}  /usr/local/bin/ncp-iam-authenticator" | sha256sum --check \
    && chmod 755 /usr/local/bin/ncp-iam-authenticator

# Running a generated wrapper stores the distribution where any project's ./gradlew with the same distributionUrl finds it.
RUN test -n "${GRADLE_VERSION}" \
    && test -n "${GRADLE_SHA256}" \
    && mkdir /tmp/seed \
    && cd /tmp/seed \
    && curl --fail --show-error --silent --location --retry 3 \
        "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip" --output gradle.zip \
    && echo "${GRADLE_SHA256}  gradle.zip" | sha256sum --check \
    && jar --extract --file gradle.zip \
    && touch settings.gradle \
    && GRADLE_USER_HOME=/tmp/seed/home sh "gradle-${GRADLE_VERSION}/bin/gradle" wrapper --no-daemon \
        --gradle-version "${GRADLE_VERSION}" --gradle-distribution-sha256-sum "${GRADLE_SHA256}" \
    && ./gradlew --version \
    && rm -rf /tmp/seed
