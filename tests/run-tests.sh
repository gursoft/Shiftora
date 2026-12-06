#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
BUILD_DIR=$(mktemp -d)
trap 'rm -rf "$BUILD_DIR"' EXIT
javac -encoding UTF-8 -d "$BUILD_DIR" app/src/main/java/com/gursoft/shiftora/AlarmRules.java tests/AlarmRulesTest.java
java -cp "$BUILD_DIR" com.gursoft.shiftora.AlarmRulesTest
