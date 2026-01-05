#!/usr/bin/env bash
set -eu

# Make apt non-interactive (good for automation/containers)
export DEBIAN_FRONTEND=noninteractive

echo "[INFO] Updating apt cache..."
apt-get update -y

echo "[INFO] Searching for JDK packages (optional):"
apt-cache search openjdk-17-jdk || true

echo "[INFO] Installing OpenJDK 17 JDK..."
apt-get install -y openjdk-17-jdk ca-certificates

# Detect JDK 17 directory
echo "[INFO] Detecting JDK 17 installation directory..."
JDK_DIR=""
for d in \
  /usr/lib/jvm/java-17-openjdk-amd64 \
  /usr/lib/jvm/java-17-openjdk-arm64 \
  /usr/lib/jvm/java-1.17.0-openjdk-amd64 \
  /usr/lib/jvm/java-1.17.0-openjdk-arm64
do
  if [ -d "$d" ]; then
    JDK_DIR="$d"
    break
  fi
done
# Fallback: pick the first java-17-openjdk dir
if [ -z "${JDK_DIR}" ]; then
  JDK_DIR="$(ls -d /usr/lib/jvm/java-17-openjdk* 2>/dev/null | head -n1 || true)"
fi

if [ -z "${JDK_DIR}" ] || [ ! -x "${JDK_DIR}/bin/java" ] || [ ! -x "${JDK_DIR}/bin/javac" ]; then
  echo "[ERROR] Could not locate OpenJDK 17 in /usr/lib/jvm. Aborting."
  exit 1
fi

echo "[INFO] Found JDK 17 at: ${JDK_DIR}"

JAVA_BIN="${JDK_DIR}/bin/java"
JAVAC_BIN="${JDK_DIR}/bin/javac"

# Helper: register or set alternative non-interactively
register_or_set() {
  local name="$1"    # java or javac
  local target="$2"  # full path to binary
  local priority="$3"

  if update-alternatives --list "${name}" >/dev/null 2>&1; then
    echo "[INFO] Setting ${name} -> ${target}"
    update-alternatives --set "${name}" "${target}"
  else
    echo "[INFO] Installing ${name} alternative -> ${target}"
    update-alternatives --install "/usr/bin/${name}" "${name}" "${target}" "${priority}"
    update-alternatives --set "${name}" "${target}"
  fi
}

# Use a priority higher than old versions
PRIORITY=1710
register_or_set "java"  "${JAVA_BIN}"  "${PRIORITY}"
register_or_set "javac" "${JAVAC_BIN}" "${PRIORITY}"

# Verify
echo "[INFO] Verifying Java selections..."
java -version
javac -version

# Optional: set JAVA_HOME for all shells
JAVA_PROFILE="/etc/profile.d/java-home.sh"
echo "[INFO] Writing JAVA_HOME to ${JAVA_PROFILE}"
cat > "${JAVA_PROFILE}" <<EOF
# Set by automation: OpenJDK 17
export JAVA_HOME="${JDK_DIR}"
export PATH="\$JAVA_HOME/bin:\$PATH"
EOF
chmod 0644 "${JAVA_PROFILE}"

echo "[SUCCESS] OpenJDK 17 is installed and set as default."
