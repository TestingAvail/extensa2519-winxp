Extensa 2519, Windows XP x86: installer for null drivers and your own drivers

The exe itself contains only five null-driver INF files. Put vendor drivers
next to it yourself:
  wifi\   netathw.inf, netathw.cat, athw.sys (Atheros x86)
  gpio\   iaiogpio.inf, iaiogpio.sys, iaiogpio.cat (1.1.7.1032)

GPIO needs KMDF 1.11. On XP that exists only as a backport (included in
Integral Edition); the installer takes the 32-bit WdfCoInstaller01011.dll
from system32.
