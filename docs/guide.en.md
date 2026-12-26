# 1. What this is

How to install **Windows XP SP3 x86** on the **Acer Extensa 2519** (Intel Braswell, Celeron N3060) and get it into working shape. Much of it may apply to other Braswell machines, but everything was tested on **one** laptop.

Three confidence levels are used:

- **Verified**: worked on this machine, or is visible in the code of the files.
- **From notes**: obtained during the project, not re-checked.
- **Unconfirmed**: a hypothesis or an open question.

## Quick start

1. Make a disk image: the steps below can destroy data.
2. BIOS: Legacy mode, Secure Boot off, F12 boot menu on.
3. Prepare a USB stick with WinSetupFromUSB and install XP (section 4).
4. Apply the three fixes: `python xp_fix.py --check`, then `python xp_fix.py` (section 7).
5. Install drivers: general, Intel Serial IO, Realtek Ethernet (if present), video, audio, Wi-Fi/GPIO, and only the remaining null drivers (section 8).
6. Go through the checklist (section 9).

## What works

| Component | Status | Provided by |
|---|---|---|
| Restart | **Verified** | `/FORCERESETREG` |
| Power off without the click | **Verified** | `genahci.sys` patch |
| Embedded Controller, battery, lid | **Verified** | `acpi.sys` patch |
| Keyboard and touchpad | **Verified** | PS/2 mode, stock `i8042prt` |
| Wi-Fi (Atheros) | **Verified** | `netathw` 10.0.0.274 x86 |
| Serial IO controllers (`808622C1`, `INTL9C60`) | **Verified on this setup** | Intel Atom E3800 IO package; I2C-HID child is a separate device |
| Sleep (S3) | **Verified** | reported working on this laptop |
| Video 1366x768x32 | From notes | WINVBE, no hardware 3D |
| Sound (Realtek ALC255) | From notes | WDMHDA |
| USB, card reader, chipset | From notes | build drivers and SDIO |
| Realtek PCIe GbE | From notes | driver package 5.836.0125.2018; match the Hardware ID |
| Hibernation (S4) | **Unconfirmed** | not verified on this laptop |
| I2C-HID (`ACPI\PNP0C50`) | Not working (Code 12) | remains unresolved after Serial IO driver installation; also observed on Windows 7 |
| Hardware 3D | Not available | no XP driver for this GPU |
# 2. Hardware

| Part | Value |
|---|---|
| Laptop | Acer Extensa 2519 (configurations vary) |
| SoC | Intel Celeron N3060, Braswell, 2 cores |
| Firmware | Insyde, BIOS/CSM boot |
| Graphics | Intel HD Graphics (Gen8 LP) |
| Audio | controller `PCI\VEN_8086&DEV_2284`, codec `HDAUDIO\FUNC_01&VEN_10EC&DEV_0255` |

## Hardware IDs that need attention

| ID | What it is | Solution |
|---|---|---|
| `ACPI\PNP0C09` | Embedded Controller | `acpiec.sys` after patching `acpi.sys` |
| `ACPI\INT33FF` | GPIO controller | Intel driver from the Atom E3800 IO package, **do not null it** |
| `ACPI\INTL9C60` | Serial IO DMA | Intel Atom E3800 IO package; `Null_INTL9C60.inf` is an optional fallback only |
| `ACPI\808622C1` | Serial IO I2C controller | Intel Atom E3800 IO package; `Null_808622C1.inf` is an optional fallback only |
| `ACPI\PNP0C50` | I2C-HID child device | Code 12 remains unresolved on this setup; not the same as the Serial IO controller |
| `ACPI\80860F14` | SoC SD/MMC controller | current null driver |
| `PCI\VEN_8086&DEV_2298` | Intel TXE | current null driver |
| `ACPI\MSFT0101` | TPM 2.0 | current null driver |

Check the IDs in Device Manager first: **Properties, Details tab, Device Instance Id or Hardware Ids**.

# 3. What you need

- A USB stick, 4 GB or more (it will be formatted).
- A second stick or external disk with a Linux live system or WinPE for rescue.
- A USB mouse for the installation.
- **Your own Windows XP licence** and installation image.
- [WinSetupFromUSB](https://www.winsetupfromusb.com/) on the computer that prepares the stick.
- Python 2.7 or 3.4 on XP (for the patcher), or Linux for offline patching.

## The image used

The project was done with **Windows XP Professional SP3 x86 Integral Edition** (distributed by its author through the zone94 site). It is an unofficial modification of Windows: there is deliberately no link here, and you judge the legal side yourself.

What matters in such a build:

- a backported AHCI driver (`genahci.sys`, 6.3.0.1) with `storport.sys` from Windows 7 and `ntoskrn8.sys`;
- backported USB 3.0 and KMDF 1.11;
- a modified `acpi.sys` 6.0.5048.0 (Longhorn branch).

In the build's **patch integrator** the drivers marked **Microsoft** (backported) and the **custom ACPI** driver were chosen. Menu names and numbers change between releases, so go by the result: after installation compare file versions and SHA-1 (Appendix A).

# 4. Installing from USB (WinSetupFromUSB)

## 4.1. Preparing the stick

1. Unpack the ISO into a folder (it must contain `I386`).
2. Run WinSetupFromUSB as administrator and select **the right stick**.
3. Tick **Auto format it with FBinst**, choose FAT32 or NTFS. The stick will be erased.
4. Tick **Windows 2000/XP/2003 Setup** and point it to the folder.
5. Press **GO** and wait.

## 4.2. BIOS settings

- F2 at power on: Setup. Select **Legacy**, disable **Secure Boot**.
- Enable **F12 Boot Menu** if the option exists.
- If options are greyed out, setting a Supervisor Password often helps on Acer.

## 4.3. The two setup stages

1. F12, boot from the stick, **Windows XP/2000/2003 Setup**, then **First part**. This is text mode: choose a partition, format, copy files.
2. After the reboot **boot from the stick again** and choose **Second part**. Graphical setup starts.
3. Keep the stick in until you see the desktop and have checked that the system boots without it.

> Until the fixes are applied, restart may hang. If the shutdown screen stays for several minutes, switch the laptop off with the power button.

# 5. Where to put the system

## 5.1. XP as the only system

The simplest way. The disk must use **MBR**: if it is GPT now (usual after a UEFI install of Windows or Linux), it has to be repartitioned and all data is lost.

In the first setup stage delete the old partitions, create one NTFS partition and install into it. XP writes its own boot loader; GRUB is not needed.

## 5.2. XP next to Linux

1. Free a **separate primary partition** for XP beforehand (the most reliable option).
2. Back up the MBR and partition table:

```
sudo dd if=/dev/sda of=mbr-backup.bin bs=512 count=1
sudo sfdisk -d /dev/sda > partitions.txt
```

3. Install XP. Setup **overwrites the boot code in the MBR** and GRUB disappears. This is expected.
4. Boot a Linux live system in Legacy mode and restore GRUB (use your own disk and partition):

```
sudo mount /dev/sda5 /mnt
# if /boot is a separate partition, mount it on /mnt/boot
sudo grub-install --target=i386-pc --boot-directory=/mnt/boot /dev/sda
```

On Fedora and related systems the command is `grub2-install`.

5. Boot your Linux, add an entry from `boot/grub.cfg.example` to `/etc/grub.d/40_custom` and run `sudo update-grub`.

```
menuentry "Windows XP" {
    insmod part_msdos
    insmod ntfs
    insmod ntldr
    search --no-floppy --fs-uuid --set=root XXXX-XXXX
    ntldr /ntldr
}
```

## 5.3. XP on a USB drive

**From notes:** in this project XP was installed with WinSetupFromUSB onto the same stick the setup ran from, and booted through GRUB. XP had to see its disk as the first one:

```
drivemap -s hd0 hd1
ntldr /ntldr
```

The exact WinSetupFromUSB options used for that installation were not recorded, so there is no step-by-step here. For everyday use install to the internal disk.

If GRUB says `cannot get C/H/S values`, remove the `acpi` command from the menu entry: in this project that command caused it.

## 5.4. Moving an installed system

Copying files does not make XP bootable: `boot.ini` paths, drive letters and boot drivers have to match. This was **not tested** and is not described. It is safer to install XP again on the target disk and repeat sections 7 and 8.

# 6. Before changing anything

- Image the system partition.
- Make sure the rescue stick boots and sees the XP disk.
- Copy `boot.ini`, `acpi.sys` and `genahci.sys` somewhere else.

# 7. The three fixes

One script, `tools/xp_fix.py`, does all of them:

```
python xp_fix.py --check              show only
python xp_fix.py                      apply
python xp_fix.py --only boot          one item: acpi, ahci, boot
```

From Linux, with the XP partition mounted on `/mnt/xp`:

```
python3 xp_fix.py --windir /mnt/xp/WINDOWS --boot /mnt/xp/boot.ini
```

The script keeps backups (`.bak`), patches `dllcache` too, checks the SHA-1 of the drivers and refuses to change an unknown file without `--force`. Afterwards **shut down and power on again**: the first shutdown still runs the old driver from memory.

## 7.1. Embedded Controller: code 10

**Symptoms.** `ACPI\PNP0C09` with code 10, no battery, no reaction to the lid. Two errors in the event log: from `acpi`, "EC did not respond within the specified timeout period", and from `acpiec`, "EC hardware returned data when none was requested".

**Likely cause.** The Longhorn-based `acpi.sys` has its own EC code. Together with XP's `acpiec.sys` there are two owners of one controller.

**Fix.** The `ECDT` signature that the driver code looks for becomes `ECDX`. One byte plus the file checksum change. `acpiec.sys` is not touched.

**Not explained.** The change works (verified), but the mechanism is **unconfirmed**: the ACPI dump of this laptop has no ECDT table.

Do not simply disable `ACPIEC` instead: according to the notes this caused a BSOD.

## 7.2. Restart hangs

**Symptoms.** Power off works, restart stays on the shutdown screen forever.

**Cause.** The HAL (`halmacpi.dll` 5.1.2600.5687) reads the FADT. If it reports an 8042 controller, by default the HAL **does not write the ACPI reset register** and only sends `0xFE` to port `0x64`. That does not reset this machine.

**Fix.** The `/FORCERESETREG` switch on the system line in `boot.ini`:

```
multi(0)disk(0)rdisk(0)partition(1)\WINDOWS="Windows XP" /noexecute=optin /fastdetect /FORCERESETREG
```

The script adds the switch to the default entry and keeps a spare `(old)` entry. `boot.ini` is hidden and system; to edit it by hand use System Properties, Advanced, Startup and Recovery, Edit.

**Where the switch comes from.** Found by disassembling `hal.dll`. Microsoft's KB833721 article on `boot.ini` switches does not list it, but a [Japanese list of HAL switches](https://win2k.org/blog/2012/08/07/1697513/) includes it and cites Microsoft KB822624 for it (we have not opened that article).

## 7.3. Click and chirp at power off

**Symptoms.** XP cuts power abruptly with a click; Windows 7 on the same laptop powers off quietly.

**Cause.** At shutdown `genahci.sys` only flushes the cache (`FLUSH CACHE`). It sends `STANDBY IMMEDIATE` only in dump or hibernation mode, so the disk loses power while running.

**Fix.** One byte: the driver sends `STANDBY IMMEDIATE` on every `SRB_FUNCTION_SHUTDOWN`. The disk now also stops on restart.

**Check.** Compare SMART attribute `C0` in CrystalDiskInfo before and after a few power offs.

The patch is tied to one build of `genahci.sys`. If you get BSOD `0x0000007B` afterwards, restore `genahci.sys.bak` from the rescue system.

# 8. Drivers

## 8.1. Order

1. [Snappy Driver Installer Origin](https://www.snappy-driver-installer.org/) for chipset, USB and card reader. **Untick** ACPI, storage controller and video drivers so it does not replace the working ones: a wrong storage or ACPI driver can cause BSOD `0x7B` or `0xA5`.
2. Install the Intel **Atom E3800 Win7 IO Drivers 32-bit** package before considering Serial IO fallback stubs (see section 8.4).
3. Install the matching Realtek Ethernet driver if this configuration has a Realtek PCIe GbE adapter (section 8.5), then Wi-Fi, video and audio.
4. Install only the three current null drivers listed in section 8.7. The two Serial IO null INF files are optional fallbacks; do not install them if the Intel package has bound those devices.
## 8.2. Video: WINVBE

Project: [github.com/ages2001/WINVBE](https://github.com/ages2001/WINVBE) (GPL-3.0). It drives the card through the VESA BIOS, so Legacy/CSM mode is required.

Install: Device Manager, Update Driver, Have Disk, folder `NT\I386\2KXP`.

**Limitations.** No hardware 2D/3D. **From notes**, starting Direct3D programs can drop the display to 640x480 in 16 colours; OpenGL works. Try the latest release and report the problem to the author. Sleep (S3) is verified on this laptop. Hibernation (S4) remains unconfirmed.

## 8.3. Audio: WDMHDA

Project: [github.com/andrew-hoffman/WDMHDA](https://github.com/andrew-hoffman/WDMHDA).

1. In Device Manager find the HD Audio **controller** (`PCI\VEN_8086&DEV_2284`). With KB888111 installed it appears under System devices as Microsoft UAA Bus Device.
2. Update the driver of the **controller** with `HDA.inf`. **Do not** install it on the `HDAUDIO\...` codec device.
3. If asked about older `ksuser.dll` or `stream.sys`, keep the newer files.
4. Restart.

This avoids an earlier problem: with the stock UAA bus the ALC255 codec appeared only after disabling and enabling the device by hand, and vanished after a reboot.

## 8.4. Intel Serial IO and GPIO

Install the **Atom E3800 Win7 IO Drivers 32-bit** package (dated 25 May 2016 in the package notes used for this project). On the tested configuration it provides the Serial IO drivers `iaioi2c` and `ialpssdma`, as well as GPIO `iaiogpio`. It binds `ACPI\808622C1` and `ACPI\INTL9C60`, so their null INF files should not be installed after the Intel drivers have attached successfully.

The GPIO INF lists `ACPI\INT33FF`; the tested GPIO driver is `iaiogpio` 1.1.7.1032. It requires **KMDF 1.11**, which stock XP does not have: a backport is needed (Integral Edition includes one).

If setup asks for `WdfCoInstaller01011.dll`, point it to `C:\WINDOWS\system32`. Some bundles ship a **64-bit** copy of this library next to the driver; it will not work. Confirm the device IDs and driver binding in Device Manager; package contents and matching IDs can vary.

## 8.5. Ethernet: Realtek PCIe GbE

The package recorded for this project is `pcie-install-5836-02142018.zip`, driver version **5.836.0125.2018**. It is not included in this repository. Before installation, check the adapter's Hardware IDs in Device Manager and confirm that the package INF contains a matching ID; do not force this driver onto a different Ethernet controller. Other Extensa 2519 configurations may use different hardware.

## 8.6. Wi-Fi

The tested unit has an Atheros adapter; the working driver is `netathw.inf` / `athw.sys` 10.0.0.274 x86 (WHQL). SDIO did not find it. Get the package from the adapter or laptop vendor and install it with Have Disk. Other configurations may use a different chip.

## 8.7. Three current null drivers and two optional fallbacks

On the tested setup, install null drivers only for these three devices if they remain unknown after the vendor drivers:

- `ACPI\80860F14` — SoC SD/MMC controller.
- `PCI\VEN_8086&DEV_2298` — Intel TXE.
- `ACPI\MSFT0101` — TPM 2.0.

The repository also retains two Serial IO fallback INF files:

- `Null_INTL9C60.inf` — use only if the Intel package does not bind `ACPI\INTL9C60`.
- `Null_808622C1.inf` — use only if the Intel package does not bind `ACPI\808622C1`.

A null driver (`drivers/stubs`) **enables nothing**; it only removes the "unknown device" entry. Do not install a fallback stub over a working Intel driver. Install through Device Manager: Update Driver, choose manually, Have Disk. XP warns that the INF is unsigned.

The separate I2C-HID child device `ACPI\PNP0C50` remains Code 12 on the tested XP setup, even after the Serial IO controllers are installed; the same Code 12 was observed on Windows 7. This is unresolved. The idea that XP's ACPI driver fails to parse the required `I2cSerialBus` / `GpioInt` resources is a **hypothesis**, not a confirmed diagnosis. A null INF does not fix that resource problem.

## 8.8. Single-file installer

`driverpack/setup.nsi` is built with NSIS (`makensis setup.nsi`). The exe contains all five null INF files: the three current stubs are selected by default, while the two Serial IO fallback sections are optional and unselected by default. Put folders `wifi` and `gpio` with your own vendor drivers next to the exe. The Intel Serial IO and Realtek Ethernet packages are not bundled.
# 9. Checklist

- [ ] Device Manager shows no yellow marks.
- [ ] "ACPI Embedded Controller" has no code 10; battery level is shown.
- [ ] Restart works three times in a row.
- [ ] Power off without a click; SMART `C0` does not grow.
- [ ] Keyboard and touchpad work after a restart.
- [ ] Sound works after a cold start, speakers and headphones tested.
- [ ] Wi-Fi connects.
- [ ] An image of the finished system is made.

# 10. Troubleshooting

| Symptom | Likely cause | What to do |
|---|---|---|
| BSOD `0x7B` during setup or after patching | missing or wrong AHCI driver | another integrator option; restore `.bak` |
| BSOD `0xA5` | ACPI driver cannot handle the tables | another `acpi.sys` in the integrator |
| EC code 10 | patch not applied | section 7.1 |
| Restart hangs | no `/FORCERESETREG` | section 7.2 |
| Click at power off | old `genahci.sys` | section 7.3; check `dllcache` |
| Patch reverted | Windows File Protection or an update | run the script again |
| No sound | driver is on the codec | section 8.3 |
| 640x480, 16 colours | Direct3D crash in the video driver | restart; avoid Direct3D HAL in that program |
| I2C-HID `ACPI\PNP0C50` has Code 12 | unresolved; also observed on Windows 7 | remains open; a null INF does not fix it |
| Touchpad dead after closing the lid | same behaviour noted in Windows 7 | try Fn+F7 (reported workaround; cause unknown) |
| `cannot get C/H/S values` | `acpi` command in GRUB | remove it |

## Rollback

From the rescue system rename `*.sys.bak` back to `*.sys` in `system32\drivers` (and `dllcache`). To bypass the `boot.ini` switch pick the `(old)` entry in the boot menu.

# 11. What did not work

So that you do not spend evenings on it:

- passing a custom DSDT with GRUB's `acpi` command;
- ACPI-Patcher booting through FreeDOS (`Invalid opcode`, `MCB chain corrupted`);
- disabling `HIMEMX` and `DOS=HIGH`;
- disabling `ACPIEC` without a replacement (BSOD);
- patching the stock UAA driver to get sound;
- Windows 7 I2C drivers and the [I2C-Controller-XP](https://github.com/UsefulVideos/I2C-Controller-XP) project;
- TXE 2.0.0.1067 x86.

# Appendix A. Technical details

## Verified files (SHA-1)

| File | Version | SHA-1 before | SHA-1 after |
|---|---|---|---|
| `acpi.sys` | 6.0.5048.0 | `fd87553386cc381a6de952bb158bc43a25679d5f` | `30535a58426b6db2df0f5daf9e306364f61b442a` |
| `genahci.sys` | 6.3.0.1 | `7288d37de104677e46c06266f5be09051214c655` | `1c16d104e9f2f1bfef83ae8158d5ff21a1fc5bd3` |
| `hal.dll` | 5.1.2600.5687 | `e6849bd14c6e5e73271120f43ae3004abd0e497a` | not modified |

The "before" SHA-1 of `acpi.sys` was obtained by restoring the changed byte and checksum.

## Offsets

| File | Where | Before, after |
|---|---|---|
| `acpi.sys` | file offset `0x7A08` (constant in `mov edi`) | `54`, `58` |
| `genahci.sys` | file offset `0x6C2E` (standby flag in the shutdown branch) | `00`, `01` |
| `hal.dll` | switch string VA `0x8002E8C8`, flag `0x80023448`, check `0x800168D8` | read only |

HAL addresses assume image base `0x80010000`. Besides these bytes only the PE CheckSum field changes: XP will not load a boot driver with a wrong checksum.

# Appendix B. ACPI of this laptop

- FADT: reset register at port `0xB2`, value `0xFB` (the BIOS SMI handler performs the reset); `IAPC_BOOT_ARCH` reports an 8042.
- `_S5` and `PM1a_CNT 0x404` look normal.
- Keyboard `PNP0303`, ports 60h/64h, IRQ1; under XP the touchpad works over PS/2.
- `EC0`, `_GPE = 0x16`.

No obvious DSDT error explaining the three problems was found. Table dumps are not included; dump your own with `acpidump -b` from [ACPICA](https://github.com/acpica/acpica) and decompile with `iasl -d`.

# Appendix C. Open questions

- Why masking ECDT helps without the table itself.
- Whether the EC conflict exists on plain XP SP3 without Integral Edition.
- Why I2C-HID `ACPI\PNP0C50` reports Code 12; whether missing `I2cSerialBus` / `GpioInt` resource handling is involved (hypothesis only).
- Hibernation (S4) with WINVBE.
- Behaviour on other Extensa 2519 configurations and other Braswell machines.

If you test on your machine, open an issue: model, Hardware IDs, file versions and SHA-1, and the result. Do not attach serial numbers or vendor binaries.

# Appendix D. Rights and credits

Scripts and the installer are MIT licensed. The repository holds no Windows files, vendor drivers, patched binaries, keys or firmware dumps. See `LEGAL.md`. This is not legal advice.

Thanks to the authors of [WINVBE](https://github.com/ages2001/WINVBE) and [WDMHDA](https://github.com/andrew-hoffman/WDMHDA), to the authors of the driver backports, and to the [MSFN](https://msfn.org/) and [Win-Raid](https://winraid.level1techs.com/) communities.

The guide is based on the laptop owner's experience, written with the help of AI assistants. You do everything at your own risk.
