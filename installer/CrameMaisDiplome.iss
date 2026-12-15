; Script Inno Setup de "Crame mais Diplome" (installateur Windows).
; Mode d'emploi : installer/README.md. Fichier volontairement sans accents.

[Setup]
AppId={{DA2397B0-3602-4139-8FB5-742790D1B121}
AppName=Crame mais Diplome
AppVersion=1.0
AppPublisher=Les 3 Mousquetaires
DefaultDirName={autopf}\CrameMaisDiplome
DefaultGroupName=Crame mais Diplome
DisableProgramGroupPage=yes
OutputDir=sortie
OutputBaseFilename=CrameMaisDiplome-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\CrameMaisDiplome.exe

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktopicon"; Description: "Creer un raccourci sur le Bureau"; GroupDescription: "Raccourcis :"; Flags: unchecked

[Files]
Source: "build\CrameMaisDiplome.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\CrameMaisDiplome.pck"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\THIRD_PARTY_NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Crame mais Diplome"; Filename: "{app}\CrameMaisDiplome.exe"
Name: "{autodesktop}\Crame mais Diplome"; Filename: "{app}\CrameMaisDiplome.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\CrameMaisDiplome.exe"; Description: "Lancer le jeu"; Flags: nowait postinstall skipifsilent
