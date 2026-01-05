#!/usr/bin/env bash
set -eu

# Choose the Maven version you want (defaults to latest 3.9.12)
MAVEN_VERSION="${1:-3.9.12}"
MAVEN_BASE_URL="https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries"
ARCHIVE="apache-maven-${MAVEN_VERSION}-bin.tar.gz"

echo "[INFO] Installing Apache Maven ${MAVEN_VERSION}"

# Optional: remove distro Maven to avoid path conflicts
if dpkg -l | grep -q '^ii\s\+maven\s'; then
  echo "[INFO] Removing APT-installed Maven to prevent conflicts..."
  sudo apt-get purge -y maven || true
fi

# Download from Apache Archive
cd /tmp
echo "[INFO] Downloading ${ARCHIVE} from ${MAVEN_BASE_URL}"
wget -q "${MAVEN_BASE_URL}/${ARCHIVE}"

# (Optional) verify checksum (recommended in secure environments)
# wget -q "${MAVEN_BASE_URL}/${ARCHIVE}.sha512"
# sha512sum -c "${ARCHIVE}.sha512"

# Extract to /opt and maintain a stable symlink /opt/maven
echo "[INFO] Extracting to /opt"
sudo tar -xzf "${ARCHIVE}" -C /opt

echo "[INFO] Updating /opt/maven symlink"
sudo ln -sfn "/opt/apache-maven-${MAVEN_VERSION}" /opt/maven

# Put Maven on PATH for all users
PROFILE="/etc/profile.d/maven.sh"
echo "[INFO] Writing ${PROFILE}"
sudo tee "${PROFILE}" >/dev/null <<'EOF'
export MAVEN_HOME=/opt/maven
export M2_HOME=/opt/maven
export PATH=$MAVEN_HOME/bin:$PATH
EOF
sudo chmod 0644 "${PROFILE}"

# ---- NEW: Load env in current shell and clear command cache ----
# This ensures mvn is available immediately without relogin.
# shellcheck disable=SC1090
source "${PROFILE}"
hash -r

# Verify
echo "[INFO] Installed Maven version:"
if command -v mvn >/dev/null 2>&1; then
  mvn -version
else
  echo ">> mvn not found; try 'exec bash -l' or 'source ${PROFILE}'"
fi

echo "[SUCCESS] Apache Maven ${MAVEN_VERSION} is now active from /opt/maven."
