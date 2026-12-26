# Windows XP on Acer Extensa 2519 (Intel Braswell, Celeron N3060)

**English** | [Русский](README.ru.md)

A guide and small patches that make **Windows XP SP3 x86** restart, power off
and see its Embedded Controller on a 2015 Braswell laptop. Tested on **one**
Extensa 2519; other Braswell machines may benefit too.

**Full guide:** [PDF, English](docs/Extensa2519-WinXP-Guide-EN.pdf) ·
[read online](docs/guide.en.md) ·
[PDF, Russian](docs/Extensa2519-WinXP-Guide.pdf)

## The three fixes

| Symptom | Cause | Fix |
|---|---|---|
| Embedded Controller `ACPI\PNP0C09` code 10, no battery or lid; event log: *EC did not respond*, *EC hardware returned data when none was requested* | The Longhorn-based `acpi.sys` 6.0.5048.0 clashes with `acpiec.sys` | 1 byte: the `ECDT` signature it looks for becomes `ECDX` |
| Restart hangs on the shutdown screen | XP's HAL skips the ACPI reset register when the FADT reports an 8042 | `/FORCERESETREG` in `boot.ini` |
| Loud click or chirp at power off | `genahci.sys` only flushes the cache at shutdown | 1 byte: also send STANDBY IMMEDIATE |

## Status

| Works (verified) | Works (from notes) | Unconfirmed / not working |
|---|---|---|
| Restart, power off, EC and battery, keyboard, touchpad, Wi-Fi | Video 1366x768, sound, USB, card reader | Sleep and hibernation unconfirmed; no I2C, no hardware 3D |

## Quick start

1. **Back up your disk.**
2. Set the BIOS to Legacy mode with Secure Boot off.
3. Install XP from USB ([guide, section 4](docs/guide.en.md)).
4. Apply the fixes:

```
python tools/xp_fix.py --check      # dry run
python tools/xp_fix.py              # apply, backups are kept
```

Then shut down and power on again. Python 2.7 or 3.4 on XP, or offline from
Linux:

```
python3 tools/xp_fix.py --windir /mnt/xp/WINDOWS --boot /mnt/xp/boot.ini
```

The driver patches are tied to specific files; their SHA-1 is checked.

## Drivers

| Part | Driver | Note |
|---|---|---|
| Video | [WINVBE](https://github.com/ages2001/WINVBE) | no hardware 3D |
| Audio | [WDMHDA](https://github.com/andrew-hoffman/WDMHDA) | install on the HD Audio **controller**, not the codec |
| Touchpad, keyboard | built into XP | PS/2 mode |
| GPIO, Wi-Fi | vendor packages | see the guide, section 8 |
| 5 devices without drivers | [null INF files](drivers/stubs) | they enable nothing |

## Repository

| Folder | Contents |
|---|---|
| [docs](docs) | the guide in English and Russian |
| [tools](tools) | `xp_fix.py`, the patcher |
| [drivers/stubs](drivers/stubs) | null drivers |
| [driverpack](driverpack) | NSIS installer script |
| [boot](boot) | GRUB example |

## Legal and contributing

No Windows files, vendor drivers, patched binaries, keys or firmware dumps are
here, see [LEGAL.md](LEGAL.md). You need your own Windows XP licence.
Code is MIT licensed. Test reports are welcome in Issues.

*Keywords: Acer Extensa 2519 Windows XP, Braswell XP drivers, Celeron N3060 XP,
XP restart hangs, XP embedded controller code 10, FORCERESETREG.*
