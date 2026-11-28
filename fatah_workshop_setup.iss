; language: Inno Setup, file: fatah_workshop_setup.iss, target: Windows x64 Flutter release build
; Build first:   flutter build windows --release
; Compile next:  "C:\Program Files\Inno Setup 7\ISCC.exe" fatah_workshop_setup.iss
; Output:        build\inno\Output\FatahWorkshop-<exe version>-setup-x64.exe
;
; The installer is per-user and writes only under %LOCALAPPDATA%\Programs.
; Application data remains in %USERPROFILE%\workshop databases and is never removed on uninstall.

#define MyAppName "Fatah Workshop"
#define MyAppExeName "fatah_workshop.exe"
#define MyAppPublisher "Fatah Workshop"
#define MyAppId "{{69489B12-2962-431D-9B1E-FF1AB3BBD3E5}"
#define ReleaseDir "build\windows\x64\runner\Release"
#define ExePath ReleaseDir + "\" + MyAppExeName
#define SetupIcon "windows\runner\resources\app_icon.ico"

#if !FileExists(ExePath)
  #error "Release build not found. Run: flutter build windows --release"
#endif

#define FileVersion GetVersionNumbersString(ExePath)

#if FileVersion == ""
  #error "Release executable has no version resource. Rebuild with flutter build windows --release"
#endif

#define AppVersion Copy(FileVersion, 1, RPos(".", FileVersion) - 1)

[Setup]
AppId={#MyAppId}
AppName={#MyAppName}
AppVersion={#AppVersion}
AppVerName={#MyAppName} {#AppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableDirPage=auto
DisableProgramGroupPage=yes
OutputDir=build\inno\Output
OutputBaseFilename=FatahWorkshop-{#FileVersion}-setup-x64
SetupIconFile={#SetupIcon}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
MinVersion=10.0
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
CloseApplications=yes
RestartApplications=no
UninstallDisplayIcon={app}\{#MyAppExeName}
VersionInfoDescription={#MyAppName} Setup
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#FileVersion}

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "ar"; MessagesFile: "compiler:Languages\Arabic.isl"

[CustomMessages]
en.LaunchAfter=Launch {#MyAppName} after installation
fr.LaunchAfter=Lancer {#MyAppName} après l'installation
ar.LaunchAfter=تشغيل {#MyAppName} بعد التثبيت

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "launchapp"; Description: "{cm:LaunchAfter}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#ReleaseDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "fatahe\*,*.exp,*.lib,*.pdb,*.map"

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchAfter}"; Tasks: launchapp; Flags: nowait postinstall skipifsilent unchecked
