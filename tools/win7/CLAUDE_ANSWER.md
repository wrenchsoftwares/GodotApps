# Claude's answer (browser session, 2026-11-30)

## Verdict from attached source
No stock 4.7.2 change in the window/DC/pixel-format path explains the failure:
- `CS_OWNDC | CS_DBLCLKS`: 4.4.1:6770 == 4.7.2:7959
- `CreateWindowExW` and styles: 4.4.1:6181-6195 vs 4.7.2:7252-7266, same flags
- `WS_EX_NOREDIRECTIONBITMAP` only for d3d12 in both
- DWM calls identical (4.4.1:6244/6249 vs 4.7.2:7324/7329)
- `PIXELFORMATDESCRIPTOR`, `ChoosePixelFormat`, `SetPixelFormat`, `GetDC`, `wglCreateContext` identical
  (gl_manager_windows_native.cpp 4.4.1:310-345,429,370 vs 4.7.2:312-347,431,372)
- `ERROR_INVALID_PIXEL_FORMAT` is not from the forward-compatible flag (that affects only
  `wglCreateContextAttribsARB`, and we fail in legacy `wglCreateContext` first).

## Real difference found
4.4.1 runs `detect_wgl()` unconditionally when fallback_to_angle is on and driver is opengl3
(display_server_windows.cpp:6889-6894). 4.7.2 calls it only under `#if defined(ANGLE_ENABLED) &&
!is_wine` (4.7.2:8192-8195), so it is compiled out with `angle=no`.

Claude's log "Native OpenGL API detected: 3.3: Mesa - SVGA3D" is consistent with 4.4.x running
that probe before the main window exists. Hypothesized warm-up of Mesa WGL state before the real
window's context. Explicitly labelled a hypothesis, not proven.

## Experiment patch (4.7.2 display_server_windows.cpp, around line 8256)
```diff
 #endif // ANGLE_ENABLED
+#if !defined(ANGLE_ENABLED)
+    if (rendering_driver == "opengl3") {
+        Dictionary gl_info = detect_wgl();
+        print_verbose(vformat("Native OpenGL probe: version=%d", gl_info["version"].operator int()));
+    }
+#endif
     if (rendering_driver == "opengl3") {
         gl_manager_native = memnew(GLManagerNative_Windows);
```
Compile preconditions to check:
1. header declaring `detect_wgl()` included unconditionally;
2. `wgl_detect_version.cpp` built when opengl3 is on, not only with ANGLE (check `platform/windows/SCsub`);
3. `gl_info["version"]` keys behave as at 4.7.2:8198.

If it does not fix it, revert — it only adds a probe call.

## Standalone probe
Claude wrote `wgl_probe.c` (attached in browser): builds with
`x86_64-w64-mingw32-gcc -O2 -static wgl_probe.c -lgdi32 -luser32` or MSVC `cl`, run in Win7 VM
redirected to a text file. It tests CS_OWNDC on/off × ChoosePixelFormat vs DescribePixelFormat
enumeration, prints loaded opengl32.dll path, GetLastError values, GL strings and whether a 3.3
core context was obtained. Interpretation:
- first combo fails, later succeed -> warm-up hypothesis confirmed
- all fail -> VM/Mesa problem, not Godot
- only enumerated-format combos succeed -> fix `_configure_pixel_format` to enumerate via `DescribePixelFormat`

## Other notes
- accesskit: only guarded reference at 4.7.2:8341 in attached file; header/SCsub/register_types not seen.
- WinRT: `WinRTUtils::` called unguarded at :3477,:3580,:4149,:7276,:7471,:8490; queue creation at
  :7835 gated by `dwBuildNumber >= 16299` so off on Win7. Stubs must exist with winrt=no; check they are no-ops.
- `win7_compat.h:104-107`: `SetProcessDpiAwareness` shim returns BOOL but real API returns HRESULT where
  success is 0; a failed `SetProcessDPIAware()` returns 0, read as S_OK. Not the GL cause; should return
  S_OK / E_FAIL instead.

## Requested next data
Attach `platform/windows/wgl_detect_version.cpp` and `platform/windows/SCsub`, and paste probe output from the VM.
