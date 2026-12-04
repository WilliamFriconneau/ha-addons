#!/bin/sh
# TydomBridge add-on entry point (PID 1).
#
# Reads the add-on options, exports them as the environment variables the
# bridge reads (same names as on OpenWrt), then runs the bridge in a loop:
# the bridge exits on purpose when it detects a stuck Tydom or MQTT link, and
# this loop brings it back after 5 s.
# SIGTERM from the Supervisor stops the bridge cleanly and ends the loop.

O=/data/options.json
opt() { jq -r "$1 // empty" "$O"; }

export TYDOM_MAC="$(opt .tydom_mac)"
export TYDOM_PASSWORD="$(opt .tydom_password)"
export TYDOM_LOCAL_IP="$(opt .tydom_hosts)"
export TYDOM_CONNECTION_MODE=local
export ALARM_NAME="$(opt .alarm_name)"
export ALARM_PIN="$(opt .alarm_pin)"
export ALARM_BRIDGE_MODE=Proxy
export ALARM_ZONES_HOME="$(opt .alarm_zones_home)"
export ALARM_ZONES_NIGHT="$(opt .alarm_zones_night)"
export ALARM_ZONES_AWAY="$(opt .alarm_zones_away)"
export ALARM_FORCE_ARM="$(opt .alarm_force_arm)"
export ALARM_FORCE_ARM_ALWAYS="$(opt .alarm_force_arm_always)"
export ALARM_MAINTENANCE_CODE="$(opt .alarm_maintenance_code)"
export COVER_SLOW="$(opt .cover_slow)"
export COVER_SLOW_ONLY="$(opt .cover_slow_only)"
export MQTT_ENABLED=1
export MQTT_BROKER="$(opt .mqtt_host)"
export MQTT_PORT="$(opt .mqtt_port)"
export MQTT_USERNAME="$(opt .mqtt_user)"
export MQTT_PASSWORD="$(opt .mqtt_password)"
export MQTT_TOPIC_PREFIX="$(opt .mqtt_topic_prefix)"
export FIRE_REFLEX="$(opt .fire_reflex)"
export FIRE_SMOKE_DETECTORS="$(opt .smoke_detectors)"
export FIRE_Z2M_BASE=zigbee2mqtt
export HTTP_BIND=0.0.0.0:8092
export TYDOMBRIDGE_DATA_DIR=/config
export RUST_LOG="tydombridge=$(opt .log_level),rumqttc=warn"

mkdir -p /config


# External sign of life (e.g. healthchecks.io). Every minute, ping the URL only
# when the bridge says it is connected to the Tydom AND to MQTT. Any failure —
# bridge, Tydom, MQTT, Home Assistant OS, the machine, the network, Internet —
# makes the pings stop, and the monitoring service alerts after its grace time. It runs
# beside the bridge, so a stuck bridge cannot keep pinging.
#
# Second check, same loop: HA Core itself. The add-on (host network) calls HA
# Core's web server on 127.0.0.1:8123: /manifest.json answers 200 without
# credentials (no "invalid authentication" warning in HA's log every minute,
# unlike /api/), and proves Core is up and serving. No token, no extra permission. This lives here, not in a HA automation, so that it needs no change
# to HA's YAML and keeps working the day HA Core does not.
HC_URL="$(opt .healthcheck_url)"
HC_HA_URL="$(opt .healthcheck_ha_url)"
if [ -n "$HC_URL" ] || [ -n "$HC_HA_URL" ]; then
  (
    while true; do
      sleep 60
      if [ -n "$HC_URL" ]; then
        h="$(curl -fsS -m 5 http://127.0.0.1:8092/api/health 2>/dev/null)"
        if [ "$(echo "$h" | jq -r '.tydom_connected and .mqtt_connected' 2>/dev/null)" = "true" ]; then
          curl -fsS -m 10 --retry 2 -o /dev/null "$HC_URL" || echo "[run] signe de vie du pont : envoi impossible"
        fi
      fi
      if [ -n "$HC_HA_URL" ]; then
        code="$(curl -s -o /dev/null -w '%{http_code}' -m 10 http://127.0.0.1:8123/manifest.json)"
        if [ "$code" = "200" ]; then
          curl -fsS -m 10 --retry 2 -o /dev/null "$HC_HA_URL" || echo "[run] signe de vie de HA : envoi impossible"
        elif [ "$code" != "$last_ha_code" ]; then
          echo "[run] HA Core ne répond pas (HTTP $code)"
        fi
        last_ha_code="$code"
      fi
    done
  ) &
fi

pid=""
stop() {
  echo "[run] arrêt demandé"
  [ -n "$pid" ] && kill -TERM "$pid" 2>/dev/null && wait "$pid"
  exit 0
}
trap stop TERM INT

while true; do
  /usr/bin/tydombridge &
  pid=$!
  wait "$pid"
  rc=$?
  echo "[run] tydombridge s'est arrêté (code $rc) — redémarrage dans 5 s"
  sleep 5
done
