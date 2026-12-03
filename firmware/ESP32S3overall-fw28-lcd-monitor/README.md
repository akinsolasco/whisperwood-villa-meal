# ESP32 Smart Label Firmware fw28

This folder is the verified online-demo firmware package for the ESP32-S3 smart label.

## What changed

- LCD image writes are committed through a temporary file while the previous image is protected as a backup.
- The complete RGB565 frame is read into memory before the LCD controller is touched, so a partial flash read does not clear a working image.
- The shared SPI bus is reclaimed before every LCD render, including LCD restore after e-paper activity.
- The device reports `lcd_image`, `lcd_displayed`, `lcd_checksum`, `lcd_state`, and `lcd_render_ms` in its `STATUS` heartbeat.
- The existing OTA, Wi-Fi reconnect, and USB provisioning paths remain enabled.

## First installation

OTA requires an already-running OTA-capable firmware. Flash this `.ino` once by USB from Arduino IDE using an ESP32S3 Dev Module with:

- USB Mode: Hardware CDC and JTAG
- USB CDC On Boot: Enabled
- Flash Size: 4MB
- Partition Scheme: Default 4MB with SPIFFS
- PSRAM: Disabled

Keep the sketch folder name `ESP32S3overall` so Arduino IDE recognizes the `.ino` file. After the first USB flash, configure Wi-Fi and the Raspberry Pi from IT Admin > Devices > ESP32 Wi-Fi Provisioning. Later releases can be selected in IT Admin > Devices > Firmware OTA.

## Online OTA flow

1. In IT Admin, choose `ESP32S3overall-fw28.ino.bin`.
2. Enter version `fw28` and upload it.
3. Refresh the firmware list, select the `fw28` row, choose the online ESP32 target, and release it while the device is idle.
4. The device must be online through the Raspberry Pi Operation Manager. A COM/USB connection alone is not an online OTA target.

The compiled binary in this folder is the exact fw28 build used for the online-demo release.
