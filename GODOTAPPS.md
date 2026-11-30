# GodotApps

A fork of Godot 4.7.2-stable tuned for building 2D applications that run on
**Windows 7 SP1 and Windows 11** with a single standalone executable.

This repository is the edited engine source. The branch `main` contains the
Win7 compatibility work; the GitHub release attached to this repo contains the
matching Windows export templates.

## What is changed vs upstream 4.7.2-stable

- Windows 7 target: `WINVER` / `_WIN32_WINNT` set to `0x0601` for both MSVC and
  MinGW builds (`platform/windows/detect.py`).
- `platform/windows/win7_compat.h` provides Win8.1 API fallbacks
  (`GetDpiForMonitor`, `LogicalToPhysicalPointForPerMonitorDPI`,
  `PhysicalToLogicalPointForPerMonitorDPI`, `SetProcessDpiAwareness`,
  `WM_POINTER*` and pointer functions).
- Native OpenGL on Win7: the 4.4.x `detect_wgl()` warm-up probe is restored in
  `platform/windows/display_server_windows.cpp` when ANGLE is disabled. Without
  it, the first `wglCreateContext` on a VirtualBox SVGA3D / Mesa driver fails
  with `ERROR_INVALID_PIXEL_FORMAT`.
- AccessKit, WinRT, D3D12 and Vulkan disabled for the Win7 build; unused 3D,
  navigation, physics and XR modules disabled.
- MinGW toolchains use the **msvcrt** CRT (no UCRT dependency); import names for
  registry/version API-sets are patched to `ADVAPI32.dll` / `VERSION.dll` in
  MinGW-built executables (`tools/win7/patch_win7_imports.py`).
- Size-oriented build defaults: `production=yes optimize=size_extra lto=none`
  (LTO disabled: GCC 16.2 has an LTO ICE with `-Os`).

The renderer is `gl_compatibility` (OpenGL 3.3 / GLES3), not GLES2. A GLES2
port was assessed and staged but is not part of this fork.

## Verified

| OS | Result |
|---|---|
| Windows 11 (AMD Radeon) | OpenGL 3.3 Core Compatibility, Mono C# script runs |
| Windows 7 SP1 (VirtualBox SVGA3D, Mesa 21.3.8) | OpenGL 3.3+ Compatibility via Mesa/SVGA3D, Mono C# script runs |

## Build

See `tools/win7/` for the exact PowerShell build scripts, VM automation helper,
audit reports and the prompt used to cross-check the fix with another engine
engineer. Example editor build:

```powershell
scons platform=windows target=editor arch=x86_64 use_mingw=yes `
  mingw_prefix=G:/path/to/msvcrt-mingw/mingw64 `
  module_mono_enabled=yes accesskit=no winrt=no angle=no d3d12=no vulkan=no `
  production=yes optimize=size_extra lto=none debug_symbols=no -j11
```

Then generate the Mono glue and assemblies:

```powershell
bin/godot.windows.editor.x86_64.mono.exe --headless --generate-mono-glue modules/mono/glue
python modules/mono/build_scripts/build_assemblies.py --godot-output-dir=./bin --godot-platform=windows
```

Templates are built with `tools/win7/build_templates.ps1` (MinGW msvcrt,
x86_64/x86_32, debug/release) or `tools/win7/build_templates_msvc.ps1`
(MSVC x86_64 release).

## Export templates

The GitHub release `godot-4.7.2-win7-templates` contains the four Windows
export templates. Install them under:

```
%APPDATA%\Godot\export_templates\4.7.2.stable.mono.custom_build\
```

Use the custom template paths in the export preset, or copy them under that
folder with the standard names (`windows_release_x86_64.exe`, etc.).

C# projects must be exported with the matching GodotSharp data folder
(`data_<APPNAME>_<ARCH>`), which the editor generates next to the executable.
