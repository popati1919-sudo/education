#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
G="$ROOT/sources/EduGeyser"
F="$ROOT/sources/EduFloodgate"
MODE="${1:-baseline}"
OUT="$ROOT/out/$MODE"
mkdir -p "$OUT"
test "$(git -C "$G" rev-parse HEAD)" = f0dcdadd57d7207f621fdc221c4743be77cf82d8
test "$(git -C "$F" rev-parse HEAD)" = 0b93ea3d1506e2efee22886554a138d06b2f29a4
if [[ "$MODE" == native ]]; then
  git -C "$G" fetch --no-tags https://github.com/GeyserMC/Geyser.git 4883c9213f8ccaf5e5a7b24aa6f2fa8b3e33ec24
  if ! git -C "$G" -c user.name=education-ci -c user.email=ci@example.invalid merge --no-commit --no-ff FETCH_HEAD 2>&1 | tee "$OUT/merge.log"; then
    git -C "$G" diff --name-only --diff-filter=U > "$OUT/conflicts.txt"
    git -C "$G" status --short > "$OUT/merge-status.txt"
    echo "Native merge needs manual review; no compatibility claim."
    exit 2
  fi
  git -C "$G" submodule update --init --recursive
  git -C "$G" diff --cached --binary > "$OUT/native-merge.patch"
  grep -q "EDUCATION_CODEC" "$G/core/src/main/java/org/geysermc/geyser/network/bedrock/GameProtocol.java"
elif [[ "$MODE" != baseline ]]; then
  echo "Unknown mode: $MODE" >&2; exit 1
fi
git -C "$F" apply --check "$ROOT/patches/edufloodgate-paper-26.4.patch"
git -C "$F" apply "$ROOT/patches/edufloodgate-paper-26.4.patch"
version="$(sed -n 's/^version=//p' "$G/gradle.properties")"
test -n "$version"
python3 - "$F/build-logic/src/main/kotlin/Versions.kt" "$version" <<'PY'
import pathlib, re, sys
p=pathlib.Path(sys.argv[1])
s=p.read_text()
s,n=re.subn(r'const val geyserVersion = "[^"]+"',lambda _: 'const val geyserVersion = "'+sys.argv[2]+'"',s)
assert n==1
p.write_text(s)
PY
(
  cd "$G"
  ./gradlew :common:publishToMavenLocal :core:test :velocity:build :spigot:build -PstrictMultireleaseVersions=true -Porg.gradle.java.installations.fromEnv=JAVA_HOME_25_X64 --stacktrace
) 2>&1 | tee "$OUT/edugeyser-build.log"
(
  cd "$F"
  ./gradlew :velocity:build :spigot:build --stacktrace
) 2>&1 | tee "$OUT/edufloodgate-build.log"
mkdir -p "$OUT/jars"
cp "$G/bootstrap/velocity/build/libs/EduGeyser-Velocity.jar" "$G/bootstrap/spigot/build/libs/EduGeyser-Spigot.jar" "$F/velocity/build/libs/edufloodgate-velocity.jar" "$F/spigot/build/libs/edufloodgate-spigot.jar" "$OUT/jars/"
printf 'Mode: %s\nGeyser common: %s\nRuntime: not tested\n' "$MODE" "$version" > "$OUT/STATUS.txt"
