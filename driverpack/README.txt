Extensa 2519, Windows XP x86: установщик заглушек и ваших драйверов

В самом exe есть только пять INF-заглушек. Драйверы производителей
положите рядом с exe сами:
  wifi\  netathw.inf, netathw.cat, athw.sys (Atheros x86)
  gpio\  iaiogpio.inf, iaiogpio.sys, iaiogpio.cat (1.1.7.1032)

GPIO требует KMDF 1.11. На XP это только бэкпорт (есть в Integral
Edition); установщик берёт 32-битный WdfCoInstaller01011.dll из system32.
