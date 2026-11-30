# GodotApps

A fork of **Godot 4.7.2-stable (Mono)** for building 2D applications that run on
**Windows 7 SP1 and Windows 11** from a single standalone executable.

[![Release](https://img.shields.io/badge/release-godot--4.7.2--win7--templates-blue)](https://github.com/wrenchsoftwares/GodotApps/releases/tag/godot-4.7.2-win7-templates)

## Downloads

- **Editor + export templates:** [Release `godot-4.7.2-win7-templates`](https://github.com/wrenchsoftwares/GodotApps/releases/tag/godot-4.7.2-win7-templates)
  - `godotapps_editor_windows_x86_64.zip` — editor, console wrapper and `GodotSharp/` data
  - `windows_debug_x86_64.exe` / `windows_release_x86_64.exe`
  - `windows_debug_x86_32.exe` / `windows_release_x86_32.exe`

## Quick start

1. Unzip the editor and run `godot.windows.editor.x86_64.mono.exe`.
2. Copy the export templates to
   `%APPDATA%\Godot\export_templates\4.7.2.stable.mono.custom_build\`.
3. In your project use:
   ```
   rendering/renderer/rendering_method = "gl_compatibility"
   rendering/gl_compatibility/driver.windows = "opengl3"
   ```
4. Export a Windows preset. For C# projects, ship the generated
   `data_<APPNAME>_<ARCH>` folder next to the exe.

## What is changed from upstream 4.7.2

- Win7 target (`WINVER` / `_WIN32_WINNT` = 0x0601), no UCRT dependency.
- AccessKit, WinRT, D3D12 and Vulkan disabled.
- Win8.1 DPI APIs shimmed; Win8+ pointer messages stubbed.
- Native OpenGL WGL warm-up probe restored from 4.4.x, which fixes context
  creation on VirtualBox SVGA3D / Mesa drivers on Windows 7.
- 3D, navigation, physics, XR and unused modules disabled for smaller builds.
- `gl_compatibility` renderer (OpenGL 3.3 / GLES3). GLES2 is **not** supported.

Full details, build scripts, VM tooling and the audit trail are in
[`GODOTAPPS.md`](GODOTAPPS.md) and [`tools/win7/`](tools/win7/).

Verified: editor and exported app run with OpenGL 3.3 Compatibility and C# on
both Windows 11 and Windows 7 SP1.

---

<details>
<summary>Upstream Godot Engine README</summary>

# Godot Engine

<p align="center">
  <a href="https://godotengine.org">
    <img src="misc/logo/logo_outlined.svg" width="400" alt="Godot Engine logo">
  </a>
</p>

## 2D and 3D cross-platform game engine

**[Godot Engine](https://godotengine.org) is a feature-packed, cross-platform
game engine to create 2D and 3D games from a unified interface.** It provides a
comprehensive set of [common tools](https://godotengine.org/features), so that
users can focus on making games without having to reinvent the wheel. Games can
be exported with one click to a number of platforms, including the major desktop
platforms (Linux, macOS, Windows), mobile platforms (Android, iOS), as well as
Web-based platforms and [consoles](https://godotengine.org/consoles).

## Free, open source and community-driven

Godot is completely free and open source under the very permissive [MIT license](https://godotengine.org/license).
No strings attached, no royalties, nothing. The users' games are theirs, down
to the last line of engine code. Godot's development is fully independent and
community-driven, empowering users to help shape their engine to match their
expectations. It is supported by the [Godot Foundation](https://godot.foundation/)
not-for-profit.

Before being open sourced in [February 2014](https://github.com/godotengine/godot/commit/0b806ee0fc9097fa7bda7ac0109191c9c5e0a1ac),
Godot had been developed by [Juan Linietsky](https://github.com/reduz) and
[Ariel Manzur](https://github.com/punto-) for several years as an in-house
engine, used to publish several work-for-hire titles.

![Screenshot of a 3D scene in the Godot Engine editor](https://raw.githubusercontent.com/godotengine/godot-design/master/screenshots/editor_tps_demo_1920x1080.jpg)

## Getting the engine

### Binary downloads

Official binaries for the Godot editor and the export templates can be found
[on the Godot website](https://godotengine.org/download).

### Compiling from source

[See the official docs](https://docs.godotengine.org/en/latest/engine_details/development/compiling)
for compilation instructions for every supported platform.

## Community and contributing

Godot is not only an engine but an ever-growing community of users and engine
developers. The main community channels are listed [on the homepage](https://godotengine.org/community).

The best way to get in touch with the core engine developers is to join the
[Godot Contributors Chat](https://chat.godotengine.org).

To get started contributing to the project, see the [contributing guide](CONTRIBUTING.md).
This document also includes guidelines for reporting bugs.

## Documentation and demos

The official documentation is hosted on [Read the Docs](https://docs.godotengine.org).
It is maintained by the Godot community in its own [GitHub repository](https://github.com/godotengine/godot-docs).

The [class reference](https://docs.godotengine.org/en/latest/classes/)
is also accessible from the Godot editor.

We also maintain official demos in their own [GitHub repository](https://github.com/godotengine/godot-demo-projects)
as well as a list of [awesome Godot community resources](https://github.com/godotengine/awesome-godot).

There are also a number of other
[learning resources](https://docs.godotengine.org/en/latest/community/tutorials.html)
provided by the community, such as text and video tutorials, demos, etc.
Consult the [community channels](https://godotengine.org/community)
for more information.

[![Code Triagers Badge](https://www.codetriage.com/godotengine/godot/badges/users.svg)](https://www.codetriage.com/godotengine/godot)
[![Translate on Weblate](https://hosted.weblate.org/widgets/godot-engine/-/godot/svg-badge.svg)](https://hosted.weblate.org/engage/godot-engine/?utm_source=widget)

</details>

