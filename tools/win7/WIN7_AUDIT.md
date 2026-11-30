# Godot 4.7.2 Windows 7 SP1 audit (spec-driven)

Source: `G:\godot\compiling\Godot 4.7.2 mono\godot-4.7.2-src` @ `4.7.2-stable`, branch `win7-2d-mono`.
Tags fetched locally: `4.4.1-stable`, `4.5-stable`, `4.6-stable`, `4.7.2-stable`.
All claims below come from grep / `git show <tag>:<file>` / `objdump -p` on this checkout.

## 1. Table: feature -> first tag -> Win7 impact -> fix

| Symbol / feature | First tag (evidence file:line) | Blocks Win7? | Fix in our build |
|---|---|---|---|
| `accesskit`, `ACCESSKIT_ENABLED` | **4.5-stable** — `SConstruct:202`, `platform/windows/detect.py:415`, `platform/windows/display_server_windows.cpp:62`; 4.7.2: `drivers/register_driver_types.cpp:37`, `display_server_windows.cpp:8339` | YES — Rust/UI Automation backend | `accesskit=no`; verified no accesskit linked, build needs no Rust |
| `GetDpiForMonitor` | present in **4.4.1** as `GetDPIForMonitor_t` + `GetProcAddress(Shcore,...)`; **4.6-stable `display_server_windows.cpp:1386`** calls it directly | YES in 4.6+ (hard import of shcore.dll API) | `platform/windows/win7_compat.h` supplies static inline fallback returning 96 DPI |
| `LogicalToPhysicalPointForPerMonitorDPI` | 4.4.1 dynamic `win81p_*`; **4.6-stable `display_server_windows.cpp:175`** direct call | YES in 4.6+ | shim in `win7_compat.h` (no-op on Win7) |
| `PhysicalToLogicalPointForPerMonitorDPI` | 4.6+ direct in `display_server_windows.cpp` | YES | shim in `win7_compat.h` |
| `SetProcessDpiAwareness` | 4.4.1 `display_server_windows.cpp:6739` (Win8.1 API) | YES | shim maps to `SetProcessDPIAware()` |
| `winrt_utils` / WinRT include | **4.7.2-stable** `display_server_windows.cpp:39` | YES (Win8+) | `winrt=no` |
| `d3d12` SCons option / driver | 4.4.1 `SConstruct:187`, `detect.py:171` | YES (Win10 only) | `d3d12=no` (also default false) |
| `xaudio2` | 4.4.1 `SConstruct:184` | No (driver disabled by default) | left default (`False`) |
| `SetThreadDescription` | `drivers/windows/thread_windows.cpp:40-53`, `thirdparty/sdl/thread/windows/SDL_systhread.c:111-136`, `thirdparty/jolt_physics/.../JobSystemThreadPool.cpp:283` | NO — `GetProcAddress`, null-checked | none needed |
| `WaitOnAddress` / `WakeByAddressSingle` | `thirdparty/sdl/thread/windows/SDL_syssem.c:63-67,316-319` | NO — dynamic from `synch120` with fallback | none needed |
| `GetCurrentThreadStackLimits` | `platform/windows/os_windows.cpp:1261-1267` | NO — `GetProcAddress`, null-checked | none needed |
| `CreateFile2` | `thirdparty/harfbuzz/src/hb-blob.cc:688` | NO — only in `WINAPI_PARTITION_APP` branch; desktop uses `CreateFileW` | none needed |
| `RoInitialize` / `combase.dll` | `thirdparty/sdl/core/windows/SDL_windows.c:195,206-214` | NO — `LoadLibraryEx` + `GetProcAddress` | none needed |
| `Windows.Gaming.Input` / `XInput1_4` | `thirdparty/sdl/core/windows/SDL_xinput.c:84-90`, `SDL_windows_gaming_input.c:593` | NO — dynamic load, falls back to `xinput1_3`/`xinput9_1_0` | none needed |
| `WM_POINTER*` / `GetPointerType` / `GetPointerPenInfo` | `display_server_windows.cpp:5996-6157` (4.7.2) | NO after shim — messages never arrive on Win7 | `win7_compat.h` defines constants + stub functions returning FALSE |
| `DwmSetWindowAttribute` | `display_server_windows.cpp:2914,5668,5673,5775,5790,7324,7329` | NO — DLL/export exists since Vista; newer attribute IDs simply fail gracefully | none |
| `VirtualAlloc2`, `MapViewOfFile3`, `PrefetchVirtualMemory`, `OfferVirtualMemory`, `SetThreadInformation`, `AdjustWindowRectExForDpi`, `EnableNonClientDpiScaling`, `GetDpiForWindow`, `SetWindowCompositionAttribute`, `ActivateAudioInterfaceAsync`, `IAudioClient2/3`, `AUDCLNT_STREAMFLAGS_AUTOCONVERTPCM`, `PathCch*`, `IApplicationActivationManager` | **not found** in this checkout by `scan_win7.py` | N/A | none |
| C++ runtime UCRT | import table of built `example_2d.exe`: `ADVAPI32, AVRT, bcrypt, CRYPT32, dwmapi, DWrite, GDI32, HID, IMM32, IPHLPAPI, KERNEL32, ntdll, ole32, OLEAUT32, SHELL32, SHLWAPI, USER32, WINMM, WS2_32, WSOCK32` | NO UCRT API sets (`api-ms-win-crt-*`) present | WinLibs **msvcrt** toolchains used for both x64 and x86 |

`objdump -p` import scan for `WaitOnAddress|WakeByAddress|GetDpi|SetProcessDpi|GetPointer|CreateFile2|VirtualAlloc2|MapViewOfFile3|GetSystemTimePrecise|LogicalToPhysical|SetThreadDescription|GetCurrentThreadStackLimits`: **no hard imports**.

## 2. Ready-to-apply diffs (already applied in this checkout)

`platform/windows/detect.py` — target Win7 in both MSVC and MinGW paths:
```diff
-            ("WINVER", "0x0A00"),
-            ("_WIN32_WINNT", "0x0A00"),
+            ("WINVER", "0x0601"),
+            ("_WIN32_WINNT", "0x0601"),
```
(two hunks: `configure_msvc` and `configure_mingw`)

`platform/windows/display_server_windows.cpp` — install the compatibility shim:
```diff
 #include "display_server_windows.h"
 
+#include "win7_compat.h"
+
 #include "drop_target_windows.h"
```

`platform/windows/win7_compat.h` (new file) — Win8+ API fallbacks:
- `MDT_DEFAULT`, `GetDpiForMonitor`, `LogicalToPhysicalPointForPerMonitorDPI`,
  `PhysicalToLogicalPointForPerMonitorDPI`, `PROCESS_SYSTEM_DPI_AWARE`,
  `SetProcessDpiAwareness`, `WS_EX_NOREDIRECTIONBITMAP`,
  `WM_POINTER*`, `POINTER_INPUT_TYPE`, `PT_POINTER/PT_PEN`,
  `POINTER_PEN_INFO`, `GetPointerType`, `GetPointerPenInfo`,
  `IS_POINTER_*BUTTON_WPARAM`, `GET_POINTERID_WPARAM`.
  Each guarded by `_WIN32_WINNT < 0x0602` / `< 0x0603`.

`platform/windows/gl_manager_windows_native.cpp` — drop forward-compatible WGL flag:
```diff
-        WGL_CONTEXT_FLAGS_ARB, WGL_CONTEXT_FORWARD_COMPATIBLE_BIT_ARB /*| _WGL_CONTEXT_DEBUG_BIT_ARB*/,
+        WGL_CONTEXT_FLAGS_ARB, 0,
```

`patch_win7_imports.py` (post-export, only needed for MinGW builds) rewrites
`api-ms-win-core-registry-l1-1-0.dll` -> `ADVAPI32.dll` and
`api-ms-win-core-version-l1-1-{0,1}.dll` -> `VERSION.dll` in the PE import table.

## 3. Build commands / environment

Toolchains verified:
- MinGW-w64 WinLibs **msvcrt** (GCC 16.2.0, mingw-w64 14.0.0): `G:\godot\compiling\mingw64-msvcrt\mingw64` (x64), `G:\godot\compiling\mingw32\mingw32` (x86).
- MSVC: Visual Studio 2022 Community 14.44.35207, Windows SDK 10.0.26100.0.

Editor (MinGW x64):
```
scons platform=windows target=editor arch=x86_64 use_mingw=yes use_llvm=no \
  mingw_prefix=G:/godot/compiling/mingw64-msvcrt/mingw64 \
  module_mono_enabled=yes accesskit=no winrt=no angle=no d3d12=no vulkan=no \
  production=yes optimize=size_extra lto=none debug_symbols=no warnings=no -j11
```
then:
```
bin/godot.windows.editor.x86_64.mono.exe --headless --generate-mono-glue modules/mono/glue
python modules/mono/build_scripts/build_assemblies.py --godot-output-dir=./bin --godot-platform=windows
```

Templates (MinGW x64/x86, debug+release) — `build_templates.ps1`; MSVC x64 release — `build_templates_msvc.ps1`.
Both use `production=yes optimize=size_extra lto=none debug_symbols=no`, `disable_3d=yes`,
`disable_physics_*`, `disable_navigation_*`, `disable_xr=yes`, and unused modules off.

CRT: MSVCRT-based MinGW avoids UCRT entirely; linker emits `msvcrt.dll` import only.
SCons `CPPDEFINES` pinned to `WINVER=0x0601`, `_WIN32_WINNT=0x0601`; `NTDDI_VERSION=0x06010000`
is implied by `_WIN32_WINNT` in the Windows SDK. For MSVC the equivalent link flag is `/SUBSYSTEM:WINDOWS,6.01`.

Post-build verification commands:
```
objdump -p bin/godot.windows.template_release.x86_64.mono.exe | Select-String 'DLL Name:'
objdump -p <exe> | Select-String 'WaitOnAddress|GetDpi|CreateFile2|api-ms-win-crt'
```

## 4. Could NOT verify / open issues

- The 4.4.2 custom build used successfully on the Win7 VM has **no public tag/source**;
  its local patches or build configuration could not be inspected. This is the only known
  remaining difference: `gl_manager_windows_native.cpp` is functionally identical between
  4.4.1 and 4.7.2 (verified by diff of all four tags), so no stock 4.7 source change
  explains the GL failure there.
- Native OpenGL context creation in the VirtualBox Win7 guest still fails
  (`Failed to create native OpenGL window` / Mesa Zink `vulkan-1.dll` missing), and ANGLE
  D3D11 is device-removed by that virtual GPU. No engine-side fix was found that makes
  4.7.2 render in that specific guest.
- Runtime test on a physical Win7 SP1 machine/physical GPU was not performed.
- `scons --help` was checked for the key options (`accesskit`, `angle`, `d3d12`, `vulkan`,
  `winrt`, `lto`, `optimize`, `production`, `use_mingw`, `mingw_prefix`); the full option
  list was not exhaustively audited against this spec.
- Win11 standalone exe with **no extra files** was verified working after removing stray
  Mesa DLLs from the deployment folder.

