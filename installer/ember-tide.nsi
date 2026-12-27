; 燼潮戰記 Windows 安裝程式：每位使用者各自安裝，不需要系統管理員權限
Unicode true
!include "MUI2.nsh"
!ifndef VERSION
  !define VERSION "1.0.0"
!endif
Name "燼潮戰記"
OutFile "..\build\EmberTide-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\EmberTide"
RequestExecutionLevel user
SetCompressor /SOLID lzma
!define MUI_ICON "../assets/ui/icon.ico"
!define MUI_UNICON "../assets/ui/icon.ico"
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\EmberTide.exe"
!define MUI_FINISHPAGE_RUN_TEXT "立刻開始遊戲"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "TradChinese"
!define UK "Software\Microsoft\Windows\CurrentVersion\Uninstall\EmberTide"

Section
  SetOutPath "$INSTDIR"
  File "..\build\windows\EmberTide.exe"
  File "../assets/ui/icon.ico"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$DESKTOP\燼潮戰記.lnk" "$INSTDIR\EmberTide.exe" "" "$INSTDIR\icon.ico"
  CreateShortcut "$SMPROGRAMS\燼潮戰記.lnk" "$INSTDIR\EmberTide.exe" "" "$INSTDIR\icon.ico"
  WriteRegStr HKCU "${UK}" "DisplayName" "燼潮戰記"
  WriteRegStr HKCU "${UK}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UK}" "DisplayIcon" "$INSTDIR\icon.ico"
  WriteRegStr HKCU "${UK}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegDWORD HKCU "${UK}" "NoModify" 1
  WriteRegDWORD HKCU "${UK}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  ; 只刪除安裝時放進來的檔案，遊戲存檔保留
  Delete "$INSTDIR\EmberTide.exe"
  Delete "$INSTDIR\icon.ico"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$DESKTOP\燼潮戰記.lnk"
  Delete "$SMPROGRAMS\燼潮戰記.lnk"
  DeleteRegKey HKCU "${UK}"
SectionEnd
