#!/usr/bin/env bash
# Fast, non-destructive tests for image credential handling. No Docker daemon or root access is needed.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

# Check syntax before exercising the guards.
bash -n "$ROOT/build.sh" "$ROOT/rootfs/build-rootfs.sh"

# Missing credentials must stop both orchestrator and rootfs before any build work.
if env -u ROOTPW -u SMBPW bash "$ROOT/build.sh" all >"$TMP/build-missing.log" 2>&1; then
  fail "build.sh accepted missing credentials"
fi
grep -q "Set ROOTPW before building the root filesystem" "$TMP/build-missing.log" ||
  fail "build.sh did not report the missing ROOTPW"
if env -u ROOTPW -u SMBPW bash "$ROOT/rootfs/build-rootfs.sh" >"$TMP/rootfs-missing.log" 2>&1; then
  fail "rootfs build accepted missing credentials"
fi
grep -q "Set ROOTPW in the build environment" "$TMP/rootfs-missing.log" ||
  fail "rootfs build did not report the missing ROOTPW"

# ROOTPW alone is insufficient; the Samba credential is mandatory too.
if ROOTPW='test-root-password' env -u SMBPW bash "$ROOT/rootfs/build-rootfs.sh" >"$TMP/rootfs-missing-smb.log" 2>&1; then
  fail "rootfs build accepted a missing SMBPW"
fi
grep -q "Set SMBPW in the build environment" "$TMP/rootfs-missing-smb.log" ||
  fail "rootfs build did not report the missing SMBPW"

# Newlines must be rejected before the rootfs script touches its work paths.
if ROOTPW=$'bad\nvalue' SMBPW='test-samba-password' bash "$ROOT/rootfs/build-rootfs.sh" >"$TMP/rootfs-newline.log" 2>&1; then
  fail "rootfs build accepted a newline in a credential"
fi
grep -q "must not contain newline characters" "$TMP/rootfs-newline.log" ||
  fail "rootfs build did not reject newline characters"

# Carriage returns must be rejected as well.
if ROOTPW='test-root-password' SMBPW=
# Use a fake Docker executable to inspect environment forwarding without building an image.
mkdir -p "$TMP/bin"
cat >"$TMP/bin/docker" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
if [ "$1" = image ] && [ "$2" = inspect ]; then
  exit 0
fi
printf '%s ' "$@" >>"$DOCKER_CALL_LOG"
printf '\n' >>"$DOCKER_CALL_LOG"
MOCK
chmod +x "$TMP/bin/docker"
export PATH="$TMP/bin:$PATH"
export DOCKER_CALL_LOG="$TMP/docker-calls.log"

# Non-rootfs stages must not receive credential environment variables.
: >"$DOCKER_CALL_LOG"
ROOTPW='test-root-password' SMBPW='test-samba-password' bash "$ROOT/build.sh" kernel
if grep -q -- '-e ROOTPW\|-e SMBPW' "$DOCKER_CALL_LOG"; then
  fail "credentials were forwarded to a non-rootfs container"
fi

# The rootfs stage must receive only the variable names, never secret values in argv.
: >"$DOCKER_CALL_LOG"
ROOTPW='test-root-password' SMBPW='test-samba-password' bash "$ROOT/build.sh" rootfs
grep -q -- '-e ROOTPW -e SMBPW' "$DOCKER_CALL_LOG" ||
  fail "rootfs container did not receive both credential environment variables"
if grep -q 'test-root-password\|test-samba-password' "$DOCKER_CALL_LOG"; then
  fail "credential values appeared in Docker command arguments"
fi

echo "PASS: credential guards, newline rejection and rootfs-only environment forwarding"
bad\rvalue' bash "$ROOT/rootfs/build-rootfs.sh" >"$TMP/rootfs-carriage-return.log" 2>&1; then
  fail "rootfs build accepted a carriage return in a credential"
fi
grep -q "must not contain newline characters" "$TMP/rootfs-carriage-return.log" ||
  fail "rootfs build did not reject carriage returns"

# Use a fake Docker executable to inspect environment forwarding without building an image.
mkdir -p "$TMP/bin"
cat >"$TMP/bin/docker" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
if [ "$1" = image ] && [ "$2" = inspect ]; then
  exit 0
fi
printf '%s ' "$@" >>"$DOCKER_CALL_LOG"
printf '\n' >>"$DOCKER_CALL_LOG"
MOCK
chmod +x "$TMP/bin/docker"
export PATH="$TMP/bin:$PATH"
export DOCKER_CALL_LOG="$TMP/docker-calls.log"

# Non-rootfs stages must not receive credential environment variables.
: >"$DOCKER_CALL_LOG"
ROOTPW='test-root-password' SMBPW='test-samba-password' bash "$ROOT/build.sh" kernel
if grep -q -- '-e ROOTPW\|-e SMBPW' "$DOCKER_CALL_LOG"; then
  fail "credentials were forwarded to a non-rootfs container"
fi

# The rootfs stage must receive only the variable names, never secret values in argv.
: >"$DOCKER_CALL_LOG"
ROOTPW='test-root-password' SMBPW='test-samba-password' bash "$ROOT/build.sh" rootfs
grep -q -- '-e ROOTPW -e SMBPW' "$DOCKER_CALL_LOG" ||
  fail "rootfs container did not receive both credential environment variables"
if grep -q 'test-root-password\|test-samba-password' "$DOCKER_CALL_LOG"; then
  fail "credential values appeared in Docker command arguments"
fi

echo "PASS: credential guards, newline rejection and rootfs-only environment forwarding"
