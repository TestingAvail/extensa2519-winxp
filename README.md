# Windows XP on Acer Extensa 2519 (Intel Braswell, Celeron N3060)

Fixes and a field guide for running **Windows XP SP3 x86** on the **Acer
Extensa 2519** and possibly other **Braswell** machines (N3050/N3060/N3160...).
Tested on **one** Extensa 2519. Full guide (Russian):
[docs/Extensa2519-WinXP-Guide.pdf](docs/Extensa2519-WinXP-Guide.pdf)

## Three problems, three small fixes

| Symptom | Cause | Fix |
|---|---|---|
| Embedded Controller `ACPI\PNP0C09` code 10, no battery/lid; event log: *EC did not respond*, *EC hardware returned data when none was requested* | The Longhorn-based `acpi.sys` (6.0.5048.0) clashes with `acpiec.sys` | the `ECDT` signature it looks for becomes `ECDX` (1 byte) |
| Restart hangs on the shutdown screen | XP's HAL skips the ACPI reset register when FADT reports an 8042 controller | `/FORCERESETREG` in `boot.ini` |
| Loud click/chirp at power off | `genahci.sys` only flushes the cache on shutdown | also send STANDBY IMMEDIATE (1 byte) |

```
python tools/xp_fix.py --check      # dry run
python tools/xp_fix.py              # apply; backups are kept
```

Python 2.7 / 3.4 on XP, or offline from Linux:
`python3 tools/xp_fix.py --windir /mnt/xp/WINDOWS --boot /mnt/xp/boot.ini`

Driver patches apply only to the verified files (SHA-1 is checked).

## Other drivers
Video: [WINVBE](https://github.com/ages2001/WINVBE) (no hardware 3D).
Audio: [WDMHDA](https://github.com/andrew-hoffman/WDMHDA), install it on the
HD Audio **controller**, not on the codec. Touchpad and keyboard: PS/2.
I2C: not working.

No vendor binaries are distributed here, see [LEGAL.md](LEGAL.md).
Code: MIT.

*Keywords: Acer Extensa 2519 Windows XP, Braswell XP drivers, Celeron N3060 XP,
XP restart hangs, XP embedded controller code 10, FORCERESETREG.*
