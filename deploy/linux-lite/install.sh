#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE_DIR="${SCRIPT_DIR}"
SERVER_SRC_DIR="${BUNDLE_DIR}/proxy-server-0.1"

INSTALL_DIR="${LANPROXY_INSTALL_DIR:-/opt/lanproxy-server}"
APP_USER="${LANPROXY_APP_USER:-lanproxy}"
APP_GROUP="${LANPROXY_APP_GROUP:-lanproxy}"
SERVER_PORT="${LANPROXY_SERVER_PORT:-4900}"
SSL_ENABLE="${LANPROXY_SSL_ENABLE:-true}"
SSL_PORT="${LANPROXY_SSL_PORT:-4993}"
CONFIG_PORT="${LANPROXY_CONFIG_PORT:-8090}"
ADMIN_USER="${LANPROXY_ADMIN_USER:-admin}"
ADMIN_PASSWORD="${LANPROXY_ADMIN_PASSWORD:-}"
JAVA_XMS="${LANPROXY_JAVA_XMS:-64m}"
JAVA_XMX="${LANPROXY_JAVA_XMX:-192m}"

if [[ ! -d "${SERVER_SRC_DIR}" ]]; then
  echo "Missing bundle directory: ${SERVER_SRC_DIR}"
  echo "Run the local packaging script first and upload the generated bundle."
  exit 1
fi

if [[ "${EUID}" -ne 0 ]]; then
  echo "Please run as root or with sudo."
  exit 1
fi

random_password() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -base64 18 | tr -d '\n' | tr '/+' 'ab'
  else
    date +%s | sha256sum | head -c 24
  fi
}

install_java() {
  if command -v java >/dev/null 2>&1; then
    return
  fi

  if command -v apt-get >/dev/null 2>&1; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y openjdk-17-jre-headless ca-certificates
    return
  fi

  if command -v dnf >/dev/null 2>&1; then
    dnf install -y java-17-openjdk-headless ca-certificates
    return
  fi

  if command -v yum >/dev/null 2>&1; then
    yum install -y java-17-openjdk-headless ca-certificates
    return
  fi

  echo "Unsupported package manager. Install Java manually first."
  exit 1
}

ensure_user() {
  if ! getent group "${APP_GROUP}" >/dev/null 2>&1; then
    groupadd --system "${APP_GROUP}"
  fi

  if ! id -u "${APP_USER}" >/dev/null 2>&1; then
    useradd --system --gid "${APP_GROUP}" --home-dir "${INSTALL_DIR}" --shell /usr/sbin/nologin "${APP_USER}"
  fi
}

write_config() {
  if [[ -z "${ADMIN_PASSWORD}" ]]; then
    ADMIN_PASSWORD="$(random_password)"
  fi

  cat > "${INSTALL_DIR}/conf/config.properties" <<EOF
server.bind=0.0.0.0
server.port=${SERVER_PORT}

server.ssl.enable=${SSL_ENABLE}
server.ssl.bind=0.0.0.0
server.ssl.port=${SSL_PORT}
server.ssl.jksPath=test.jks
server.ssl.keyStorePassword=123456
server.ssl.keyManagerPassword=123456
server.ssl.needsClientAuth=false

config.server.bind=0.0.0.0
config.server.port=${CONFIG_PORT}
config.admin.username=${ADMIN_USER}
config.admin.password=${ADMIN_PASSWORD}
EOF
}

write_service() {
  cat > /etc/systemd/system/lanproxy-server.service <<EOF
[Unit]
Description=Lanproxy Server
After=network.target
Wants=network-online.target

[Service]
Type=simple
User=${APP_USER}
Group=${APP_GROUP}
WorkingDirectory=${INSTALL_DIR}
ExecStart=/usr/bin/java -Dapp.home=${INSTALL_DIR} -Djava.awt.headless=true -Djava.net.preferIPv4Stack=true -Djdk.tls.rejectClientInitiatedRenegotiation=true -Xms${JAVA_XMS} -Xmx${JAVA_XMX} -classpath ${INSTALL_DIR}/conf:${INSTALL_DIR}/lib/* org.fengfei.lanproxy.server.ProxyServerContainer
Restart=always
RestartSec=5
SuccessExitStatus=143
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
EOF
}

install_java
ensure_user

mkdir -p "${INSTALL_DIR}"
rm -rf "${INSTALL_DIR}/bin" "${INSTALL_DIR}/conf" "${INSTALL_DIR}/lib" "${INSTALL_DIR}/webpages"
cp -a "${SERVER_SRC_DIR}/." "${INSTALL_DIR}/"
mkdir -p "${INSTALL_DIR}/logs"

write_config
chown -R "${APP_USER}:${APP_GROUP}" "${INSTALL_DIR}"

write_service
systemctl daemon-reload
systemctl enable --now lanproxy-server

echo
echo "lanproxy server installed successfully."
echo "Install dir: ${INSTALL_DIR}"
echo "Admin URL: http://$(hostname -I | awk '{print $1}'):${CONFIG_PORT}"
echo "Admin user: ${ADMIN_USER}"
echo "Admin password: ${ADMIN_PASSWORD}"
echo "Ports to open: ${SERVER_PORT}, ${SSL_PORT}, ${CONFIG_PORT}, plus your proxy mapping ports"
echo
systemctl --no-pager --full status lanproxy-server || true
