# Win7-relevant source changes: 4.4.1 -> 4.5 -> 4.6 -> 4.7.2

Compared `platform/windows/gl_manager_windows_native.cpp` and
`platform/windows/display_server_windows.cpp` from official tags
4.4.1-stable, 4.5-stable, 4.6-stable and 4.7.2-stable.

## GL context creation (gl_manager_windows_native.cpp)
Functionally **identical** across all four versions. 4.7 only renames
`DisplayServer::WindowID` -> `DisplayServerEnums::WindowID`, changes
`VERSION_NAME` -> `GODOT_VERSION_NAME`, and switches some include style.
Pixel format, WGL flags, and `wglCreateContext` logic are unchanged.
=> There is no 4.7-specific change in the GL context code that can explain the
Win7 VM failure.

## DisplayServer changes that affect Win7
- 4.4.1/4.5: `GetDpiForMonitor` and `LogicalToPhysicalPointForPerMonitorDPI`
  were loaded dynamically with GetProcAddress from shcore.dll (Win8.1 APIs).
- 4.6/4.7: direct calls to those Win8.1 APIs -> hard Win7 incompatibility.
  Our build shims them in `platform/windows/win7_compat.h`.
- 4.6/4.7: `is_wine` detection and `detect_wgl()` only run when ANGLE is enabled.
- 4.6/4.7: main-window creation reworked for RD/Vulkan/D3D12 fallback; GL path
  still calls the same `gl_manager_native->window_create(...)`.
- 4.7: WinRT utilities included; WinRT disabled in our build (`winrt=no`).
- AccessKit screen-reader driver added in 4.5+; disabled in our build
  (`accesskit=no`).

## Conclusion
The Win7-breaking engine changes are the Win8.1 DPI APIs, AccessKit and WinRT,
all of which are already patched/disabled in this build. The GL failure in the
VirtualBox Win7 guest is not caused by a 4.7-only source change; the GL manager
is the same as 4.4.1, which works in that VM when built as the user's 4.4.2
custom build. The remaining difference is in that custom build's configuration
or local patches, which are not available.
