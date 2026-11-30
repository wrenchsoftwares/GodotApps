# Build Windows export templates for the 2D-only / Win7 / Mono Godot build.
# Usage:
#   build_templates.ps1                 -> x64 + x86, debug + release
#   build_templates.ps1 -Arch x86_64    -> x64 only
#   build_templates.ps1 -Arch x86_32 -MingwPrefix G:\godot\compiling\mingw32
param(
    [ValidateSet('x86_64','x86_32','all')] [string]$Arch = 'all',
    [string]$MingwPrefix = ''
)

$ErrorActionPreference = 'Continue'
$src = 'G:\godot\compiling\Godot 4.7.2 mono\godot-4.7.2-src'
Set-Location $src

$arches = if ($Arch -eq 'all') { @('x86_64','x86_32') } else { @($Arch) }
$targets = @('template_debug','template_release')

$common = @(
    'platform=windows',
    'use_mingw=yes',
    'module_mono_enabled=yes',
    'accesskit=no',
    'winrt=no',
    'angle=no',              # native OpenGL + WGL warm-up probe (Win7 fix)
    'd3d12=no',
    'vulkan=no',
    'opengl3=yes',
    'production=yes',
    'optimize=size_extra',
    'lto=none',              # GCC 16.2 LTO ICEs with -Os
    'debug_symbols=no',
    'warnings=no',
    'progress=no',
    'disable_3d=yes',
    'disable_physics_2d=yes',
    'disable_physics_3d=yes',
    'disable_navigation_2d=yes',
    'disable_navigation_3d=yes',
    'disable_xr=yes',
    'module_godot_physics_2d_enabled=no',
    'module_godot_physics_3d_enabled=no',
    'module_jolt_physics_enabled=no',
    'module_navigation_2d_enabled=no',
    'module_navigation_3d_enabled=no',
    'module_raycast_enabled=no',
    'module_lightmapper_rd_enabled=no',
    'module_vhacd_enabled=no',
    'module_xatlas_unwrap_enabled=no',
    'module_meshoptimizer_enabled=no',
    'module_fbx_enabled=no',
    'module_gltf_enabled=no',
    'module_gridmap_enabled=no',
    'module_csg_enabled=no',
    'module_openxr_enabled=no',
    'module_webxr_enabled=no',
    'module_mobile_vr_enabled=no',
    '-j11'
)
$mingw32Prefix = 'G:\godot\compiling\Godot 4.7.2 mono\mingw32\mingw32'
$mingw64Prefix = 'G:\godot\compiling\Godot 4.7.2 mono\mingw64-msvcrt\mingw64'

foreach ($a in $arches) {
    foreach ($t in $targets) {
        Write-Host "=== Building $t / $a ==="
        $args = @($common) + @("arch=$a", "target=$t")
        if ($a -eq 'x86_32') { $args += "mingw_prefix=$mingw32Prefix" }
        else { $args += "mingw_prefix=$mingw64Prefix" }
        if ($MingwPrefix) { $args += "mingw_prefix=$MingwPrefix" }
        & scons @args
        if ($LASTEXITCODE -ne 0) { throw "Failed: $t / $a (exit $LASTEXITCODE)" }
    }
}

Write-Host '=== Templates built ==='
Get-ChildItem -Path 'bin' -Filter 'godot.windows.template*' | Select-Object Name, Length

