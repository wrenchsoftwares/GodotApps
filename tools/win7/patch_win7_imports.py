"""Redirect MinGW API-set imports to the Win7-native DLLs.

Windows 7 doesn't ship several api-ms-win-core-* contracts that MinGW import
libraries reference. The same exports exist in ordinary DLLs on Win7, so the
import names are patched in place (with NUL padding, PE layout unchanged).

Mappings:
  api-ms-win-core-registry-l1-1-0.dll -> ADVAPI32.dll
  api-ms-win-core-version-l1-1-0.dll  -> VERSION.dll
  api-ms-win-core-version-l1-1-1.dll  -> VERSION.dll
"""
import sys

MAPPINGS = {
    b"api-ms-win-core-registry-l1-1-0.dll\x00": b"ADVAPI32.dll\x00",
    b"api-ms-win-core-version-l1-1-0.dll\x00": b"VERSION.dll\x00",
    b"api-ms-win-core-version-l1-1-1.dll\x00": b"VERSION.dll\x00",
}

for path in sys.argv[1:]:
    with open(path, "rb") as f:
        data = f.read()
    total = 0
    for old, new in MAPPINGS.items():
        count = data.count(old)
        if count:
            padded = new + b"\x00" * (len(old) - len(new))
            data = data.replace(old, padded)
            total += count
    if total:
        with open(path, "wb") as f:
            f.write(data)
    print(f"{path}: patched {total} import(s)")
