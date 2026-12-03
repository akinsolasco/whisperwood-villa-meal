# ESP32 fw29 Cloudflare demo transport

This firmware supports both demo and facility deployments:

- **Facility LAN:** keep the Raspberry Pi host on the local network and use gateway port `5000`. The existing raw TCP protocol is unchanged.
- **Online demo:** use the Cloudflare HTTPS hostname as the Raspberry Pi host, gateway port `443`, and the demo control key. The firmware connects with secure WebSockets (`wss://`) to `/operation/device-tunnel` and the Pi relays the traffic to the local Operation Manager on TCP `5000`.

## Provisioning

Use the desktop app's **IT Admin > Devices > ESP32 Wi-Fi Provisioning** screen. The online-demo profile supplies the Cloudflare host, port, and key automatically. Select the ESP32 USB/COM port, choose the Wi-Fi network, enter its password, and save the configuration.

The device should appear online after the WebSocket heartbeat is established. The current demo uses a Cloudflare Quick Tunnel, so its hostname changes if the tunnel is recreated. A named Cloudflare Tunnel is required for a permanent hostname.

The compiled binary is `ESP32S3overall-fw29.ino.bin` in this folder.
