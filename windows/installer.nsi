Unicode true
!include "x64.nsh"
!include "LogicLib.nsh"
!include "MUI2.nsh"
!define PRODUCT "Draw to Life"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\DrawToLife"
Name "${PRODUCT}"
OutFile "..\build\Draw-to-Life-Windows-x64-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Draw to Life"
RequestExecutionLevel user
SetCompressor /SOLID lzma
Icon "star.ico"
UninstallIcon "star.ico"
!define MUI_ICON "star.ico"
!define MUI_UNICON "star.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\DrawToLife.exe"
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

!macro CheckClosed
  System::Call 'kernel32::OpenMutex(i 0x100000, i 0, t "Local\DrawToLifeStudio01") p.r0'
  ${If} $0 != 0
    System::Call 'kernel32::CloseHandle(p r0)'
    MessageBox MB_OK "Please save your drawing and close Draw to Life first."
    Abort
  ${EndIf}
!macroend
Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_OK "Draw to Life requires 64-bit Windows."
    Abort
  ${EndIf}
  !insertmacro CheckClosed
FunctionEnd
Function un.onInit
  !insertmacro CheckClosed
FunctionEnd
Section
  SetOutPath "$INSTDIR"
  File /r "..\build\win64\*"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$DESKTOP\Draw to Life.lnk" "$INSTDIR\DrawToLife.exe"
  CreateShortcut "$SMPROGRAMS\Draw to Life.lnk" "$INSTDIR\DrawToLife.exe"
  WriteRegStr HKCU "${KEY}" "DisplayName" "${PRODUCT}"
  WriteRegStr HKCU "${KEY}" "DisplayVersion" "1.0.0"
  WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\DrawToLife.exe"
  WriteRegStr HKCU "${KEY}" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
SectionEnd
Section Uninstall
  Delete "$DESKTOP\Draw to Life.lnk"
  Delete "$SMPROGRAMS\Draw to Life.lnk"
  Delete "$INSTDIR\DrawToLife.exe"
  Delete "$INSTDIR\Microsoft.Web.WebView2.Core.dll"
  Delete "$INSTDIR\Microsoft.Web.WebView2.WinForms.dll"
  Delete "$INSTDIR\WebView2Loader.dll"
  Delete "$INSTDIR\WebView2-LICENSE.txt"
  Delete "$INSTDIR\WebView2-NOTICE.txt"
  Delete "$INSTDIR\LICENSE.txt"
  Delete "$INSTDIR\studio\*.js"
  Delete "$INSTDIR\studio\*.css"
  Delete "$INSTDIR\studio\index.html"
  RMDir "$INSTDIR\studio"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${KEY}"
SectionEnd
