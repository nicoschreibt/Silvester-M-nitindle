#!/usr/bin/env bash
# Installiert Silvester-Mönitindle auf einem Ubuntu-Server und plant die
# automatische Löschung per Cronjob (Standard: 1. Januar 2027, 00:01 Uhr Schweizer Zeit).
#
# Aufruf aus dem geklonten Repo:
#   sudo ./deploy/install.sh
#
# Optionale Einstellungen per Umgebungsvariable:
#   sudo PORT=8080 LOESCH_ZEIT="2027-01-01 00:01" LOESCH_TZ="Europe/Zurich" ./deploy/install.sh
set -euo pipefail

APP_NAME="silvester-moenitindle"
APP_USER="moenitindle"
INSTALL_DIR="/opt/${APP_NAME}"
DATA_DIR="/var/lib/${APP_NAME}"
SERVICE_FILE="/etc/systemd/system/${APP_NAME}.service"
CONF_FILE="/etc/${APP_NAME}-entfernen.conf"
ENTFERNER="/usr/local/sbin/${APP_NAME}-entfernen"
CRON_FILE="/etc/cron.d/${APP_NAME}-loeschen"
LOG_FILE="/var/log/${APP_NAME}-loeschen.log"

PORT="${PORT:-8080}"
LOESCH_ZEIT="${LOESCH_ZEIT:-2027-01-01 00:01}"
LOESCH_TZ="${LOESCH_TZ:-Europe/Zurich}"

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

info()  { printf '\033[1;33m==>\033[0m %s\n' "$*"; }
fehler() { printf '\033[1;31mFehler:\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || fehler "Bitte mit sudo ausführen: sudo $0"
[ -f "${SOURCE_DIR}/app/server.py" ] && [ -f "${SOURCE_DIR}/rezepte.csv" ] && [ -f "${SOURCE_DIR}/rezepte.md" ] \
  || fehler "app/server.py, rezepte.csv oder rezepte.md fehlt in ${SOURCE_DIR}"
[[ "$PORT" =~ ^[0-9]+$ ]] && [ "$PORT" -ge 1 ] && [ "$PORT" -le 65535 ] || fehler "Ungültiger PORT: $PORT"

# --- Pakete
fehlend=()
command -v python3 >/dev/null 2>&1 || fehlend+=(python3)
dpkg -s cron >/dev/null 2>&1 || fehlend+=(cron)
dpkg -s tzdata >/dev/null 2>&1 || fehlend+=(tzdata)
if [ "${#fehlend[@]}" -gt 0 ]; then
  info "Installiere Pakete: ${fehlend[*]}"
  apt-get update -q
  DEBIAN_FRONTEND=noninteractive apt-get install -y -q "${fehlend[@]}"
fi
systemctl enable --now cron >/dev/null 2>&1 || true

# --- Löschzeitpunkt berechnen (vor dem Kopieren, damit ein Tippfehler nichts halb installiert)
[ -f "/usr/share/zoneinfo/${LOESCH_TZ}" ] || fehler "Unbekannte Zeitzone: ${LOESCH_TZ}"
LOESCH_EPOCH="$(TZ="$LOESCH_TZ" date -d "$LOESCH_ZEIT" +%s 2>/dev/null)" \
  || fehler "Löschzeit '${LOESCH_ZEIT}' (${LOESCH_TZ}) ist kein gültiges Datum"
[ "$LOESCH_EPOCH" -gt "$(date +%s)" ] || fehler "Der Löschzeitpunkt ${LOESCH_ZEIT} (${LOESCH_TZ}) liegt in der Vergangenheit"
# cron rechnet in der Zeitzone des Servers: Zeitpunkt dorthin umrechnen.
read -r C_MIN C_STD C_TAG C_MON < <(date -d "@${LOESCH_EPOCH}" '+%-M %-H %-d %-m')
SERVER_TZ="$(cat /etc/timezone 2>/dev/null || timedatectl show -p Timezone --value 2>/dev/null || echo unbekannt)"

# --- Systembenutzer
if ! id -u "$APP_USER" >/dev/null 2>&1; then
  info "Lege Systembenutzer ${APP_USER} an"
  useradd --system --no-create-home --home-dir "$DATA_DIR" --shell /usr/sbin/nologin "$APP_USER"
fi

# --- Dateien kopieren (Abstimmungsdaten in DATA_DIR bleiben bei einer Neuinstallation erhalten)
info "Kopiere App nach ${INSTALL_DIR}"
systemctl stop "$APP_NAME" >/dev/null 2>&1 || true
rm -rf "$INSTALL_DIR"
install -d -m 755 "$INSTALL_DIR" "$INSTALL_DIR/app" "$INSTALL_DIR/app/static"
install -m 644 "$SOURCE_DIR/app/server.py" "$INSTALL_DIR/app/server.py"
install -m 644 "$SOURCE_DIR/app/static/index.html" "$INSTALL_DIR/app/static/index.html"
install -m 644 "$SOURCE_DIR/rezepte.csv" "$SOURCE_DIR/rezepte.md" "$INSTALL_DIR/"
install -d -m 750 -o "$APP_USER" -g "$APP_USER" "$DATA_DIR"

# --- systemd-Dienst
info "Richte systemd-Dienst ${APP_NAME} ein (Port ${PORT})"
cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=Silvester-Mönitindle (Rezept-Duelle)
After=network.target

[Service]
User=${APP_USER}
Group=${APP_USER}
Environment=PORT=${PORT}
Environment=DATA_DIR=${DATA_DIR}
Environment=REZEPTE_DIR=${INSTALL_DIR}
Environment=PYTHONUNBUFFERED=1
ExecStart=/usr/bin/env python3 ${INSTALL_DIR}/app/server.py
Restart=on-failure
RestartSec=3
AmbientCapabilities=CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
PrivateTmp=true
ReadWritePaths=${DATA_DIR}

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now "$APP_NAME"

# --- Löschskript und Cronjob
info "Plane Löschung am ${LOESCH_ZEIT} (${LOESCH_TZ})"
install -m 755 "$SOURCE_DIR/deploy/uninstall.sh" "$ENTFERNER"
{
  printf '# Geschrieben von install.sh am %s\n' "$(date '+%F %T %Z')"
  printf 'LOESCH_EPOCH=%q\n' "$LOESCH_EPOCH"
  printf 'SOURCE_DIR=%q\n' "$SOURCE_DIR"
} > "$CONF_FILE"
chmod 644 "$CONF_FILE"

cat > "$CRON_FILE" <<EOF
# Silvester-Mönitindle: löscht die App am ${LOESCH_ZEIT} (${LOESCH_TZ}).
# Umgerechnet in die Server-Zeitzone (${SERVER_TZ}). Das Löschskript prüft zusätzlich
# das Jahr, damit der Job nicht in einem anderen Jahr am gleichen Tag losgeht.
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
${C_MIN} ${C_STD} ${C_TAG} ${C_MON} * root ${ENTFERNER} --cron >> ${LOG_FILE} 2>&1
EOF
chmod 644 "$CRON_FILE"

# --- Kontrolle
sleep 1
if systemctl is-active --quiet "$APP_NAME"; then
  info "Dienst läuft."
else
  systemctl status "$APP_NAME" --no-pager || true
  fehler "Dienst ist nicht gestartet (siehe oben, oder: journalctl -u ${APP_NAME})"
fi
if command -v curl >/dev/null 2>&1; then
  curl -fsS "http://127.0.0.1:${PORT}/api/gesund" >/dev/null && info "App antwortet auf Port ${PORT}."
fi
if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then
  echo "Hinweis: ufw ist aktiv. Falls nötig Port freigeben: sudo ufw allow ${PORT}/tcp"
fi

cat <<EOF

Fertig.
  App:        http://<server-ip>:${PORT}/
  Logs:       journalctl -u ${APP_NAME} -f
  Daten:      ${DATA_DIR}/stimmen.sqlite3
  Cronjob:    ${CRON_FILE}
              -> "${C_MIN} ${C_STD} ${C_TAG} ${C_MON} *" in Server-Zeit (${SERVER_TZ})
              = ${LOESCH_ZEIT} ${LOESCH_TZ}
  Sofort löschen:  sudo ${ENTFERNER}
EOF
