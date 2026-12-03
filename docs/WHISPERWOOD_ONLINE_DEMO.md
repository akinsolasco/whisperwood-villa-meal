# Whisperwood Online Demo

This branch is a separately branded Windows build of the Whisperwood desktop application. It uses the same resident, approval, device, schedule, audit, firmware, backup, and IT-admin workflows, but its default Control Service profile points to the demo Raspberry Pi through a Cloudflare HTTPS tunnel.

## Separate services

- Control Service tunnel: the `whisperwood-online-demo-tunnel.service` service forwards HTTPS traffic to demo Control Service port `7000`.
- Care Notebook API tunnel: the existing `whisperwood-notebook-quick-tunnel.service` remains on port `8095` and is not used by this desktop build.
- Operation Manager and PostgreSQL remain private on the Raspberry Pi.
- The online demo has its own Windows mutex and `%LOCALAPPDATA%\WhisperwoodVillaOnlineDemo` settings folder, so it does not collide with the LAN demo or live application.

## Current test URL

The current temporary test URL is:

`https://money-confidence-export-famous.trycloudflare.com`

Quick Tunnel URLs can change when the tunnel is recreated. If that happens, open IT Control Center in this build, edit the active Control Service profile, enter the new HTTPS URL, and keep port `443`.

## Build

From the repository root on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build_online_demo.ps1
```

The preferred output is `dist_installer\WhisperwoodOnlineDemoSetup.exe`. If Inno Setup is not installed, the script creates a portable ZIP instead.

## First test

1. Install **Whisperwood Online Demo**. It is intentionally named differently from the existing builds.
2. Confirm the Control Service profile shows the Cloudflare HTTPS URL and port `443`.
3. Log in using an existing demo Control Service account.
4. Read and edit only demo residents. Do not use this build with the live API key or live Pi.

The desktop client sends all changes through the authenticated Control Service API. It does not connect directly to PostgreSQL and it does not use the Care Notebook API.
