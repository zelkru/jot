; Installs jot for the current user, without administrator rights.
; Build it with scripts/package.sh. NAME can be changed to test it next to a real install.

!ifndef NAME
  !define NAME "jot"
!endif
!define UNINSTALL "Software\Microsoft\Windows\CurrentVersion\Uninstall\${NAME}"

Unicode true
SetCompressor /SOLID lzma
!include MUI2.nsh
!include LogicLib.nsh
!include WordFunc.nsh

Name "${NAME}"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\${NAME}"
RequestExecutionLevel user
BrandingText "jot ${VERSION}"
SpaceTexts none
ShowInstDetails nevershow
ShowUninstDetails nevershow

VIProductVersion "${VERSION}.0"
VIAddVersionKey ProductName "jot"
VIAddVersionKey FileDescription "jot setup"
VIAddVersionKey FileVersion "${VERSION}"
VIAddVersionKey ProductVersion "${VERSION}"
VIAddVersionKey LegalCopyright "MIT licensed"

; The version already installed, if any, and what the pages say because of it.
Var Installed
Var Title
Var Intro
Var Button
Var Done

!define MUI_ICON "jot.ico"
!define MUI_UNICON "jot.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "installer.bmp"
!define MUI_WELCOMEPAGE_TITLE "$Title"
!define MUI_WELCOMEPAGE_TEXT "$Intro"
!define MUI_PAGE_CUSTOMFUNCTION_SHOW NameButton
!define MUI_FINISHPAGE_TITLE "$Done"
!define MUI_FINISHPAGE_TEXT "$(READY)"
!define MUI_FINISHPAGE_RUN "$INSTDIR\jot.exe"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
; The first one is used when Windows is in any other language.
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Spanish"

LangString NEW_INTRO ${LANG_ENGLISH} "A tiny notepad for Windows.$\r$\n$\r$\nThis installs jot just for you. No administrator rights needed."
LangString NEW_INTRO ${LANG_SPANISH} "Un bloc de notas diminuto para Windows.$\r$\n$\r$\nEsto instala jot solo para ti. No hacen falta permisos de administrador."
LangString NEW_BUTTON ${LANG_ENGLISH} "Install"
LangString NEW_BUTTON ${LANG_SPANISH} "Instalar"
LangString NEW_DONE ${LANG_ENGLISH} "jot is installed"
LangString NEW_DONE ${LANG_SPANISH} "jot está instalado"
LangString KEEPS ${LANG_ENGLISH} "It keeps your settings. If jot is open, it closes first and asks about any unsaved changes."
LangString KEEPS ${LANG_SPANISH} "Conserva tu configuración. Si jot está abierto, primero se cierra y te pregunta por los cambios sin guardar."
LangString UPDATE_INTRO ${LANG_ENGLISH} "You have jot $Installed. This updates it to ${VERSION}."
LangString UPDATE_INTRO ${LANG_SPANISH} "Tienes jot $Installed. Esto lo actualiza a la ${VERSION}."
LangString UPDATE_BUTTON ${LANG_ENGLISH} "Update"
LangString UPDATE_BUTTON ${LANG_SPANISH} "Actualizar"
LangString UPDATE_DONE ${LANG_ENGLISH} "jot is updated"
LangString UPDATE_DONE ${LANG_SPANISH} "jot está actualizado"
LangString AGAIN_INTRO ${LANG_ENGLISH} "jot ${VERSION} is already installed. This installs it again."
LangString AGAIN_INTRO ${LANG_SPANISH} "jot ${VERSION} ya está instalado. Esto lo instala de nuevo."
LangString OLDER_INTRO ${LANG_ENGLISH} "You have jot $Installed, which is newer. This goes back to ${VERSION}."
LangString OLDER_INTRO ${LANG_SPANISH} "Tienes jot $Installed, que es más nuevo. Esto vuelve a la ${VERSION}."
LangString READY ${LANG_ENGLISH} "Find it in the Start menu. Press F1 in jot to see every shortcut, your version and a link to check for updates."
LangString READY ${LANG_SPANISH} "Está en el menú Inicio. Presiona F1 en jot para ver los atajos, tu versión y un enlace para buscar actualizaciones."
LangString STILL_OPEN ${LANG_ENGLISH} "jot is still open, so nothing was changed. Save your notes, then try again."
LangString STILL_OPEN ${LANG_SPANISH} "jot sigue abierto, así que no se cambió nada. Guarda tus notas y vuelve a intentarlo."

; Closes the jot that runs from the install folder, with the jot in EXE, and stops if it stays open.
!macro CloseJot EXE
  ${Do}
    ClearErrors
    ExecWait '"${EXE}" --quit "$INSTDIR\jot.exe"' $0
    ${If} ${Errors}
      StrCpy $0 1
    ${EndIf}
    ${If} $0 == 0
      ${ExitDo}
    ${EndIf}
    ${If} ${Cmd} `MessageBox MB_ICONEXCLAMATION|MB_RETRYCANCEL "$(STILL_OPEN)" /SD IDCANCEL IDCANCEL`
      SetErrorLevel 2
      Abort
    ${EndIf}
  ${Loop}
!macroend

Section "jot"
  ; Versions up to 0.3.1 cannot close themselves, so the new one does it.
  InitPluginsDir
  File "/oname=$PLUGINSDIR\jot.exe" "${EXE}"
  !insertmacro CloseJot "$PLUGINSDIR\jot.exe"

  ; The old exe goes away only once the new one is fully written next to it.
  SetOutPath "$INSTDIR"
  File "/oname=jot.exe.new" "${EXE}"
  ClearErrors
  Delete "$INSTDIR\jot.exe"
  ${If} ${Errors}
    Delete "$INSTDIR\jot.exe.new"
    SetErrorLevel 2
    MessageBox MB_ICONSTOP "$(STILL_OPEN)" /SD IDOK
    Abort
  ${EndIf}
  Rename "$INSTDIR\jot.exe.new" "$INSTDIR\jot.exe"
  WriteUninstaller "$INSTDIR\uninstall.exe"
  CreateShortcut "$SMPROGRAMS\${NAME}.lnk" "$INSTDIR\jot.exe"

  WriteRegStr HKCU "${UNINSTALL}" "DisplayName" "${NAME}"
  WriteRegStr HKCU "${UNINSTALL}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL}" "DisplayIcon" "$INSTDIR\jot.exe"
  WriteRegStr HKCU "${UNINSTALL}" "Publisher" "zelkru"
  WriteRegStr HKCU "${UNINSTALL}" "URLInfoAbout" "https://jot.euxora.net"
  WriteRegStr HKCU "${UNINSTALL}" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "${UNINSTALL}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINSTALL}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL}" "NoRepair" 1
  ; The section holds the exe twice, and only one stays.
  SectionGetSize 0 $0
  IntOp $0 $0 / 2
  WriteRegDWORD HKCU "${UNINSTALL}" "EstimatedSize" $0
SectionEnd

; The exe itself tells its version, so a copy from scripts/install.ps1 counts too.
Function .onInit
  StrCpy $Title "jot ${VERSION}"
  StrCpy $Intro "$(NEW_INTRO)"
  StrCpy $Button "$(NEW_BUTTON)"
  StrCpy $Done "$(NEW_DONE)"
  ${IfNot} ${FileExists} "$INSTDIR\jot.exe"
    Return
  ${EndIf}

  GetDLLVersion "$INSTDIR\jot.exe" $0 $1
  IntOp $2 $0 >> 16
  IntOp $3 $0 & 0xFFFF
  IntOp $4 $1 >> 16
  StrCpy $Installed "$2.$3.$4"
  ${VersionCompare} "$Installed" "${VERSION}" $0
  ${If} $0 == 0
    StrCpy $Intro "$(AGAIN_INTRO)"
  ${ElseIf} $0 == 1
    StrCpy $Intro "$(OLDER_INTRO)"
  ${Else}
    StrCpy $Intro "$(UPDATE_INTRO)"
    StrCpy $Button "$(UPDATE_BUTTON)"
    StrCpy $Done "$(UPDATE_DONE)"
  ${EndIf}
  StrCpy $Intro "$Intro$\r$\n$\r$\n$(KEEPS)"
FunctionEnd

Function NameButton
  GetDlgItem $0 $HWNDPARENT 1
  SendMessage $0 ${WM_SETTEXT} 0 "STR:$Button"
FunctionEnd

; Removes everything except the settings in ~\.config\jot.
Section "Uninstall"
  ${If} ${FileExists} "$INSTDIR\jot.exe"
    !insertmacro CloseJot "$INSTDIR\jot.exe"
  ${EndIf}
  Delete "$INSTDIR\jot.exe"
  Delete "$INSTDIR\uninstall.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\${NAME}.lnk"
  DeleteRegKey HKCU "${UNINSTALL}"
SectionEnd
