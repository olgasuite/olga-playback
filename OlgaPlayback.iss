; Instalador do Playback OLGA (Inno Setup 6)
; Projecao de imagens e videos para cerimonias (PROXIMA / NO AR, BLACK, CORINGA, fade, enquadramento, shows .olgashow).
;   ISCC OlgaPlayback.iss  ->  Output\OLGA_Playback_Setup.exe
; Instala em Program Files\OLGA Playback com o ffmpeg.exe (quadro de video para o editor) e o libmpv-2.dll (tocador de video, mpv).
; Migra a instalacao antiga dos Alternadores (C:\Scripts\Playback.*, atalho de inicializacao, associacao em HKCU).
; Nao apaga a playlist/sessao (%APPDATA%\OLGA\Playback) nem as configuracoes (HKCU\Software\OLGA\Playback).
; Arquivo em UTF-8 com BOM (o Inno Setup 6 le os acentos assim).

#define MyAppName "OLGA Playback"
#define MyAppVersion "2.0.3"
#define MyAppPublisher "Olga"

[Setup]
AppId={{6B7C2E41-9D3A-4F5B-8C21-0E4A7D9F3B12}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=Output
OutputBaseFilename=OLGA_Playback_Setup
SetupIconFile=Playback.ico
UninstallDisplayIcon={app}\Playback.ico
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ChangesAssociations=yes
CloseApplications=no

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"
Name: "iniciar"; Description: "Iniciar com o Windows em repouso (só o ícone na bandeja; o projetor fica livre)"; GroupDescription: "Inicialização:"

[Files]
Source: "Playback.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "PlaybackAudio.cs"; DestDir: "{app}"; Flags: ignoreversion
Source: "criar_tarefa_uac.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "Playback.vbs"; DestDir: "{app}"; Flags: ignoreversion
Source: "Playback.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "ffmpeg.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "libmpv-2.dll"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{sys}\wscript.exe"; Parameters: """{app}\Playback.vbs"""; IconFilename: "{app}\Playback.ico"; Comment: "Imagens e vídeos para cerimônias"
Name: "{group}\{cm:UninstallProgram,{#MyAppName}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{sys}\wscript.exe"; Parameters: """{app}\Playback.vbs"""; IconFilename: "{app}\Playback.ico"; Tasks: desktopicon
Name: "{userstartup}\{#MyAppName}"; Filename: "{sys}\wscript.exe"; Parameters: """{app}\Playback.vbs"" /repouso"; IconFilename: "{app}\Playback.ico"; Tasks: iniciar

[Registry]
; duplo clique num .olgashow abre o show no Playback
Root: HKA; Subkey: "Software\Classes\.olgashow"; ValueType: string; ValueName: ""; ValueData: "OLGA.PlaybackShow"; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Classes\OLGA.PlaybackShow"; ValueType: string; ValueName: ""; ValueData: "Show do Playback OLGA"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\OLGA.PlaybackShow\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\Playback.ico"
Root: HKA; Subkey: "Software\Classes\OLGA.PlaybackShow\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{sys}\wscript.exe"" ""{app}\Playback.vbs"" ""%1"""
; a associacao antiga dos Alternadores ficava em HKCU e passaria por cima desta
Root: HKCU; Subkey: "Software\Classes\OLGA.PlaybackShow"; ValueType: none; Flags: deletekey
Root: HKCU; Subkey: "Software\Classes\.olgashow"; ValueType: none; Flags: deletekey

[InstallDelete]
; instalacao antiga (Alternadores OLGA)
Type: files; Name: "C:\Scripts\Playback.ps1"
Type: files; Name: "C:\Scripts\Playback.vbs"
Type: files; Name: "{userstartup}\Playback.lnk"

[Run]
; tarefa OLGA_PlaybackUAC: no modo sessao o UAC vira janela comum (sem escurecer o projetor)
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\criar_tarefa_uac.ps1"""; StatusMsg: "Preparando o modo sessão..."; Flags: runhidden waituntilterminated
Filename: "{sys}\wscript.exe"; Parameters: """{app}\Playback.vbs"""; Description: "{cm:LaunchProgram,{#MyAppName}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\criar_tarefa_uac.ps1"" -Remover"; RunOnceId: "RemoverTarefaUAC"; Flags: runhidden waituntilterminated
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -Command ""Get-CimInstance Win32_Process -Filter \""Name='powershell.exe'\"" | Where-Object {{ $_.CommandLine -match 'Playback\.ps1' } | ForEach-Object {{ Stop-Process -Id $_.ProcessId -Force }"""; RunOnceId: "FecharPlayback"; Flags: runhidden waituntilterminated

[UninstallDelete]
Type: filesandordirs; Name: "{app}"

[Code]
// o Playback aberto (desta instalacao ou da antiga em C:\Scripts) segura os arquivos: fecha antes de copiar
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  Exec('powershell.exe',
    '-NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_Process -Filter \"Name=''powershell.exe''\" | Where-Object { $_.CommandLine -match ''Playback\.ps1'' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Result := '';
end;
