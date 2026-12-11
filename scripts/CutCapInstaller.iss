; Inno Setup Script to build CutCap-Setup.exe on Windows 10/11
[Setup]
AppName=CutCap
AppVersion=1.0.0
DefaultDirName={autopf}\CutCap
DefaultGroupName=CutCap
OutputBaseFilename=CutCap-Setup
Compression=lzma2
SolidCompression=yes

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\CutCap"; Filename: "{app}\cutcap.exe"
Name: "{autodesktop}\CutCap"; Filename: "{app}\cutcap.exe"
