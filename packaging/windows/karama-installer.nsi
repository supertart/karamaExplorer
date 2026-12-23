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
  !define DISPLAY_VERSION "0.9.2+karamaExplorer.3"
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
!define MUI_COMPONENTSPAGE_SMALLDESC
!define MUI_COMPONENTSPAGE_TEXT_TOP "$(PawnIOConsentHint)"
!define MUI_COMPONENTSPAGE_TEXT_DESCRIPTION_INFO "$(PawnIODescription)"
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

; Selecting this optional component is explicit permission to install the shared driver.
LangString PawnIOSection ${LANG_RUSSIAN} "PawnIO 2.2.0: датчики CPU и платы"
LangString PawnIOSection ${LANG_ENGLISH} "PawnIO 2.2.0: CPU and board sensors"
Section /o "$(PawnIOSection)" SEC_PAWNIO
  ${If} $TestMode == 1
    MessageBox MB_OK|MB_ICONSTOP "Isolated installer tests cannot install a system driver." /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
  ClearErrors
  ExecWait '"$INSTDIR\karamaExplorer.exe" --karama-pawnio-install --accept-pawnio' $0
  ${If} ${Errors}
    StrCpy $0 1
  ${EndIf}
  ${If} $0 == 3010
  ${OrIf} $0 == 1641
    SetRebootFlag true
  ${ElseIf} $0 != 0
    StrCpy $2 "$(PawnIOGenericError)"
    ${If} $0 == 536871171
      StrCpy $2 "$(PawnIOSignatureError)"
    ${ElseIf} $0 == 536871177
      StrCpy $2 "$(PawnIOLegacyError)"
    ${ElseIf} $0 == 536871186
      StrCpy $2 "$(PawnIOForeignError)"
    ${EndIf}
    IntFmt $1 "0x%08X" $0
    MessageBox MB_OK|MB_ICONSTOP "$2$\r$\n$\r$\nPawnIO: $1. karamaExplorer: $INSTDIR" /SD IDOK
    SetErrorLevel 1
    Abort
  ${EndIf}
SectionEnd

LangString PawnIOConsentHint ${LANG_RUSSIAN} "Необязательный PawnIO нужен для температур CPU и аппаратных датчиков. Пакет встроен. Общий драйвер сохраняется при удалении программы. Без галочки он не устанавливается."
LangString PawnIOConsentHint ${LANG_ENGLISH} "Optional PawnIO provides CPU temperatures and hardware sensors. Its package is embedded. The shared driver is kept when the app is removed. Leaving its checkbox clear skips installation."
LangString PawnIODescription ${LANG_RUSSIAN} "Официальный подписанный пакет PawnIO 2.2.0 от namazso."
LangString PawnIODescription ${LANG_ENGLISH} "Official signed PawnIO 2.2.0 package by namazso."
LangString PawnIOGenericError ${LANG_RUSSIAN} "PawnIO не установлен. karamaExplorer сохранён и работает без датчиков ядра. Откройте Параметры → Разрешения и повторите настройку: программа покажет причину ошибки."
LangString PawnIOGenericError ${LANG_ENGLISH} "PawnIO setup failed. karamaExplorer remains installed and works without kernel sensors. Retry from Settings → Permissions to see the detailed reason."
LangString PawnIOSignatureError ${LANG_RUSSIAN} "Windows не подтвердила подпись или состояние отзыва сертификата PawnIO из локального кэша. Установка остановлена. Проверьте дату и доверенные сертификаты Windows; проверка не скачивает данные. karamaExplorer установлен без датчиков ядра."
LangString PawnIOSignatureError ${LANG_ENGLISH} "Windows could not verify the PawnIO signature or certificate revocation status from its local cache. Setup was stopped. Check the system date and trusted Windows certificates; this check does not retrieve data. karamaExplorer remains installed without kernel sensors."
LangString PawnIOLegacyError ${LANG_RUSSIAN} "Обнаружена прежняя установка PawnIO. Автоматическая миграция отключена, существующий драйвер сохранён. Проверьте, используют ли его другие программы, прежде чем удалять через приложения Windows. karamaExplorer установлен."
LangString PawnIOLegacyError ${LANG_ENGLISH} "An older PawnIO installation was found. Automatic migration is disabled and the existing driver was kept. Check whether other programs need it before removing it through Windows Apps. karamaExplorer remains installed."
LangString PawnIOForeignError ${LANG_RUSSIAN} "PawnIO зарегистрирован другой программой вне официальной папки. Установка не меняла этот драйвер. Проверьте его назначение перед изменением. karamaExplorer установлен."
LangString PawnIOForeignError ${LANG_ENGLISH} "Another program registered PawnIO outside the official directory. That driver was not changed. Check its purpose before modifying it. karamaExplorer remains installed."
!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SEC_PAWNIO} $(PawnIODescription)
!insertmacro MUI_FUNCTION_DESCRIPTION_END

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
  ClearErrors
  ${GetOptions} $R0 "/PAWNIO" $R1
  ${IfNot} ${Errors}
    ${If} $R1 == ""
      SectionSetFlags ${SEC_PAWNIO} ${SF_SELECTED}
    ${Else}
      MessageBox MB_OK|MB_ICONSTOP "Use exactly /PAWNIO to opt in. Values or suffixes are not accepted." /SD IDOK
      SetErrorLevel 87
      Abort
    ${EndIf}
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
    !insertmacro RunMaintenance "--argus-sensor-setup-remove"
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
