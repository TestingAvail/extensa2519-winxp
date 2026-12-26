# Windows XP на Acer Extensa 2519 (Intel Braswell, Celeron N3060)

Полный гайд: [docs/Extensa2519-WinXP-Guide.pdf](docs/Extensa2519-WinXP-Guide.pdf)
(исходник: [docs/guide.ru.md](docs/guide.ru.md)).

- `tools/xp_fix.py`: три исправления (EC, перезагрузка, парковка диска)
- `drivers/stubs/`: пустые INF для пяти устройств без драйверов
- `driverpack/`: NSIS-скрипт установщика
- `boot/`: примеры для GRUB
- [LEGAL.md](LEGAL.md): почему здесь нет ни одного чужого бинарника

Начните с `python tools/xp_fix.py --check`.
