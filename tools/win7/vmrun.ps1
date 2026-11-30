# Run a command inside the Windows 7 VirtualBox guest.
#
# Examples:
#   .\vmrun.ps1 -Command 'echo hello'
#   .\vmrun.ps1 -Command 'Z:\godot_win7_test\x64\run.bat'
#   .\vmrun.ps1 -Exe 'C:\Windows\System32\cmd.exe' -Args '/c','dir Z:\'
#
# Files in D:\vm shared are visible in the guest as Z:\ (share name: vm_shared).
param(
    [string]$Command = '',
    [string]$Exe = 'C:\Windows\System32\cmd.exe',
    [string[]]$Args = @(),
    [string]$VM = 'Windows 7 Ultimate x64 - SP',
    [string]$User = 'vboxuser',
    [string]$Password = '12345678',
    [int]$TimeoutMs = 300000
)

$vb = 'C:\Program Files\Oracle\VirtualBox\VBoxManage.exe'
if (-not (Test-Path $vb)) { throw "VBoxManage not found at $vb" }

$state = (& $vb showvminfo $VM --machinereadable 2>&1 | Select-String '^VMState=' | Select-Object -First 1).Line
if ($state -notmatch 'running') { throw "VM '$VM' is not running ($state)" }

if ($Command) {
    $Args = @('/c', $Command)
}

$callArgs = @('guestcontrol', $VM, 'run',
    '--username', $User,
    '--password', $Password,
    '--timeout', "$TimeoutMs",
    '--exe', $Exe, '--') + $Args

$out = & $vb @callArgs 2>&1
$out | Out-String | Write-Output
