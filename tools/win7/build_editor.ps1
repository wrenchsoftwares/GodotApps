# Build a 2D-oriented Godot 4.7.2 Mono editor (x64) for Windows 7 / low-end PCs.
# Run from anywhere; paths are absolute on purpose (no spaces in source path).
# Native tools write progress to stderr; don't let PowerShell turn that into exceptions.
$ErrorActionPreference = 'Continue'

$src = 'G:\godot\compiling\Godot 4.7.2 mono\godot-4.7.2-src'
Set-Location $src

# Common flags. 3D/physics/navigation *modules* are off; note that the
# disable_3d / disable_physics_* / disable_navigation_* SCons switches are
# template-only and cannot be used for an editor build.
$flags = @(
    'platform=windows',
    'target=editor',
    'arch=x86_64',
    'use_mingw=yes',
    'module_mono_enabled=yes',
    'accesskit=no',          # Win7 blocker
    'winrt=no',              # Win8+ OneCore TTS
    'angle=no',              # no ANGLE SDK installed
    'd3d12=no',              # Win10-only API + needs SDK
    'vulkan=no',             # keep only the OpenGL (Compatibility) renderer
    'opengl3=yes',
    'production=yes',
    'optimize=size_extra',
    'lto=none',              # GCC 16.2 LTO ICEs with -Os (internal compiler error)
    'debug_symbols=no',
    'warnings=no',
    'progress=no',
    'module_godot_physics_3d_enabled=no',
    'module_jolt_physics_enabled=no',
    'module_navigation_3d_enabled=no',
    'module_navigation_2d_enabled=no',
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

Write-Host '=== Pass 1: native editor binary (needed to generate mono glue) ==='
& scons @flags
if ($LASTEXITCODE -ne 0) { throw "SCons native build failed with exit code $LASTEXITCODE" }

$bin = Get-ChildItem -Path 'bin' -Filter 'godot.windows.editor.x86_64*.mono.exe' |
       Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $bin) { throw 'No mono editor binary was produced in bin\' }
Write-Host "Using binary: $($bin.FullName)"

Write-Host '=== Generate .NET glue ==='
& $bin.FullName --headless --generate-mono-glue modules/mono/glue
if ($LASTEXITCODE -ne 0) { throw "Mono glue generation failed with exit code $LASTEXITCODE" }

Write-Host '=== Build managed assemblies ==='
& python modules/mono/build_scripts/build_assemblies.py --godot-output-dir=./bin --godot-platform=windows
if ($LASTEXITCODE -ne 0) { throw "Assembly build failed with exit code $LASTEXITCODE" }

Write-Host '=== Done ==='
Get-ChildItem -Path 'bin' | Select-Object Name, Length, LastWriteTime


