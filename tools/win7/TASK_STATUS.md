# Plan status — SUCCESS (2026-11-30)

## Result
A single standalone `example_2d.exe` (exe + .pck + data folder, no extra DLLs, no env vars)
now renders correctly on **both Windows 11 and Windows 7 SP1** with Godot 4.7.2 Mono x86_64,
`gl_compatibility` (OpenGL 3.3 / GLES3) and C# working.

## Win11 verification
```
Godot Engine v4.7.2.stable.mono.custom_build...
OpenGL API 3.3.0 Core Profile Context 26.5.2.260413 - Compatibility - AMD Radeon(TM) Graphics
Example2D ready - Godot Mono C# is working.
```

## Win7 VM verification (VirtualBox SVGA3D, Mesa 21.3.8)
```
Native OpenGL API detected: 4.1: Mesa - SVGA3D; build: RELEASE;
Native OpenGL probe: version=40001
Mesa: mesa-21.3.8
SDL: Init OK!
Example2D ready - Godot Mono C# is working.
```
No crash dialog; game window appears. Screenshot: `D:\vm shared\vm_screenshot.png`.

## Root cause and fix (from Claude browser session, see CLAUDE_ANSWER.md)
4.4.x ran `detect_wgl()` (throwaway-window WGL probe) unconditionally before creating the main
window. In 4.7.2 that call is inside `#if defined(ANGLE_ENABLED) && !is_wine`, so our `angle=no`
build never warmed up Mesa's WGL state; the first `wglCreateContext` on the real window then
failed with `ERROR_INVALID_PIXEL_FORMAT`. Fix applied in
`platform/windows/display_server_windows.cpp`:
```cpp
#if !defined(ANGLE_ENABLED)
    if (rendering_driver == "opengl3") {
        Dictionary gl_info = detect_wgl();
        print_verbose("Native OpenGL probe: version=" + itos(gl_info["version"].operator int()));
    }
#endif
```
All three preconditions verified from source: `wgl_detect_version.h` included unconditionally at
`display_server_windows.cpp:40`; `wgl_detect_version.cpp` built unconditionally in
`platform/windows/SCsub:23`; `gl_info["version"]` keys valid.

Also fixed `win7_compat.h` `SetProcessDpiAwareness` shim to return HRESULT (`S_OK`/`E_FAIL`)
instead of BOOL.

## Other completed items
- Win7 patch set: WINVER/_WIN32_WINNT=0x0601, AccessKit off, WinRT off, D3D12/Vulkan off,
  Win8+ API shims, msvcrt toolchains (no UCRT), API-set import patching.
- Editor build + Mono glue + assemblies; templates x64/x86 debug/release; MSVC x64 template.
- 2D module trimming, size flags, `-j11`, `lto=none` (GCC 16 LTO ICE).
- GLES2 port staged/analyzed but not implemented (`GLES2-port-plan.md`) — not needed once the
  Compatibility renderer works on Win7.

## Tooling
- `vmtool.ps1` — VM run/list/kill/screenshot/read/write/info; guest `vboxuser` / `12345678`,
  share `D:\vm shared` = `Z:\`.
- `test_vm.ps1` — export + patch + deploy + run + log + screenshot.
- `claude-browser` skill — how to drive Claude.ai in the in-app browser.
- `WIN7_AUDIT.md`, `WIN7_SOURCE_DIFF.md`, `CLAUDE_ANSWER.md` — full audit trail.
