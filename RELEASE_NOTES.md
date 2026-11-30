# GodotApps export templates — 4.7.2.stable.mono (Win7/Win11)

Custom Windows export templates from the `GodotApps` fork of Godot 4.7.2-stable.
Built for 2D apps using the `gl_compatibility` (OpenGL 3.3 / GLES3) renderer.

## Contents

| File | Toolchain | Notes |
|---|---|---|
| `windows_debug_x86_64.exe` | MSVC (VS2022, SDK 10.0.26100.0) | x64 debug template |
| `windows_release_x86_64.exe` | MSVC | x64 release template — use this for distribution |
| `windows_debug_x86_32.exe` | MinGW-w64 msvcrt (GCC 16.2.0) | x86 debug template |
| `windows_release_x86_32.exe` | MinGW-w64 msvcrt | x86 release template |

The x64 templates are the verified ones for Windows 7 + Windows 11. The x86
templates are provided for 32-bit targets; they have not been verified on Win7.

## Installation

Copy the files into:

```
%APPDATA%\Godot\export_templates\4.7.2.stable.mono.custom_build\
```

using the standard names above, or reference them directly as custom templates
in the export preset (`custom_template/debug`, `custom_template/release`).

The exporting editor must be from this fork with Mono enabled. For C#
projects, ship the generated `data_<APPNAME>_<ARCH>` folder alongside the
exported executable.

## Project settings

```
rendering/renderer/rendering_method = "gl_compatibility"
rendering/gl_compatibility/driver.windows = "opengl3"
```

## What is different from upstream

- Windows 7 target (`WINVER`, `_WIN32_WINNT` = 0x0601); no UCRT dependency.
- AccessKit, WinRT, D3D12 and Vulkan disabled.
- Win8.1 DPI APIs shimmed for Win7; Win8+ pointer messages stubbed.
- Native OpenGL WGL warm-up probe restored from 4.4.x so the first real
  context creation succeeds on VirtualBox SVGA3D / Mesa drivers on Win7.
- 3D, navigation, physics, XR and other unused modules disabled for size.

See `GODOTAPPS.md` and `tools/win7/` in the repository for full details,
build scripts and the audit trail.
