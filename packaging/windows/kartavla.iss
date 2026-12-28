; The Windows installer, built with Inno Setup 6 by the GitHub workflow:
;   iscc /DAppVersion=0.1.0 packaging\windows\kartavla.iss
; after `cargo build --release`. It installs for the current user only (no
; administrator rights needed), adds a Start menu entry and makes .kartavla
; files open in Kartavla.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
; Keep this id: Windows uses it to recognise updates of the same app.
AppId={{842B66A6-B6BA-4D92-8448-4FADD8918759}
AppName=Kartavla
AppVersion={#AppVersion}
AppPublisher=Kartavla
AppPublisherURL=https://github.com/HallonT/kartavla
DefaultDirName={autopf}\Kartavla
DefaultGroupName=Kartavla
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
ChangesAssociations=yes
SetupIconFile=kartavla.ico
UninstallDisplayIcon={app}\Kartavla.exe
OutputDir=..\..\dist
OutputBaseFilename=Kartavla-Setup-{#AppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

; Up to 0.2.1 the app was called ArtMapper. An update installs over it, in
; the folder it already has, so what carried the old name is removed.
[InstallDelete]
Type: files; Name: "{app}\ArtMapper.exe"
Type: files; Name: "{autoprograms}\ArtMapper.lnk"
Type: files; Name: "{autodesktop}\ArtMapper.lnk"

[Files]
Source: "..\..\target\release\kartavla.exe"; DestDir: "{app}"; DestName: "Kartavla.exe"; Flags: ignoreversion
Source: "..\..\LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Kartavla"; Filename: "{app}\Kartavla.exe"
Name: "{autodesktop}\Kartavla"; Filename: "{app}\Kartavla.exe"; Tasks: desktopicon

[Registry]
; .kartavla project files, and .artmap ones from when the app was called
; ArtMapper, open in Kartavla. HKA is the current user's
; registry for a per-user install.
Root: HKA; Subkey: "Software\Classes\.kartavla"; ValueType: string; ValueName: ""; ValueData: "Kartavla.Project"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.kartavla\OpenWithProgids"; ValueType: string; ValueName: "Kartavla.Project"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.artmap"; ValueType: string; ValueName: ""; ValueData: "Kartavla.Project"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\.artmap\OpenWithProgids"; ValueType: string; ValueName: "Kartavla.Project"; ValueData: ""; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\Kartavla.Project"; ValueType: string; ValueName: ""; ValueData: "Kartavla project"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\Kartavla.Project\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Kartavla.exe,0"
Root: HKA; Subkey: "Software\Classes\Kartavla.Project\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\Kartavla.exe"" ""%1"""
; Left by ArtMapper (up to 0.2.1).
Root: HKA; Subkey: "Software\Classes\ArtMapper.Project"; ValueType: none; Flags: deletekey
Root: HKA; Subkey: "Software\Classes\.artmap\OpenWithProgids"; ValueType: none; ValueName: "ArtMapper.Project"; Flags: deletevalue

[Run]
Filename: "{app}\Kartavla.exe"; Description: "{cm:LaunchProgram,Kartavla}"; Flags: nowait postinstall skipifsilent
