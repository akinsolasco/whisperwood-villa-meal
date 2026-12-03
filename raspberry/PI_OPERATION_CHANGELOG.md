# Raspberry Pi Operation Changes

## Cloudflare online ESP32 transport

- Online demo firmware `fw29` can use port `443` for a protected WebSocket tunnel while keeping the normal facility TCP connection on port `5000` unchanged.
- The Control Service exposes `/operation/device-tunnel` for the demo tunnel only and bridges the WebSocket to the local Operation Manager TCP session.
- IT Admin USB provisioning supplies the selected Control Service API key automatically when port `443` is chosen; the key is stored on the ESP32 and is never printed in `WWCFG?` output.
- The online demo Control Service is version `0.7.1`; Operation Manager and resident data are unchanged.

## Battery telemetry and alert policy

- ESP32 firmware now reports MAX17048 battery data in the normal `STATUS` heartbeat:
  - `battery`
  - `battery_ok`
  - `battery_mv`
  - `battery_raw_x10`
  - `battery_low`
  - `battery_alert`
  - `battery_plugged`
  - `battery_charging`
  - `battery_full`
- Operation Manager stores that telemetry per live connection and exposes it through `/devices`.
- Control Service syncs and persists the latest battery state on the `devices` table with additive columns only.
- Control Service adds `/battery-alert-settings` so IT Admin can control popup threshold, critical threshold, cooldown, and recipient roles.
- Desktop IT Admin > Devices now shows battery/power state and can save the shared alert policy.

## Verified smart-label pin map

- Shared SPI bus:
  - SCLK: IO12
  - MOSI: IO11
- E-paper:
  - CS: IO15
  - DC: IO14
  - RST: IO16
  - BUSY: IO17
  - PWR: IO18
- LCD:
  - CS: IO10
  - DC: IO9
  - RST: IO8
  - BL: IO13
- Battery/charger:
  - MAX17048 SDA: IO2
  - MAX17048 SCL: IO3
  - LOW_ALERT: IO4
  - PLUG_IND: IO6
  - CHG_IND: IO7
  - Full LED: IO47
  - Low LED: IO48

## LCD photo persistence and resync

- Operation Manager now caches the last successfully ACKed LCD RGB565 image per ESP32 device in:
  `/opt/whisperwood/data/lcd_images/<device_id>.rgb565`
- If an ESP32 reports `lcd_image=0` in its `STATUS` line and the Pi has a cached image, the Pi queues a background resend.
- Resident Save and Pairing now send e-paper text only.
- LCD resident photos are sent manually from the desktop "Send Photo Only" action.
- Operation Manager rejects LCD photo uploads while e-paper text is still pending/busy, and rejects text while a photo upload is pending.
- ESP32 firmware reports `epaper_busy` in `STATUS` so the Pi and desktop can avoid overlapping screen jobs.
- Operation Manager `0.3.10` queues a safe LCD `on` refresh after a successful user photo upload so the saved image is restored if the LCD controller wakes to white.
- ESP32 firmware `fw=23` restores the full LCD SPI reclaim path: release LCD bus, idle shared SCLK/MOSI/DC pins, reinitialize the LCD bus/controller, then perform a settled second repaint after image upload.

## Multiple global LCD schedules

- Operation Manager `0.3.11` supports multiple global LCD ON/OFF schedule entries in `/opt/whisperwood/data/lcd_schedule.json`.
- Existing single-schedule JSON is migrated in memory and preserved as the first schedule entry when the desktop app saves again.
- Control Service `0.6.4` mirrors each global schedule entry as its own row in the `schedules` table.
- Desktop app `2.1.7` shows schedule rows as time entries instead of device rows.

## Online/offline detection

- Operation Manager keeps last-known devices after disconnect instead of removing them from `/devices`.
- Devices are reported with:
  - `is_online`
  - `status`
  - `connection_state`
  - `last_seen_s`
  - `last_seen_at`
  - `offline_reason`
  - `rssi`
  - `heap`
  - `uptime_ms`
  - `lcd_image_cached`
- Default heartbeat interval is 5 seconds.
- Default online timeout is 30 seconds.

## Files changed for the Pi

- `raspberry/operation/app.py`
- `raspberry/control/app.py`

## Apply to another Pi

Copy the updated files into the Pi install location, then restart:

```bash
sudo install -m 644 raspberry/operation/app.py /opt/whisperwood/operation/app.py
sudo install -m 644 raspberry/control/app.py /opt/whisperwood/control/app.py
sudo systemctl restart whisperwood-operation
sudo systemctl restart whisperwood-control
```

Verify:

```bash
systemctl is-active whisperwood-operation whisperwood-control
curl -s http://127.0.0.1:8000/health
curl -s http://127.0.0.1:8000/devices
```
## 0.3.13 / ESP32 fw28 LCD monitoring

- Exposes the ESP32 LCD render state, displayed flag, frame checksum, and last render uptime through `GET /operation/devices`.
- Keeps the previous LCD image while a replacement is being transferred and restores it if the flash commit fails.
- Reads a complete LCD frame before drawing, so a partial LittleFS read cannot blank the panel.
- The online IT Admin device table now reports `Displayed`, `Stored`, `Uploading`, or the specific render failure state.
