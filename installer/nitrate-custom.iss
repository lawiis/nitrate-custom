; Nitrate Custom — per-user Windows installer for this fork's builds.
; Built by:
;   ISCC /DStage=<dir with nitrate.exe + libmpv-2.dll + notices> `
;        /DVersion=1.0.0 installer\nitrate-custom.iss
;
; Deliberately separate from the official Nitrate install (installer\nitrate.nsi):
; different install directory, uninstall key, Start Menu group and app id, so
; both can coexist. The compiled binary itself stays branded "nitrate"; only
; this package is named "Nitrate Custom". Config/data live in
; %APPDATA%\nitrate-custom because the fork build sets NITRATE_APP_DIR.

#define MyAppName "Nitrate Custom"
#define MyAppPublisher "rennerdo30 (fork build)"
#define MyURL "https://github.com/lawiis/nitrate"

[Setup]
AppId={{7E1B4C9D-2F55-4B0E-9A31-9F4C2E6D8A11}
AppName={#MyAppName}
AppVersion={#Version}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyURL}
DefaultDirName={localappdata}\Programs\Nitrate Custom
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=..\dist
OutputBaseFilename=Nitrate-Custom-Setup-x64
SetupIconFile={#SourcePath}..\crates\nitrate-app\nitrate.ico
UninstallDisplayName={#MyAppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
LicenseFile={#Stage}\LICENSE.txt
VersionInfoVersion={#Version}
VersionInfoProductName={#MyAppName}
VersionInfoDescription={#MyAppName} Setup

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional icons:"; Flags: unchecked

[Files]
Source: "{#Stage}\nitrate.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\libmpv-2.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\THIRD-PARTY-NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\libmpv-NOTICE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\LGPL-2.1.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\nitrate.exe"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\nitrate.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\nitrate.exe"; Description: "Start {#MyAppName}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{localappdata}\nitrate-custom"
; Settings in %APPDATA%\nitrate-custom are intentionally kept (persistent volume).
