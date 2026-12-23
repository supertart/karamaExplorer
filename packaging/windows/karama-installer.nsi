Unicode true
!include "MUI2.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "Sections.nsh"
!include "x64.nsh"

!ifndef APP_EXE
  !error "APP_EXE is required"
!endif
!ifndef OUTPUT
  !error "OUTPUT is required"
!endif
!ifndef APP_ICON
  !error "APP_ICON is required"
!endif
!ifndef ROOT_DIR
  !error "ROOT_DIR is required"
!endif
!ifndef DISPLAY_VERSION
  !define DISPLAY_VERSION "0.9.2+karamaExplorer.2"
!endif
!ifndef NUMERIC_VERSION
  !define NUMERIC_VERSION "0.9.2.3"
!endif

Name "karamaExplorer"
OutFile "${OUTPUT}"
InstallDir "$PROGRAMFILES64\karamaExplorer"
InstallDirRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\karamaExplorer" "InstallLocation"
RequestExecutionLevel admin
SetCompressor /SOLID lzma
SetCompressorDictSize 32
VIProductVersion "${NUMERIC_VERSION}"
VIAddVersionKey /LANG=1033 "ProductName" "karamaExplorer"
VIAddVersionKey /LANG=1033 "FileDescription" "karamaExplorer Setup"
VIAddVersionKey /LANG=1033 "FileVersion" "${DISPLAY_VERSION}"
VIAddVersionKey /LANG=1033 "ProductVersion" "${DISPLAY_VERSION}"
VIAddVersionKey /LANG=1033 "LegalCopyright" "karamaExplorer contributors; Argus contributors"

!define MUI_ICON "${APP_ICON}"
!define MUI_UNICON "${APP_ICON}"
!define MUI_ABORTWARNING
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_FUNCTION StartApplication
!define MUI_FINISHPAGE_RUN_TEXT "Запустить karamaExplorer / Run karamaExplorer"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${ROOT_DIR}\LICENSE"
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH
!insertmacro MUI_LANGUAGE "Russian"
!insertmacro MUI_LANGUAGE "English"

Var TestMode
Var InstallKey
Var MenuFolder

!macro SetIdentity
  StrCpy $InstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\karamaExplorer"
  StrCpy $MenuFolder "karamaExplorer"
  ${If} $TestMode == 1
    StrCpy $InstallKey "Software\Microsoft\Windows\CurrentVersion\Uninstall\karamaExplorerInstallerTest"
    StrCpy $MenuFolder "karamaExplorer Installer Test"
  ${EndIf}
!macroend

!macro RunMaintenance ARGUMENT
  ClearErrors
  ExecWait '"$INSTDIR\karamaExplorer.exe" ${ARGUMENT}' $0
  ${If} ${Errors}
  ${OrIf} $0 != 0
    MessageBox MB_OK|MB_ICONSTOP "Не удалось завершить обслуживание karamaExplorer. Файлы программы сохранены. Повторите операцию. / karamaExplorer maintenance failed. Application files were kept; please retry." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
!macroend

Section "karamaExplorer (обязательно / required)" SEC_MAIN
  SectionIn RO
  SetOutPath "$INSTDIR"
  SetOverwrite try
  ClearErrors
  File /oname=karamaExplorer.exe "${APP_EXE}"
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "Закройте karamaExplorer и повторите установку. / Close karamaExplorer and retry installation." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  File /oname=LICENSE.txt "${ROOT_DIR}\LICENSE"
  File /oname=THIRD-PARTY-NOTICES.txt "${ROOT_DIR}\THIRD-PARTY-NOTICES.txt"
  File /oname=NSIS-COPYING.txt "${NSISDIR}\COPYING"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  WriteINIStr "$INSTDIR\installation.ini" "Installation" "Product" "dev.karama.explorer"
  WriteINIStr "$INSTDIR\installation.ini" "Installation" "TestMode" "$TestMode"

  ; Isolated installer validation uses the real file/registry/shortcut code,
  ; but never changes the owner's existing Task Manager integration.
  ${If} $TestMode != 1
    !insertmacro RunMaintenance "--argus-close-copies"
    !insertmacro RunMaintenance "--argus-admin-refresh"
    !insertmacro RunMaintenance "--argus-service-refresh"
    ExecWait '"$INSTDIR\karamaExplorer.exe" --argus-refresh-icons'
  ${EndIf}

  CreateDirectory "$SMPROGRAMS\$MenuFolder"
  CreateShortcut "$SMPROGRAMS\$MenuFolder\karamaExplorer.lnk" "$INSTDIR\karamaExplorer.exe"
  CreateShortcut "$SMPROGRAMS\$MenuFolder\Удалить karamaExplorer.lnk" "$INSTDIR\uninstall.exe"
  WriteRegStr HKLM "$InstallKey" "DisplayName" "$MenuFolder"
  WriteRegStr HKLM "$InstallKey" "DisplayVersion" "${DISPLAY_VERSION}"
  WriteRegStr HKLM "$InstallKey" "Publisher" "karamaExplorer contributors"
  WriteRegStr HKLM "$InstallKey" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "$InstallKey" "DisplayIcon" "$INSTDIR\karamaExplorer.exe,0"
  WriteRegStr HKLM "$InstallKey" "UninstallString" '$\"$INSTDIR\uninstall.exe$\"'
  WriteRegStr HKLM "$InstallKey" "QuietUninstallString" '$\"$INSTDIR\uninstall.exe$\" /S'
  WriteRegStr HKLM "$InstallKey" "URLInfoAbout" "https://github.com/supertart/karamaExplorer"
  WriteRegDWORD HKLM "$InstallKey" "NoModify" 1
  WriteRegDWORD HKLM "$InstallKey" "NoRepair" 1
SectionEnd

Section /o "Ярлык на рабочем столе / Desktop shortcut" SEC_DESKTOP
  CreateShortcut "$DESKTOP\$MenuFolder.lnk" "$INSTDIR\karamaExplorer.exe"
SectionEnd

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "Требуется 64-разрядная Windows. / 64-bit Windows is required." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  SetRegView 64
  SetShellVarContext all
  ReadRegStr $0 HKLM "SOFTWARE\Microsoft\Windows NT\CurrentVersion" "CurrentBuildNumber"
  IntCmp $0 19045 supported unsupported supported
unsupported:
  MessageBox MB_OK|MB_ICONSTOP "Требуется Windows 10 22H2 или Windows 11. / Windows 10 22H2 or Windows 11 is required." /SD IDOK
  SetErrorLevel 1
  Abort
supported:
  StrCpy $TestMode 0
  ${GetParameters} $R0
  ClearErrors
  ${GetOptions} $R0 "/ISOLATED_TEST" $R1
  ${IfNot} ${Errors}
    StrCpy $TestMode 1
  ${EndIf}
  !insertmacro SetIdentity
  ClearErrors
  ${GetOptions} $R0 "/DESKTOP" $R1
  ${IfNot} ${Errors}
    SectionSetFlags ${SEC_DESKTOP} ${SF_SELECTED}
  ${EndIf}
FunctionEnd

Function StartApplication
  ${If} $TestMode != 1
    Exec '"$INSTDIR\karamaExplorer.exe" --argus-launch-installed'
  ${EndIf}
FunctionEnd

Function un.onInit
  SetRegView 64
  SetShellVarContext all
  ReadINIStr $0 "$INSTDIR\installation.ini" "Installation" "Product"
  ${If} $0 != "dev.karama.explorer"
    MessageBox MB_OK|MB_ICONSTOP "Метаданные установки недоступны. Переустановите программу перед удалением. / Installation metadata is unavailable; reinstall before uninstalling." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  ReadINIStr $TestMode "$INSTDIR\installation.ini" "Installation" "TestMode"
  ${If} $TestMode != "0"
  ${AndIf} $TestMode != "1"
    SetErrorLevel 1
    Abort
  ${EndIf}
  !insertmacro SetIdentity
FunctionEnd

Section "Uninstall"
  ${If} $TestMode != 1
    !insertmacro RunMaintenance "--argus-close-copies"
    !insertmacro RunMaintenance "--argus-taskmgr-uninstall"
    !insertmacro RunMaintenance "--argus-admin-remove"
    !insertmacro RunMaintenance "--argus-service-remove"
    DeleteRegValue HKCU "Software\Microsoft\Windows\CurrentVersion\Run" "karamaExplorer"
  ${EndIf}
  ClearErrors
  Delete "$INSTDIR\karamaExplorer.exe"
  ${If} ${Errors}
    MessageBox MB_OK|MB_ICONSTOP "Закройте karamaExplorer и повторите удаление. / Close karamaExplorer and retry uninstalling." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  Delete "$INSTDIR\LICENSE.txt"
  Delete "$INSTDIR\THIRD-PARTY-NOTICES.txt"
  Delete "$INSTDIR\NSIS-COPYING.txt"
  Delete "$INSTDIR\installation.ini"
  Delete "$INSTDIR\uninstall.exe"
  Delete "$SMPROGRAMS\$MenuFolder\karamaExplorer.lnk"
  Delete "$SMPROGRAMS\$MenuFolder\Удалить karamaExplorer.lnk"
  RMDir "$SMPROGRAMS\$MenuFolder"
  Delete "$DESKTOP\$MenuFolder.lnk"
  DeleteRegKey HKLM "$InstallKey"
  ; Never recursively remove the chosen directory or user profiles/history.
  RMDir "$INSTDIR"
SectionEnd
