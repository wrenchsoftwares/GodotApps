# One-shot: export current example, patch Win7 imports, deploy to VM, run, capture log + screenshot.
$ErrorActionPreference = 'Continue'
$root = 'G:\godot\compiling\Godot 4.7.2 mono'
$src = 'G:\godot\compiling\Godot 4.7.2 mono\godot-4.7.2-src'
$proj = Join-Path $root 'example_2d'
$dst = 'D:\vm shared\godot_win7_test\x64'

Write-Host '=== Export ==='
$g = Join-Path $src 'bin\godot.windows.editor.x86_64.mono.exe'
& $g --headless --path $proj --export-release "Windows Desktop" 2>&1 |
    Select-String -Pattern 'ERROR|completed|failed' | ForEach-Object { $_.Line.Trim() }

Write-Host '=== Patch imports ==='
python (Join-Path $root 'patch_win7_imports.py') (Join-Path $proj 'build\example_2d.exe')

Write-Host '=== Deploy ==='
Copy-Item (Join-Path $proj 'build\example_2d.exe') $dst -Force
Copy-Item (Join-Path $proj 'build\example_2d.pck') $dst -Force
Copy-Item (Join-Path $proj 'build\data_Example2D_windows_x86_64') $dst -Recurse -Force
@'
@echo off
cd /d "%~dp0"
example_2d.exe --verbose --quit-after 180 > "%~dp0out.txt" 2>&1
echo EXIT=%ERRORLEVEL% >> "%~dp0out.txt"
'@ | Set-Content (Join-Path $dst 'run2.bat')
Remove-Item (Join-Path $dst 'out.txt') -ErrorAction SilentlyContinue

Write-Host '=== Run in VM ==='
& (Join-Path $root 'vmtool.ps1') -Action kill -ProcessName example_2d.exe 2>&1 | Out-Null
& (Join-Path $root 'vmtool.ps1') -Action run -Command 'Z:\godot_win7_test\x64\run2.bat' 2>&1 |
    Select-Object -First 30

Write-Host '=== Log ==='
$log = Join-Path $dst 'out.txt'
if (Test-Path $log) { Get-Content $log -Tail 50 }

Write-Host '=== Screenshot ==='
& (Join-Path $root 'vmtool.ps1') -Action screenshot -LocalPath 'D:\vm shared\vm_screenshot.png' 2>&1

