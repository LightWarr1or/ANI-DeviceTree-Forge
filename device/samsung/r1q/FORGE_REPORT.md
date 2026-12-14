# ANI-DeviceTree-Forge — Recovery Tree Report (`samsung/r1q`)

| Property | Value |
| :--- | :--- |
| **Device** | samsung SM-A805F (`r1q`) |
| **Vendor / Platform** | `samsung` / `sm6150` |
| **Android / API** | Android 15 (SDK 35, Shipping API 28) |
| **Kernel** | `4.14.190-saarium+` (Non-GKI) |
| **Partition Layout** | A-only / Legacy |
| **Recovery Flavor** | `orangefox` (`omni_r1q`) |
| **Build Target** | `recoveryimage` |
| **Display** | `1080x2400` (`portrait_hdpi`) |
| **Generator Engine** | `twrpdtgen + ANI Live Patcher` |
| **Bundled GKI `.ko` Modules** | `0` |

## Safety & Testing Instructions

> **ALWAYS test with `fastboot boot` before permanently flashing!**

```bash
# 1. Boot temporarily without modifying any partition (safe!)
fastboot boot recovery.img
```

- **Target Scope:** Boot + Touch + ADB + USB-OTG/SD + Flashing.
- **FBE `/data` Decryption:** Stock `fileencryption=` flags were preserved as comments inside `recovery/root/system/etc/recovery.fstab`. Adding full Android 13–16+ Keymint/Gatekeeper FBE decryption requires matching vendor crypto HAL blobs and is intentionally left as an optional manual post-bringup step so the recovery boots reliably first.
- **GKI `vendor_boot` Caution:** On Android 12–16+ devices where recovery lives inside `vendor_boot`, **never** flash an untested image directly over `vendor_boot_a`/`vendor_boot_b` without keeping a backup of your stock `vendor_boot.img` (already saved inside your ANI dump!).

## Bundled Kernel Modules (`recovery/root/vendor/lib/modules/`)

_None (built-in kernel drivers or skipped by user)._
