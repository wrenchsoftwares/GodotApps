# VM automation tool for the Windows 7 guest.
# Shares: D:\vm shared  <->  Z:\ inside the guest.
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('run','list','kill','screenshot','read','write','info','test')]
    [string]$Action,

    [string]$Command = '',
    [string]$ProcessName = '',
    [string]$GuestPath = '',
    [string]$LocalPath = '',
    [string]$Content = '',
    [string]$VM = 'Windows 7 Ultimate x64 - SP',
    [string]$User = 'vboxuser',
    [string]$Password = '12345678',
    [int]$TimeoutMs = 180000
)

$ErrorActionPreference = 'Continue'
$vb = 'C:\Program Files\Oracle\VirtualBox\VBoxManage.exe'
$share = 'D:\vm shared'
if (-not (Test-Path $vb)) { throw "VBoxManage not found: $vb" }

function Invoke-Guest([string]$cmd, [int]$timeout = $TimeoutMs) {
    $args = @('guestcontrol', $VM, 'run',
        '--username', $User, '--password', $Password,
        '--timeout', "$timeout",
        '--exe', 'C:\Windows\System32\cmd.exe', '--', '/c', $cmd)
    & $vb @args 2>&1 | Out-String
}

function VM-State {
    (& $vb showvminfo $VM --machinereadable 2>&1 | Select-String '^VMState=' | Select-Object -First 1).Line
}

switch ($Action) {
    'info' {
        VM-State
        & $vb showvminfo $VM --machinereadable 2>&1 |
            Select-String 'GraphicsController|VRAM|Accelerate3D|SharedFolderName|SharedFolderPath|GuestAdditionsVersion' |
            ForEach-Object { $_.Line }
    }
    'run' {
        if (-not $Command) { throw "-Command required for run" }
        Invoke-Guest $Command
    }
    'list' {
        Invoke-Guest 'tasklist /FO CSV /NH' |
            Select-String 'example_2d|Supplystra|cmd.exe|VBox' |
            ForEach-Object { $_.Line }
    }
    'kill' {
        if (-not $ProcessName) { throw "-ProcessName required for kill" }
        Invoke-Guest "taskkill /F /IM $ProcessName"
    }
    'screenshot' {
        if (-not $LocalPath) { $LocalPath = Join-Path $share 'vm_screenshot.png' }
        & $vb controlvm $VM screenshotpng $LocalPath 2>&1 | Out-String
        if (Test-Path $LocalPath) { "screenshot saved: $LocalPath" } else { "screenshot failed" }
    }
    'read' {
        if (-not $GuestPath) { throw "-GuestPath required for read" }
        $local = Join-Path $share ($GuestPath -replace '^Z:\\','' -replace '^[A-Za-z]:\\','')
        if (Test-Path $local) { Get-Content $local -Tail 120 } else { "not found: $local" }
    }
    'write' {
        if (-not $GuestPath -or -not $Content) { throw "-GuestPath and -Content required for write" }
        $local = Join-Path $share ($GuestPath -replace '^Z:\\','' -replace '^[A-Za-z]:\\','')
        $Content | Set-Content $local
        "written: $local"
    }
    'test' {
        Invoke-Guest 'echo VMTOOL_OK && ver'
    }
}
