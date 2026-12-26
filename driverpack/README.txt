Extensa 2519, Windows XP x86: installer for null drivers and your own drivers

The exe contains five null-driver INF files: three are selected by default
for the tested setup, and two Serial IO fallback stubs are optional and
unselected by default. Do not install a fallback if the Intel package has
already bound that device.

Put vendor drivers next to the exe yourself:
  wifi\   netathw.inf, netathw.cat, athw.sys (Atheros x86)
  gpio\   iaiogpio.inf, iaiogpio.sys, iaiogpio.cat (1.1.7.1032)

The Intel Atom E3800 IO package (Serial IO and GPIO) and the Realtek Ethernet
driver are not bundled. Match each package to the Hardware ID shown by
Device Manager before installation.

GPIO needs KMDF 1.11. On XP that exists only as a backport (included in
Integral Edition); the installer takes the 32-bit WdfCoInstaller01011.dll
from system32.
