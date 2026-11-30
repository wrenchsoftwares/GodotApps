# GodotApps 4.7.2 Mono — Windows 7 / Windows 11 release

Custom Godot 4.7.2-stable build from the `GodotApps` fork for 2D apps using the
`gl_compatibility` (OpenGL 3.3 / GLES3) renderer.

## Assets

| File | Contents |
|---|---|
| `godotapps_editor_windows_x86_64.zip` | Editor: `godot.windows.editor.x86_64.mono.exe`, console wrapper and `GodotSharp/` data directory (MSVC build) |
| `windows_debug_x86_64.exe` | Export template, x64 debug (MSVC) |
| `windows_release_x86_64.exe` | Export template, x64 release (MSVC) — use for distribution |
| `windows_debug_x86_32.exe` | Export template, x86 debug (MinGW msvcrt) |
| `windows_release_x86_32.exe` | Export template, x86 release (MinGW msvcrt) |

The x64 templates and editor are the verified ones for Windows 7 + Windows 11.
The x86 templates are provided for 32-bit targets and have not been verified on Win7.

## Install

- Unzip `godotapps_editor_windows_x86_64.zip` anywhere and run the `.exe`.
- Copy the template files into:
  ```
  %APPDATA%\Godot\export_templates\4.7.2.stable.mono.custom_build\
  ```
  using the standard names above, or reference them directly as custom
  templates in the export preset.

For C# projects, ship the generated `data_<APPNAME>_<ARCH>` folder next to the
exported executable (the editor creates it during export).

## Project settings

```
rendering/renderer/rendering_method = "gl_compatibility"
rendering/gl_compatibility/driver.windows = "opengl3"
```

## What is different from upstream 4.7.2

- Windows 7 target (`WINVER`, `_WIN32_WINNT` = 0x0601); no UCRT dependency.
- AccessKit, WinRT, D3D12 and Vulkan disabled.
- Win8.1 DPI APIs shimmed for Win7; Win8+ pointer messages stubbed.
- Native OpenGL WGL warm-up probe restored from 4.4.x so the first real
  context creation succeeds on VirtualBox SVGA3D / Mesa drivers on Win7.
- 3D, navigation, physics, XR and other unused modules disabled for size.
- Size-oriented build defaults: `production=yes optimize=size_extra lto=none`.

See `GODOTAPPS.md` and `tools/win7/` in the repository for full details,
build scripts and the audit trail.
