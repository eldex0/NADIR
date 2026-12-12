Unicode true
RequestExecutionLevel user
!include "LogicLib.nsh"
!include "FileFunc.nsh"
!include "x64.nsh"
!ifndef VERSION
  !define VERSION "1.5.0"
!endif
!define APPKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\NADIR-eldex0"
Name "NADIR"
Caption "NADIR   /   ${VERSION}"
Icon "mark.ico"
UninstallIcon "mark.ico"
OutFile "${BIN}\NADIR-Setup-${VERSION}.exe"
InstallDir "$LOCALAPPDATA\Programs\NADIR"
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "NADIR"
VIAddVersionKey "FileDescription" "NADIR Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "NADIR / eldex0"
SetCompressor /SOLID lzma
SetCompressorDictSize 32
XPStyle on
AutoCloseWindow true
ShowInstDetails nevershow
ShowUninstDetails nevershow
BrandingText "NADIR    /    WINDOWS x64"
Page instfiles
UninstPage instfiles
Var LangCode
Var DesktopLink
Var Interactive

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "NADIR / Windows x64"
    Abort
  ${EndIf}
  SetShellVarContext current
  StrCpy $LangCode "fr"
  StrCpy $Interactive 0
  StrCpy $DesktopLink 0
  IfSilent done
  InitPluginsDir
  File /oname=$PLUGINSDIR\Wizard.exe Wizard.exe
  ExecWait '"$PLUGINSDIR\Wizard.exe" install' $0
  ${If} $0 < 10
    Abort
  ${EndIf}
  ${If} $0 >= 110
    IntOp $0 $0 - 100
    StrCpy $DesktopLink 1
  ${EndIf}
  IntOp $0 $0 - 10
  ${If} $0 > 20
    Abort
  ${EndIf}
  !include Languages.nsh
  StrCpy $Interactive 1
  done:
FunctionEnd

Section "NADIR"
  ReadRegStr $1 HKCU "${APPKEY}" "InstallLocation"
  ${If} $1 != ""
  ${AndIf} $1 != $INSTDIR
     Abort "NADIR is already installed in $1"
  ${EndIf}
  ${If} $1 == ""
  ${AndIf} ${FileExists} "$INSTDIR\*.*"
     Abort "Directory in use: $INSTDIR"
  ${EndIf}
  SetOutPath "$INSTDIR"
  File "${BIN}\NADIR.exe"
  File "${BIN}\Licences.txt"
  File "${BIN}\Lisez-moi.txt"
  FileOpen $2 "$INSTDIR\language.txt" w
  FileWrite $2 "$LangCode"
  FileClose $2
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKCU "${APPKEY}" "DisplayName" "NADIR"
  WriteRegStr HKCU "${APPKEY}" "Publisher" "eldex0"
  WriteRegStr HKCU "${APPKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${APPKEY}" "DisplayIcon" "$INSTDIR\NADIR.exe"
  WriteRegStr HKCU "${APPKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${APPKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${APPKEY}" "Language" "$LangCode"
  ${GetSize} "$INSTDIR" "/S=0K" $3 $4 $5
  WriteRegDWORD HKCU "${APPKEY}" "EstimatedSize" $3
  WriteRegDWORD HKCU "${APPKEY}" "NoRepair" 1
  WriteRegDWORD HKCU "${APPKEY}" "NoModify" 1
  ${IfNot} ${FileExists} "$SMPROGRAMS\NADIR.lnk"
    CreateShortcut "$SMPROGRAMS\NADIR.lnk" "$INSTDIR\NADIR.exe"
    WriteRegDWORD HKCU "${APPKEY}" "Start" 1
  ${EndIf}
  ${If} $DesktopLink == 1
  ${AndIfNot} ${FileExists} "$DESKTOP\NADIR.lnk"
    CreateShortcut "$DESKTOP\NADIR.lnk" "$INSTDIR\NADIR.exe"
    WriteRegDWORD HKCU "${APPKEY}" "Desktop" 1
  ${EndIf}
SectionEnd

Function .onInstSuccess
  ${If} $Interactive == 1
    HideWindow
    ExecWait '"$PLUGINSDIR\Wizard.exe" done $LangCode' $0
    ${If} $0 == 1
      Exec "$INSTDIR\NADIR.exe"
    ${EndIf}
  ${EndIf}
FunctionEnd

Function un.onInit
  SetShellVarContext current
  ReadRegStr $1 HKCU "${APPKEY}" "InstallLocation"
  ${If} $1 != $INSTDIR
    Abort
  ${EndIf}
  IfSilent done
  InitPluginsDir
  File /oname=$PLUGINSDIR\Wizard.exe Wizard.exe
  ReadRegStr $LangCode HKCU "${APPKEY}" "Language"
  ExecWait '"$PLUGINSDIR\Wizard.exe" remove $LangCode' $0
  ${If} $0 != 1
    Abort
  ${EndIf}
  done:
FunctionEnd
Section "Uninstall"
  ClearErrors
  Delete "$INSTDIR\NADIR.exe"
  IfErrors 0 +2
  Abort "Close NADIR and try again."
  Delete "$INSTDIR\Licences.txt"
  Delete "$INSTDIR\Lisez-moi.txt"
  Delete "$INSTDIR\language.txt"
  ReadRegDWORD $1 HKCU "${APPKEY}" "Start"
  ${If} $1 == 1
    Delete "$SMPROGRAMS\NADIR.lnk"
  ${EndIf}
  ReadRegDWORD $1 HKCU "${APPKEY}" "Desktop"
  ${If} $1 == 1
    Delete "$DESKTOP\NADIR.lnk"
  ${EndIf}
  DeleteRegKey HKCU "${APPKEY}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
