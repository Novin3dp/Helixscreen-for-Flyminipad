# Mellow FLY Mini Pad (FlyOS-Fast)

## Hardware and build identity

The Mellow FLY Mini Pad runs FlyOS-Fast v1.3.8 on ARMv7 (`uname -m` = `armv7l`). The panel is 480x320 ST7796 on `/dev/fb0`; the capacitive touch controller is Goodix. Runtime identity is the exact `ID=flyos-fast` entry in `/etc/os-release`.

FLY is a runtime board identity inside the existing unified `armv7` build. It does not add a new cross-compile target. Release installation reuses the existing `helixscreen-cc1.zip` ARM32 artifact; the app detects FlyOS-Fast before the shared package alias so CC1 hardware behaviour is not applied to the FLY.

The CC1 package manifest is extended with the `tiny` 3D splash class and 150px printer image tier needed by the 480x320 FLY display.

## Writable layout

- Program payload: `/data/helixscreen`
- Persistent state, cache and logs: `/data/helixscreen-state`
- Persistent user configuration: `/data/helixscreen-state/config/helixscreen`
- systemd unit: `helixscreen-flyminipad.service`

The installer keeps app-owned user configuration outside the replaceable payload. It includes `settings.json`, `helixscreen.env` and `event_journal.json`; runtime lock files are not migrated. The state root is deliberately separate from `/data/helixscreen-flyminipad-state`, which belongs to the device-specific installer and stores KlipperScreen restoration state.

## Display and service behaviour

The platform hook supplies fbdev, `/dev/fb0`, `tiny` and the persistent cache path as defaults; existing environment overrides win. Touch configuration, KlipperScreen handoff and device-tree/SPI changes remain owned by the device-specific installer in `Novin3dp/Helixscreen-On-Flyminipad`.

The FLY Mini Pad uses the in-app updater, not the generic Moonraker systemd path watcher. Its custom service is preserved on self-update. The installer changes its `Restart=` policy to `always`, because the watchdog intentionally exits with code 0 after a successful update when `HELIX_SERVICE_RESTARTS=1`; systemd must launch the new application version.

## Fork releases and update signing

The update checker and installer point to `Novin3dp/Helixscreen-for-Flyminipad`. When no fork-owned R2 CDN URL is configured, the application falls back directly to GitHub Releases. The shared `helixscreen-cc1.zip` name is an ARM32 package alias, not a claim that the FLY is a Centauri Carbon.

Release-manifest signature verification remains mandatory. Do not disable it. For stable releases, create a fork-owned minisign release key, store its private key in the GitHub Actions secret `HELIX_RELEASE_MINISIGN_KEY`, and configure the matching public key in the device's root-owned `update_urls.json` as `release_pubkey`. That key must sign the `release-manifest.json` attached to each stable GitHub Release. The current root-owned update URL schema exposes a release-key override but no separate dev-key override; do not assume fork-signed dev-channel releases will verify until that support is added.

For an existing installation, the in-app updater can use the fork's signed GitHub release manifest and local archive path once the matching `release_pubkey` is configured. This does not require the channel CDN: the app verifies the release manifest and archive before invoking the bundled installer with `--local`.

The `release_pubkey` in `update_urls.json` is read by the application, not by the shell installer. A fresh install through the one-line `install.sh` route requires a fork-owned channel CDN that serves signed channel manifests and the pinned `helix-verify` binaries. The shell installer must also trust the fork's release-signing public key: either compile it into the bundled `helix-verify` via `include/system/release_signature.h`, or explicitly export `HELIX_RELEASE_PUBKEY` when running the installer. Until the CDN, verifier pin and matching key are configured, the installer deliberately refuses an unverifiable latest release. Do not point it back to the upstream CDN. The application-side `r2_url` and installer-side `R2_BASE_URL` are separate settings.