@echo off
setlocal
title Banking Tools Installer
echo [1] Microsoft Word
echo [2] WPS Writer
echo [3] Exit
choice /c 123 /n /m "Select installation target: "
if errorlevel 3 exit /b 0
if errorlevel 2 goto wps
if errorlevel 1 goto word
exit /b 1

:word
set "BANKING_TOOLS_APP=Microsoft Word"
set "BANKING_TOOLS_PROCESS=WINWORD"
set "BANKING_TOOLS_TEMPLATES=Microsoft\Templates"
goto install

:wps
set "BANKING_TOOLS_APP=WPS Writer"
set "BANKING_TOOLS_PROCESS=wps"
set "BANKING_TOOLS_TEMPLATES=kingsoft\office6\templates\wps\zh_CN"

:install
set "BANKING_TOOLS_SOURCE=%~dp0Normal.dotm"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; function HashFile($p) { $stream=[IO.File]::OpenRead($p); $sha=[Security.Cryptography.SHA256]::Create(); try { [Convert]::ToBase64String($sha.ComputeHash($stream)) } finally { $sha.Dispose(); $stream.Dispose() } }; try { $src=$env:BANKING_TOOLS_SOURCE; if (!(Test-Path -LiteralPath $src -PathType Leaf)) { throw 'Normal.dotm is missing from the installer folder.' }; if (Get-Process -Name $env:BANKING_TOOLS_PROCESS -ErrorAction SilentlyContinue) { throw ('Save your work and close ' + $env:BANKING_TOOLS_APP + ' before installing.') }; $dir=Join-Path $env:APPDATA $env:BANKING_TOOLS_TEMPLATES; [IO.Directory]::CreateDirectory($dir) | Out-Null; $dest=Join-Path $dir 'Normal.dotm'; $id=[guid]::NewGuid().ToString('N'); $stage=Join-Path $dir ('BankingTools-' + $id + '.tmp'); try { [IO.File]::Copy($src,$stage); if ((HashFile $src) -ne (HashFile $stage)) { throw 'The staged file failed verification.' }; if (Get-Process -Name $env:BANKING_TOOLS_PROCESS -ErrorAction SilentlyContinue) { throw ($env:BANKING_TOOLS_APP + ' is open. Close it and try again.') }; if ([IO.File]::Exists($dest)) { $backup=Join-Path $dir ('Normal-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + $id.Substring(0,8) + '.dotm'); [IO.File]::Copy($dest,$backup); if ((HashFile $dest) -ne (HashFile $backup)) { throw 'The original template backup failed verification.' }; Write-Host ('Backup: ' + $backup); [IO.File]::Replace($stage,$dest,[NullString]::Value) } else { [IO.File]::Move($stage,$dest) }; Write-Host ('Installed: ' + $dest); Write-Host ('Open ' + $env:BANKING_TOOLS_APP + ' to use Banking Tools.') } finally { if ([IO.File]::Exists($stage)) { [IO.File]::Delete($stage) } } } catch { Write-Host ('Installation stopped: ' + $_.Exception.Message); exit 1 }"
set "BANKING_TOOLS_EXIT=%ERRORLEVEL%"
pause
exit /b %BANKING_TOOLS_EXIT%
