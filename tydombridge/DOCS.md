# TydomBridge

Connects a Delta Dore Tydom gateway (Tyxal+ alarm, covers, lights) to Home Assistant through MQTT discovery. It runs
beside Home Assistant Core, so the alarm, the covers and the fire reflex keep working while Core restarts or updates.

## Before you start

- An MQTT broker: the **Mosquitto broker** add-on, with the MQTT integration set up in Home Assistant.
- The gateway's MAC address (12 characters, on its label) and its password.

## Options

| Option | Meaning |
|---|---|
| `tydom_mac` | Gateway MAC address, 12 hex characters without separator. |
| `tydom_password` | Gateway password. |
| `tydom_hosts` | Gateway address on the local network; several addresses separated by commas are tried in order. |
| `alarm_name` | Name of the alarm entity. |
| `alarm_pin` | User code of the alarm panel. |
| `alarm_zones_home`, `alarm_zones_night`, `alarm_zones_away` | Zones armed by each mode (comma-separated; empty = every zone). |
| `alarm_force_arm` | Arm with FORCED_ON when a plain arm is refused (open door, defect). |
| `alarm_force_arm_always` | Always arm with FORCED_ON; problems are shown by the "degraded mode" sensor. |
| `alarm_maintenance_code` | Installer or advanced code for the maintenance button (empty = `alarm_pin`). |
| `cover_slow`, `cover_slow_only` | Quieter full moves (`off`, `down`, `all`), for every cover or only the listed ones. |
| `mqtt_host`, `mqtt_port`, `mqtt_user`, `mqtt_password`, `mqtt_topic_prefix` | MQTT broker. |
| `fire_reflex`, `smoke_detectors` | Open every cover when one of the listed zigbee2mqtt smoke detectors confirms a fire. |
| `healthcheck_url`, `healthcheck_ha_url` | Optional URLs pinged every minute while the bridge (or HA Core) is healthy. |
| `log_level` | `error`, `warn`, `info`, `debug` or `trace`. |

## Data

The alarm state, the audit log and the activity log are kept in `/addon_configs/<slug>` and included in Home Assistant
backups.

Source and documentation: https://github.com/WilliamFriconneau/tydom-mqtt-bridge
