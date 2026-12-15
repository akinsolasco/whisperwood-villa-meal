[Setup]
AppId={{D7A5A2E0-4A6A-4B4E-9B1C-4CB40564CFB0}
AppName=Enhanced Living Whisperwood Online Demo
AppVersion=0.1.10
AppPublisher=Enhanced Living
DefaultDirName={localappdata}\Programs\Enhanced Living Whisperwood Online Demo
DefaultGroupName=Enhanced Living Whisperwood Online Demo
OutputDir=dist_installer
OutputBaseFilename=WhisperwoodOnlineDemoSetup
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
UsePreviousAppDir=no
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=assets\enhanced_living_whisperwood_icon.ico
UninstallDisplayIcon={app}\WhisperwoodOnlineDemo.exe

[Files]
Source: "dist\WhisperwoodOnlineDemo\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion
Source: "scripts\post_update_launcher.bat"; DestDir: "{app}"; Flags: ignoreversion

[InstallDelete]
Type: files; Name: "{autodesktop}\Whisperwood Online Demo.lnk"
Type: files; Name: "{userdesktop}\Whisperwood Online Demo.lnk"
Type: filesandordirs; Name: "{userprograms}\Enhanced Living Whisperwood Online Demo"

[Icons]
Name: "{group}\Enhanced Living Whisperwood Online Demo"; Filename: "{app}\WhisperwoodOnlineDemo.exe"; IconFilename: "{app}\WhisperwoodOnlineDemo.exe"
Name: "{userdesktop}\Enhanced Living Whisperwood Online Demo"; Filename: "{app}\WhisperwoodOnlineDemo.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked

[Run]
Filename: "{app}\post_update_launcher.bat"; Flags: runhidden nowait; Check: IsSilentInstall
Filename: "{app}\WhisperwoodOnlineDemo.exe"; Description: "Launch Enhanced Living Whisperwood Online Demo"; Flags: nowait postinstall skipifsilent

[Code]
function IsSilentInstall: Boolean;
begin
  Result := WizardSilent();
end;
