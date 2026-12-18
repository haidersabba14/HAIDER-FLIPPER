# HAIDER FLIPPER

Native SwiftUI iPhone network-control lab.

## Included
- Bonjour discovery for common local-network service types.
- Manual host/IP and port entry.
- Configurable HTTP GET/POST test request for devices exposing a documented local API.
- GitHub Actions workflow that packages an unsigned iOS IPA.

## Important limits
- An unsigned IPA is not normally installable on iPhone without a compatible signing/install method.
- iPhone has no built-in IR transmitter. Real IR transmission requires external hardware.
- Sub-GHz, 125 kHz RFID, iButton and GPIO require external hardware.
- Discovery is not control. A device must expose a supported network API.
- Older Haier Android 4.4.4 TVs may not expose a compatible remote-control API.
- Use only with devices you own or are authorized to test.

## Build
Push to main or run the workflow manually from the Actions tab. Download the `HAIDER-FLIPPER-unsigned-ipa` artifact.
