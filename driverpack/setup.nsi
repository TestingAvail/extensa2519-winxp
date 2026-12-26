; License: MIT. Builds with: makensis setup.nsi
; Contains five INF stubs: three default selections and two optional Serial IO fallbacks.
; Vendor drivers are read from folders next to the exe.
Unicode true
Name "XP driver pack - Extensa 2519"
OutFile "xp-extensa-drivers.exe"
InstallDir "$WINDIR\XPDriverPack"
RequestExecutionLevel admin
SetCompressor /SOLID lzma
ShowInstDetails show
!include LogicLib.nsh
Page components
Page instfiles

; HWID INF  -> $0 = 1 on success, $1 = error code
!macro Drv HWID INF
  System::Call 'newdev::UpdateDriverForPlugAndPlayDevicesW(p $HWNDPARENT, w "${HWID}", w "${INF}", i 1, *i .r2) i .r0 ?e'
  Pop $1
  ${If} $0 <> 0
    ${If} $2 <> 0
      SetRebootFlag true
    ${EndIf}
  ${EndIf}
!macroend
!macro Report NAME
  ${If} $0 <> 0
    DetailPrint "OK: ${NAME}"
  ${Else}
    DetailPrint "NOT INSTALLED: ${NAME} (error $1)"
  ${EndIf}
!macroend

Section "-files"
  SetOutPath "$INSTDIR"
  File "README.txt"
SectionEnd

Section "Wi-Fi Atheros from the wifi folder next to the exe"
  ${IfNot} ${FileExists} "$EXEDIR\wifi\netathw.inf"
    DetailPrint "Wi-Fi: folder wifi not found, skipped"
    Return
  ${EndIf}
  StrCpy $3 0
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0013" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0014" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0015" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0016" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0017" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0018" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0019" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_001A" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_001B" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_001C" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_001D" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0023" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0024" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0029" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_002A" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_002B" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_002C" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_002D" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_002E" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0030" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0032" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0033" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0034" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0036" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_0037" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_1014" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_ABCD" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_FF19" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_FF1C" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  ${If} $3 == 0
    !insertmacro Drv "PCI\VEN_168C&DEV_FF1D" "$EXEDIR\wifi\netathw.inf"
    ${If} $0 <> 0
      StrCpy $3 1
    ${EndIf}
  ${EndIf}
  StrCpy $0 $3
  !insertmacro Report "Wi-Fi Atheros"
SectionEnd

; Optional fallbacks: leave unchecked when the Intel Atom E3800 IO package
; has successfully installed drivers for these devices.
Section /o "Optional fallback null driver: Intel Serial IO DMA (INTL9C60)"
  SetOutPath "$INSTDIR\stubs"
  File "..\drivers\stubs\Null_INTL9C60.inf"
  !insertmacro Drv "ACPI\INTL9C60" "$INSTDIR\stubs\Null_INTL9C60.inf"
  !insertmacro Report "Intel Serial IO DMA (INTL9C60)"
SectionEnd

Section /o "Optional fallback null driver: Intel Serial IO I2C (808622C1)"
  SetOutPath "$INSTDIR\stubs"
  File "..\drivers\stubs\Null_808622C1.inf"
  !insertmacro Drv "ACPI\808622C1" "$INSTDIR\stubs\Null_808622C1.inf"
  !insertmacro Report "Intel Serial IO I2C (808622C1)"
SectionEnd

Section "Null driver: Intel SDIO (80860F14)"
  SetOutPath "$INSTDIR\stubs"
  File "..\drivers\stubs\Null_80860F14.inf"
  !insertmacro Drv "ACPI\80860F14" "$INSTDIR\stubs\Null_80860F14.inf"
  !insertmacro Report "Intel SDIO (80860F14)"
SectionEnd

Section "Null driver: Intel TXE (8086:2298)"
  SetOutPath "$INSTDIR\stubs"
  File "..\drivers\stubs\Null_8086_2298.inf"
  !insertmacro Drv "PCI\VEN_8086&DEV_2298" "$INSTDIR\stubs\Null_8086_2298.inf"
  !insertmacro Report "Intel TXE (8086:2298)"
SectionEnd

Section "Null driver: TPM 2.0 (MSFT0101)"
  SetOutPath "$INSTDIR\stubs"
  File "..\drivers\stubs\Null_MSFT0101.inf"
  !insertmacro Drv "ACPI\MSFT0101" "$INSTDIR\stubs\Null_MSFT0101.inf"
  !insertmacro Report "TPM 2.0 (MSFT0101)"
SectionEnd

Section "Intel GPIO from the gpio folder next to the exe"
  ${IfNot} ${FileExists} "$EXEDIR\gpio\iaiogpio.inf"
    DetailPrint "GPIO: folder gpio not found, skipped"
    Return
  ${EndIf}
  CreateDirectory "$INSTDIR\gpio"
  CopyFiles /SILENT "$EXEDIR\gpio\*.*" "$INSTDIR\gpio"
  ; the WDF coinstaller must be 32-bit: check the PE machine field of the system32 copy
  StrCpy $7 0
  ClearErrors
  FileOpen $4 "$SYSDIR\WdfCoInstaller01011.dll" r
  ${IfNot} ${Errors}
    FileSeek $4 60 SET
    FileReadWord $4 $5
    IntOp $5 $5 + 4
    FileSeek $4 $5 SET
    FileReadWord $4 $6
    FileClose $4
    ${If} $6 == 332
      StrCpy $7 1
    ${EndIf}
  ${EndIf}
  ${If} $7 == 1
    CopyFiles /SILENT "$SYSDIR\WdfCoInstaller01011.dll" "$INSTDIR\gpio"
    !insertmacro Drv "ACPI\INT33FF" "$INSTDIR\gpio\iaiogpio.inf"
    !insertmacro Report "Intel GPIO"
  ${Else}
    DetailPrint "GPIO skipped: no 32-bit $SYSDIR\WdfCoInstaller01011.dll (KMDF 1.11)"
  ${EndIf}
SectionEnd

Section "-finish"
  ExecShell "open" "$INSTDIR\README.txt"
  ${If} ${RebootFlag}
    DetailPrint "Restart required."
  ${EndIf}
SectionEnd
