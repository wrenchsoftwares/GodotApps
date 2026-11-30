You are a senior C++/SCons/Windows-internals engineer. Please solve this problem and give me ready-to-apply patches.

GOAL
A single standalone `example_2d.exe` (no extra DLLs, no env vars) from a custom Godot 4.7.2 Mono x86_64 build must render correctly on BOTH Windows 11 and Windows 7 SP1 using the `gl_compatibility` (OpenGL 3.3 / GLES3) renderer. It already works on Win11. It fails on a Windows 7 SP1 VirtualBox VM.

SOURCE / ARTIFACTS (Windows host paths)
- Source: G:\godot\compiling\Godot 4.7.2 mono\godot-4.7.2-src (tag 4.7.2-stable, branch win7-2d-mono; tags 4.4.1/4.5/4.6 fetched)
- Read these reports first:
  - G:\godot\compiling\Godot 4.7.2 mono\WIN7_AUDIT.md
  - G:\godot\compiling\Godot 4.7.2 mono\WIN7_SOURCE_DIFF.md
  - G:\godot\compiling\Godot 4.7.2 mono\TASK_STATUS.md
- Build scripts: build_editor.ps1, build_templates.ps1 (MinGW msvcrt), build_templates_msvc.ps1 (VS2022 MSVC), test_vm.ps1, vmtool.ps1, patch_win7_imports.py, scan_win7.py
- Deployed failing exe: D:\vm shared\godot_win7_test\x64\example_2d.exe (maps to Z:\ in VM; same folder has .pck and data_Example2D_windows_x86_64)
- Working reference app on the SAME VM: D:\vm shared\Supplystra\Supplystra.exe — version 4.4.2.rc.mono.custom_build.d94252cf9, which renders native OpenGL 3.3 via Mesa 21.3.8 / SVGA3D. Its source is NOT public (no 4.4.2 tag). Its log contains: "Native OpenGL API detected: 3.3: Mesa - SVGA3D; build: RELEASE;" and "OpenGL API 3.3 (Core Profile) Mesa mesa-21.3.8 - Compatibility".
- VM: VirtualBox "Windows 7 Ultimate x64 - SP", graphicscontroller=vboxsvga, accelerate3d=on, VRAM=256, Guest Additions 7.0.26. Guest login vboxuser / 12345678.

WHAT IS ALREADY DONE (verified by grep/build)
- accesskit=no (introduced 4.5), winrt=no (4.7 only), d3d12=no, vulkan=no, angle=no, use MSVC or WinLibs msvcrt MinGW (no UCRT).
- WINVER/_WIN32_WINNT pinned to 0x0601 in platform/windows/detect.py (both MSVC and MinGW paths).
- platform/windows/win7_compat.h shims Win8.1 DPI APIs (GetDpiForMonitor, LogicalToPhysicalPointForPerMonitorDPI, PhysicalToLogicalPointForPerMonitorDPI, SetProcessDpiAwareness) and WM_POINTER*/GetPointerType/GetPointerPenInfo.
- Import table of built exe contains only Win7-available DLLs; no api-ms-win-crt-*, no WaitOnAddress/CreateFile2/Win8+ hard imports.
- Source diff 4.4.1 -> 4.5 -> 4.6 -> 4.7.2: gl_manager_windows_native.cpp is functionally IDENTICAL, so no stock 4.7 GL change explains the failure.

FAILURE ON WIN7 (exact log)
```
Godot Engine v4.7.2.stable.mono.custom_build...
TextServer: Added interface "Dummy"
TextServer: Added interface "ICU / HarfBuzz / Graphite (Built-in)"
MESA: error: ZINK: failed to load vulkan-1.dll     (when native path tried with bundled/other Mesa)
ERROR: Failed to create native OpenGL window.
   at: DisplayServerWindows::_create_gl_window (platform/windows/display_server_windows.cpp:7532)
ERROR: Unexpected window message 0x1f received for window we cannot recognize in our collection; sequence error.
   at: DisplayServerWindows::_handle_early_window_message (platform/windows/display_server_windows.cpp:5614)
ERROR: Unable to create DisplayServer, all display drivers failed.
```
With the system Mesa it prints "Mesa: SVGA3D; build: RELEASE;" / "Mesa: mesa-21.3.8" then the same wglCreateContext failure.
Native path with diagnostic prints: ChoosePixelFormat=7 colorbits=24 alphabits=0; SetPixelFormat succeeds; LoadLibraryW(opengl32.dll) succeeds; all four wgl function pointers resolve; wglCreateContext returns 0 with GetLastError=2000 (ERROR_INVALID_PIXEL_FORMAT) or 0.
We removed a duplicate SetPixelFormat call, added PFD_SUPPORT_GDI, removed WGL_CONTEXT_FORWARD_COMPATIBLE_BIT_ARB — none fixed it.

OTHER PATHS ALREADY TRIED AND FAILED IN THE WIN7 VM
- ANGLE statically linked (godot-angle-static chromium/7219): D3D11 hardware -> "Present failed: D3D11 device was removed, HRESULT 0x887A0020"; WARP -> "0x887A0022 device lost"; D3D9 -> "No available renderers"; ANGLE OpenGL backend -> eglGetError != EGL_SUCCESS.
- Bundled Mesa 26.0.7 / 26.3.1 opengl32.dll + libgallium_wgl.dll with GALLIUM_DRIVER=llvmpipe, MESA_GL_VERSION_OVERRIDE=3.3, MESA_LOADER_DRIVER_OVERRIDE=llvmpipe -> still wglCreateContext failure. (These DLLs must NOT be shipped; they broke Win11.)
- MSVC build instead of MinGW -> same failure. Win11 works with the standalone exe (OpenGL 3.3 Core via AMD Radeon; C# script runs).

SPECIFIC QUESTIONS
1. Why does wglCreateContext fail with ERROR_INVALID_PIXEL_FORMAT on Win7/VBoxSVGA for 4.7.2, when 4.4.2 gets a 3.3 core context from the same Mesa 21.3.8 SVGA3D driver? Look at the FULL constructor path in platform/windows/display_server_windows.cpp (4.4.1 vs 4.7.2), including window creation, DPI awareness, DWM calls, CS_OWNDC, and the exact pixel-format descriptor. Find a concrete difference.
2. Give ready-to-apply unified diffs for 4.7.2 that fix it, with no extra DLLs required.
3. If the root cause is environmental (VirtualBox WDDM), prove it from the source/log and state exactly what is missing in the VM, not speculation.
4. Tell me whether `accesskit=no` can leave any hard dependency; verify from the checked-out source.

IMPORTANT
- Verify every claim by grepping/reading the actual source; do not guess. Show file:line evidence.
- Do not suggest shipping Mesa DLLs or env vars — the app must be a single standalone exe on both OSes.
- We have full build toolchains: VS2022 + Windows SDK 10.0.26100.0; WinLibs msvcrt MinGW GCC 16.2.0 for x64 and x86.

