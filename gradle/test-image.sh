#!/bin/bash
# Smoke test for a built gradle image: JDK and tool versions, and ./gradlew without a Gradle download.
set -euo pipefail

if [[ $# -ne 3 ]]; then
	echo "usage: $0 <image> <java-major> <gradle-version>" >&2
	exit 2
fi

# --network none makes ./gradlew fail if the preloaded distribution is not found.
docker run --rm --platform linux/amd64 --network none -e JAVA_MAJOR="$2" -e GRADLE_VERSION="$3" "$1" sh -euc '
	javac -version 2>&1 | grep "^javac $JAVA_MAJOR\."
	git --version
	test "$(echo "\$JAVA_MAJOR" | envsubst)" = "$JAVA_MAJOR"
	ncp-iam-authenticator version

	mkdir /tmp/app
	cd /tmp/app
	touch settings.gradle
	"$GRADLE_USER_HOME"/wrapper/dists/gradle-"$GRADLE_VERSION"-bin/*/gradle-"$GRADLE_VERSION"/bin/gradle \
		wrapper --offline --no-daemon --gradle-version "$GRADLE_VERSION"
	./gradlew --version | grep "^Gradle $GRADLE_VERSION$"
'

echo "PASS: $1"
