; Nitrate Custom — per-user Windows installer for this fork's builds.
; Built by:
;   ISCC /DStage=<dir with nitrate.exe + libmpv-2.dll + notices> `
;        /DVersion=1.0.0 installer\nitrate-custom.iss
;
; Deliberately separate from the official Nitrate install (installer/nitrate.nsi):
; different install directory, uninstall key, Start Menu group, app id and
; ProgID namespace, so both can coexist and neither touches the other's
; registrations. The installed executable is named NitrateCustom.exe so its
; Windows registrations are unique; the binary itself stays branded "nitrate".
; Config/data live in %APPDATA%\nitrate-custom because the fork build sets
; NITRATE_APP_DIR.
;
; Default-app integration: the installer registers ProgIDs, "Open with"
; entries and Capabilities under HKCU only. It never writes UserChoice and
; never changes anyone's current default — Windows Settings does that when
; the user asks for it.
;
; Why the registration lives in [Code] instead of the [Registry] section:
; on the build machine, Inno Setup 7.1.1's [Registry] section creates the
; keys but silently drops every value write (minimal repro: a two-line
; stock script). RegWriteStringValue in [Code] writes correctly and is the
; documented scripting API, so install and uninstall both use it.

#define MyAppName "Nitrate Custom"
#define MyAppPublisher "rennerdo30 (fork build)"
#define MyURL "https://github.com/lawiis/nitrate"
#define MyAppExe "NitrateCustom.exe"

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
Name: "choosedefault"; Description: "&Choose Nitrate Custom as the default video player (opens Windows Settings; nothing is changed automatically)"; GroupDescription: "Default apps:"; Flags: unchecked

[Files]
Source: "{#Stage}\nitrate.exe"; DestName: "{#MyAppExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\libmpv-2.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\THIRD-PARTY-NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\libmpv-NOTICE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Stage}\LGPL-2.1.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExe}"; Description: "Start {#MyAppName}"; Flags: nowait postinstall skipifsilent
; Legitimate user-driven flow: opens the official settings page, changes nothing.
Filename: "ms-settings:defaultapps"; Description: "Open Windows Default Apps settings"; Flags: shellexec postinstall nowait skipifsilent; Tasks: choosedefault

[Code]
{ All registry work is HKCU-only per-user registration so Windows can offer
  Nitrate Custom in Default Apps and "Open with". Nothing here writes
  UserChoice or changes an existing default. }
const
  MyAppExeName = 'NitrateCustom.exe';
  AppDisplayName = 'Nitrate Custom';
  CapsKey = 'Software\Nitrate Custom\Capabilities';
  AppRegKey = 'Software\Nitrate Custom';
  ExtCSV = 'mp4,mkv,avi,mov,wmv,webm,flv,m4v,mpeg,mpg,ts,m2ts,mts,ogv,3gp';

procedure NotifyShell(wEventID: Integer; uFlags: Cardinal; dwItem1: Integer; dwItem2: Integer);
  external 'SHChangeNotify@shell32.dll stdcall';

procedure RegisterAssociations;
var
  Rest, Ext, Exe, Cmd, ProgId: String;
  P: Integer;
begin
  Exe := ExpandConstant('{app}\' + MyAppExeName);
  Cmd := '"' + Exe + '" "%1"';

  { Application identity: powers the "Open with" list entry. }
  RegWriteStringValue(HKEY_CURRENT_USER,
    'Software\Classes\Applications\' + MyAppExeName, 'FriendlyAppName',
    AppDisplayName);
  RegWriteStringValue(HKEY_CURRENT_USER,
    'Software\Classes\Applications\' + MyAppExeName + '\shell\open\command',
    '', Cmd);

  { Capabilities block read by Settings > Apps > Default apps. }
  RegWriteStringValue(HKEY_CURRENT_USER, CapsKey, 'ApplicationName',
    AppDisplayName);
  RegWriteStringValue(HKEY_CURRENT_USER, CapsKey, 'ApplicationDescription',
    AppDisplayName + ' Video Player');
  RegWriteStringValue(HKEY_CURRENT_USER, CapsKey, 'ApplicationIcon',
    Exe + ',0');

  { Make the capabilities discoverable as a registered application. }
  RegWriteStringValue(HKEY_CURRENT_USER, 'Software\RegisteredApplications',
    AppDisplayName, CapsKey);

  { One unique ProgID per supported video extension. }
  Rest := ExtCSV;
  while Rest <> '' do
  begin
    P := Pos(',', Rest);
    if P = 0 then
    begin
      Ext := Rest;
      Rest := '';
    end
    else
    begin
      Ext := Copy(Rest, 1, P - 1);
      Rest := Copy(Rest, P + 1, MaxInt);
    end;
    ProgId := 'NitrateCustom.' + Ext;
    RegWriteStringValue(HKEY_CURRENT_USER, 'Software\Classes\' + ProgId, '',
      AppDisplayName + ' ' + Ext + ' video file');
    RegWriteStringValue(HKEY_CURRENT_USER,
      'Software\Classes\' + ProgId + '\DefaultIcon', '', Exe + ',0');
    RegWriteStringValue(HKEY_CURRENT_USER,
      'Software\Classes\' + ProgId + '\shell\open\command', '', Cmd);
    RegWriteStringValue(HKEY_CURRENT_USER,
      'Software\Classes\.' + Ext + '\OpenWithProgids', ProgId, '');
    RegWriteStringValue(HKEY_CURRENT_USER, CapsKey + '\FileAssociations',
      '.' + Ext, ProgId);
  end;

  { SHCNE_ASSOCCHANGED, SHCNF_IDLIST }
  NotifyShell($08000000, $0001, 0, 0);
end;

procedure UnregisterAssociations;
var
  Rest, Ext: String;
  P: Integer;
begin
  RegDeleteValue(HKEY_CURRENT_USER, 'Software\RegisteredApplications',
    AppDisplayName);
  RegDeleteKeyIncludingSubkeys(HKEY_CURRENT_USER, CapsKey);
  RegDeleteKeyIfEmpty(HKEY_CURRENT_USER, AppRegKey);
  Rest := ExtCSV;
  while Rest <> '' do
  begin
    P := Pos(',', Rest);
    if P = 0 then
    begin
      Ext := Rest;
      Rest := '';
    end
    else
    begin
      Ext := Copy(Rest, 1, P - 1);
      Rest := Copy(Rest, P + 1, MaxInt);
    end;
    RegDeleteKeyIncludingSubkeys(HKEY_CURRENT_USER,
      'Software\Classes\NitrateCustom.' + Ext);
    { Only our own value in the shared extension key, never the key itself
      and never another app's entry. }
    RegDeleteValue(HKEY_CURRENT_USER,
      'Software\Classes\.' + Ext + '\OpenWithProgids',
      'NitrateCustom.' + Ext);
  end;
  RegDeleteKeyIncludingSubkeys(HKEY_CURRENT_USER,
    'Software\Classes\Applications\' + MyAppExeName);
  { SHCNE_ASSOCCHANGED, SHCNF_IDLIST }
  NotifyShell($08000000, $0001, 0, 0);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    RegisterAssociations;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
    UnregisterAssociations;
end;

[UninstallDelete]
Type: filesandordirs; Name: "{localappdata}\nitrate-custom"
; Settings in %APPDATA%\nitrate-custom are intentionally kept (persistent volume).
