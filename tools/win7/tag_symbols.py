"""Report first tag where each symbol appears in given files."""
import subprocess

REPO = r"G:\godot\compiling\Godot 4.7.2 mono\godot-4.7.2-src"
TAGS = ["4.4.1-stable", "4.5-stable", "4.6-stable", "4.7.2-stable"]
FILES = [
    "SConstruct",
    "platform/windows/detect.py",
    "platform/windows/display_server_windows.cpp",
    "platform/windows/os_windows.cpp",
    "drivers/register_driver_types.cpp",
    "modules/mono/config.py",
]
SYMBOLS = [
    "accesskit", "ACCESSKIT_ENABLED", "accessibility_support",
    "GetDpiForMonitor", "LogicalToPhysicalPointForPerMonitorDPI",
    "SetProcessDpiAwareness", "winrt_utils", "RoInitialize",
    "SetThreadDescription", "WaitOnAddress", "CreateFile2",
    "d3d12", "xaudio2", "mono", "module_mono_enabled",
]

cache = {}
for tag in TAGS:
    for f in FILES:
        try:
            out = subprocess.run(["git", "-C", REPO, "show", f"{tag}:{f}"],
                                 capture_output=True, text=True, encoding="utf-8", errors="ignore")
            cache[(tag, f)] = out.stdout if out.returncode == 0 else ""
        except Exception:
            cache[(tag, f)] = ""

for sym in SYMBOLS:
    hits = []
    for tag in TAGS:
        for f in FILES:
            txt = cache[(tag, f)]
            for i, line in enumerate(txt.splitlines(), 1):
                if sym.lower() in line.lower():
                    hits.append((tag, f, i, line.strip()[:110]))
                    break
    first = hits[0][0] if hits else "NONE"
    print(f"{sym}: first={first} | " + " ; ".join(f"{t}:{f}:{ln}" for t, f, ln, _ in hits))

