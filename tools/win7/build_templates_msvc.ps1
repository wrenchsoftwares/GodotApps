# Build the x64 template with MSVC (matches the working 4.4.2 app's toolchain).
$src = 'G:\godot\compiling\Godot 4.7.2 mono\godot-4.7.2-src'
$vcvars = 'C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat'
$bat = Join-Path $env:TEMP 'godot_msvc_build.bat'

$flags = @(
    'platform=windows',
    'arch=x86_64',
    'module_mono_enabled=yes',
    'accesskit=no',
    'winrt=no',
    'angle=no',
    'd3d12=no',
    'vulkan=no',
    'opengl3=yes',
    'production=yes',
    'optimize=size_extra',
    'lto=none',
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
    'module_mobile_vr_enabled=no'
)

@(
    '@echo off',
    "call `"$vcvars`"",
    "cd /d `"$src`""
) | Set-Content $bat
foreach ($target in @('template_debug','template_release')) {
    Add-Content $bat ('scons ' + (($flags + @("target=$target")) -join ' ') + ' -j11')
    Add-Content $bat 'if errorlevel 1 exit /b 1'
}
Add-Content $bat 'exit /b 0'

& cmd.exe /c $bat 2>&1

