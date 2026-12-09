; NSIS 3 script for the Dotnetumentation Windows installer (GUI + CLI in one folder). Driven by build-windows-installer.sh, which publishes the
; app for win-x64 into artifacts/stage-win/app, generates the uninstall file list and passes these defines:
;   VERSION (display version, e.g. 26.10.3), VERSION4 (26.10.3.0), STAGE, LICENSE_FILE, UNINSTALL_LIST,
;   ICON, OUTFILE (absolute paths).
Unicode true
ManifestDPIAware true
SetCompressor /SOLID lzma

!define APP_NAME "Dotnetumentation"
!define APP_ID "dotnetumentation"
!define APP_EXE "Dotnetumentation.App.exe" ; GUI: shortcuts, finish page, icon
!define CLI_EXE "dotnetumentation.exe"
!define PUBLISHER "David Kozma"
!define HOMEPAGE "https://github.com/k0zi/Dotnetumentation"
!define UNINST_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP_ID}"

; Per-user install by default: no UAC prompt, %LOCALAPPDATA%\Programs\<name>, HKCU.
; Uncomment for a machine-wide install into Program Files (needs admin rights).
;!define PER_MACHINE

!ifdef PER_MACHINE
  RequestExecutionLevel admin
  InstallDir "$PROGRAMFILES64\${APP_NAME}"
  !define REG_ROOT HKLM
!else
  RequestExecutionLevel user
  InstallDir "$LOCALAPPDATA\Programs\${APP_NAME}"
  !define REG_ROOT HKCU
!endif
InstallDirRegKey ${REG_ROOT} "${UNINST_KEY}" "InstallLocation"

Name "${APP_NAME}"
OutFile "${OUTFILE}"
BrandingText "${APP_NAME} ${VERSION}"

!include MUI2.nsh
!include LogicLib.nsh
!include FileFunc.nsh
!include x64.nsh
!include WinVer.nsh

; ── pages ──
!define MUI_ICON "${ICON}"
!define MUI_UNICON "${ICON}"
!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "${LICENSE_FILE}"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\${APP_EXE}"
; The "show readme" checkbox doubles as the optional desktop shortcut.
!define MUI_FINISHPAGE_SHOWREADME ""
!define MUI_FINISHPAGE_SHOWREADME_NOTCHECKED
!define MUI_FINISHPAGE_SHOWREADME_TEXT "$(DesktopShortcut)"
!define MUI_FINISHPAGE_SHOWREADME_FUNCTION CreateDesktopShortcut
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

; ── language: the app is English only ──
!insertmacro MUI_LANGUAGE "English"

LangString DesktopShortcut ${LANG_ENGLISH} "Create a desktop shortcut"
LangString AppRunning ${LANG_ENGLISH} "${APP_NAME} is running. Close it, then click Retry."
LangString Unsupported ${LANG_ENGLISH} "${APP_NAME} needs 64-bit Windows 10 or later."

VIProductVersion "${VERSION4}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductName" "${APP_NAME}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "FileDescription" "${APP_NAME} Setup"
VIAddVersionKey /LANG=${LANG_ENGLISH} "CompanyName" "${PUBLISHER}"
VIAddVersionKey /LANG=${LANG_ENGLISH} "LegalCopyright" "${PUBLISHER}"

; A running exe can't be opened for writing: ask the user to close the app instead of failing on locked files.
!macro EnsureNotRunning DIR
  !insertmacro EnsureExeNotRunning "${DIR}" "${APP_EXE}"
  !insertmacro EnsureExeNotRunning "${DIR}" "${CLI_EXE}"
!macroend

!macro EnsureExeNotRunning DIR EXE
  ${If} ${FileExists} "${DIR}\${EXE}"
    ${Do}
      ClearErrors
      FileOpen $1 "${DIR}\${EXE}" a
      ${IfNot} ${Errors}
        FileClose $1
        ${Break}
      ${EndIf}
      ${If} ${Cmd} `MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "$(AppRunning)" /SD IDCANCEL IDCANCEL`
        Abort
      ${EndIf}
    ${Loop}
  ${EndIf}
!macroend

Function .onInit
  ${IfNot} ${RunningX64}
  ${OrIfNot} ${AtLeastWin10}
    MessageBox MB_ICONSTOP "$(Unsupported)" /SD IDOK
    Abort
  ${EndIf}
  SetRegView 64
  !ifdef PER_MACHINE
    SetShellVarContext all
  !endif
FunctionEnd

; The CLI is used from a terminal: its folder goes on the user's PATH (HKCU\Environment, also for PER_MACHINE).
; PowerShell edits the value as a list (no NSIS string length limit, no duplicates, keeps REG_EXPAND_SZ); the
; folder is passed in an environment variable, so user-picked paths need no quoting. Failures (no PowerShell) are ignored.
!define PS_PATH_EDIT "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command $\"$$k = 'HKCU:\Environment'; $$d = $$env:DNU_DIR.TrimEnd('\'); $$p = (Get-Item $$k).GetValue('Path', '', 'DoNotExpandEnvironmentNames'); $$parts = @($$p -split ';' | Where-Object { $$_ -and $$_.TrimEnd('\') -ne $$d }); if ($$env:DNU_ADD -eq '1') { $$parts += $$d }; Set-ItemProperty $$k -Name Path -Type ExpandString -Value ($$parts -join ';')$\""

!macro EditUserPath DIR ADD
  System::Call 'Kernel32::SetEnvironmentVariable(t "DNU_DIR", t "${DIR}")'
  System::Call 'Kernel32::SetEnvironmentVariable(t "DNU_ADD", t "${ADD}")'
  nsExec::Exec `${PS_PATH_EDIT}`
  Pop $R9
  SendMessage ${HWND_BROADCAST} ${WM_SETTINGCHANGE} 0 "STR:Environment" /TIMEOUT=5000
!macroend

Function CreateDesktopShortcut
  CreateShortcut "$DESKTOP\${APP_NAME}.lnk" "$INSTDIR\${APP_EXE}"
FunctionEnd

Section "Install"
  ; Upgrade: the previous uninstaller removes exactly its own files (/UPGRADE keeps shortcuts and registry).
  ReadRegStr $0 ${REG_ROOT} "${UNINST_KEY}" "InstallLocation"
  ${If} $0 != ""
  ${AndIf} ${FileExists} "$0\uninstall.exe"
    !insertmacro EnsureNotRunning "$0"
    ExecWait '"$0\uninstall.exe" /S /UPGRADE _?=$0'
    ${If} $0 != $INSTDIR
      !insertmacro EditUserPath "$0" 0 ; reinstalled into another folder
    ${EndIf}
  ${EndIf}
  !insertmacro EnsureNotRunning "$INSTDIR"

  SetOutPath "$INSTDIR"
  File /r "${STAGE}/*"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  CreateShortcut "$SMPROGRAMS\${APP_NAME}.lnk" "$INSTDIR\${APP_EXE}"
  !insertmacro EditUserPath "$INSTDIR" 1

  WriteRegStr ${REG_ROOT} "${UNINST_KEY}" "DisplayName" "${APP_NAME}"
  WriteRegStr ${REG_ROOT} "${UNINST_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr ${REG_ROOT} "${UNINST_KEY}" "DisplayIcon" "$INSTDIR\${APP_EXE}"
  WriteRegStr ${REG_ROOT} "${UNINST_KEY}" "Publisher" "${PUBLISHER}"
  WriteRegStr ${REG_ROOT} "${UNINST_KEY}" "URLInfoAbout" "${HOMEPAGE}"
  WriteRegStr ${REG_ROOT} "${UNINST_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr ${REG_ROOT} "${UNINST_KEY}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr ${REG_ROOT} "${UNINST_KEY}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegDWORD ${REG_ROOT} "${UNINST_KEY}" "NoModify" 1
  WriteRegDWORD ${REG_ROOT} "${UNINST_KEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD ${REG_ROOT} "${UNINST_KEY}" "EstimatedSize" "$0"
SectionEnd

Function un.onInit
  SetRegView 64
  !ifdef PER_MACHINE
    SetShellVarContext all
  !endif
FunctionEnd

Section "Uninstall"
  !insertmacro EnsureNotRunning "$INSTDIR"
  ; Generated by build-windows-installer.sh: a Delete per installed file and an RMDir per directory, deepest
  ; first, so a user-picked install dir with other content in it is never wiped.
  !include "${UNINSTALL_LIST}"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"

  ${GetParameters} $0
  ClearErrors
  ${GetOptions} $0 "/UPGRADE" $1
  ${If} ${Errors}
    Delete "$SMPROGRAMS\${APP_NAME}.lnk"
    Delete "$DESKTOP\${APP_NAME}.lnk"
    DeleteRegKey ${REG_ROOT} "${UNINST_KEY}"
    !insertmacro EditUserPath "$INSTDIR" 0
  ${EndIf}
SectionEnd
