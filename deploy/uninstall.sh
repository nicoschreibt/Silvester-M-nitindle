#!/usr/bin/env bash
# Entfernt Silvester-Mönitindle vollständig vom Server: Dienst, App, Abstimmungsdaten,
# Systembenutzer, das geklonte Repo, den Cronjob und dieses Skript selbst.
#
# Wird von install.sh nach /usr/local/sbin/silvester-moenitindle-entfernen kopiert.
#   sudo silvester-moenitindle-entfernen          sofort löschen
#   silvester-moenitindle-entfernen --cron        vom Cronjob: löscht nur, wenn der Zeitpunkt erreicht ist
set -uo pipefail

APP_NAME="silvester-moenitindle"
APP_USER="moenitindle"
INSTALL_DIR="/opt/${APP_NAME}"
DATA_DIR="/var/lib/${APP_NAME}"
SERVICE_FILE="/etc/systemd/system/${APP_NAME}.service"
CONF_FILE="/etc/${APP_NAME}-entfernen.conf"
CRON_FILE="/etc/cron.d/${APP_NAME}-loeschen"
SELBST="/usr/local/sbin/${APP_NAME}-entfernen"

log() { printf '%s %s\n' "$(date '+%F %T %Z')" "$*"; }

[ "$(id -u)" -eq 0 ] || { echo "Bitte mit sudo ausführen." >&2; exit 1; }

LOESCH_EPOCH=""
SOURCE_DIR=""
# shellcheck disable=SC1090
[ -f "$CONF_FILE" ] && . "$CONF_FILE"

if [ "${1:-}" = "--cron" ]; then
  # cron kennt kein Jahr: nur löschen, wenn der geplante Zeitpunkt wirklich erreicht ist.
  if [ -z "$LOESCH_EPOCH" ]; then
    log "Keine Löschzeit in ${CONF_FILE}, breche ab."
    exit 1
  fi
  if [ $(( $(date +%s) + 60 )) -lt "$LOESCH_EPOCH" ]; then
    log "Löschzeitpunkt $(date -d "@${LOESCH_EPOCH}" '+%F %T %Z') noch nicht erreicht, nichts getan."
    exit 0
  fi
fi

log "Entferne ${APP_NAME} ..."

systemctl disable --now "$APP_NAME" >/dev/null 2>&1 && log "Dienst gestoppt."
rm -f "$SERVICE_FILE"
systemctl daemon-reload
systemctl reset-failed "$APP_NAME" >/dev/null 2>&1

rm -rf "$INSTALL_DIR" && log "${INSTALL_DIR} gelöscht."
rm -rf "$DATA_DIR" && log "${DATA_DIR} (Abstimmungsdaten) gelöscht."

if id -u "$APP_USER" >/dev/null 2>&1; then
  userdel "$APP_USER" && log "Benutzer ${APP_USER} gelöscht."
fi

# Das geklonte Repo nur löschen, wenn es eindeutig dieses Projekt ist.
if [ -n "$SOURCE_DIR" ] && [ -d "$SOURCE_DIR" ]; then
  echte="$(cd "$SOURCE_DIR" && pwd -P)"
  # Nie einen Ordner direkt unter / oder ein ganzes Home-Verzeichnis löschen.
  if [[ "$echte" =~ ^/[^/]*$ || "$echte" =~ ^/home/[^/]+$ || "$echte" =~ ^/(usr|etc|boot|proc|sys|dev)(/|$) ]]; then
    log "Repo-Pfad ${echte} sieht falsch aus, wird nicht gelöscht."
  elif [ -f "$echte/deploy/install.sh" ] && [ -f "$echte/app/server.py" ] && [ -f "$echte/rezepte.csv" ]; then
    rm -rf "$echte" && log "Repo ${echte} gelöscht."
  else
    log "${echte} sieht nicht nach dem Mönitindle-Repo aus, wird nicht gelöscht."
  fi
fi

rm -f "$CONF_FILE" "$CRON_FILE"
log "Cronjob entfernt. Fertig."
rm -f "$SELBST"
exit 0
