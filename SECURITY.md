# Library Notes & What Changed

This is a hobby project by players, for players — not a commercial security product and not formally audited. This page is just a plain-English rundown of what DLLs are updated, what we couldn't update yet, and a couple of gotchas worth knowing about.

> **Warning:** You **must** use [**ois-patcher**](https://github.com/l33way/ois-patcher) (`v0.4.3-PR_0.1+`) with this pack. **FMOD 2.03.16** requires `ois-patcher`'s runtime `FMOD_System_Create` shim — copying these DLLs manually without `ois-patcher` will leave the game with no audio.

## Library Versions

| Library / File | Stock (2018) | This Pack | Notes |
| :--- | :--- | :--- | :--- |
| **Game exe** | 1.0.8 | 1.0.8 | Unchanged (see `ois-patcher` for bugfixes) |
| **Cocos2d-x** (`libcocos2d.dll`) | 3.15.1 | 3.15.1 | Unchanged |
| **FMOD** (`fmod.dll`) | 1.04 | **2.03.16** | **Requires `ois-patcher`** (`FMOD_System_Create` shim) for audio |
| **SQLite** (`sqlite3.dll`) | 3.7.15.1 | **3.55.0** | Official win-x86 build from sqlite.org |
| **cURL** (`libcurl.dll`) | 7.52.1 | **8.24.0** | Built against Windows Schannel + shared `zlib1.dll` (MSVC CI) |
| **zlib** (`zlib1.dll`) | 1.2.5 | **1.4** | Shared by `libcocos2d.dll` and `libcurl.dll` (MSVC CI) |
| **OpenAL Soft** (`OpenAL32.dll`) | 1.16.0 | **1.25.2** | Official release binary (not debug) |
| **libtiff** (`libtiff.dll`) | 4.0.3 | **4.7.2** | Stock image parser |
| **libmpg123** (`libmpg123.dll`) | 1.20.1 | **1.34.1** | Built with MSVC CI from official source |
| **libvorbis** (`libvorbis.dll`) | 1.3.4 | **1.3.7** | Latest stable release |
| **libwebsockets** (`websockets.dll`) | 2.1.0 | **5.1.0** | Static MSVC CI build (native Schannel TLS) + 14-function ABI shim |
| **OpenSSL** (`libcrypto-1_1` / `libssl-1_1`) | 1.1.0c | **1.1.1zh** | No longer imported by `websockets.dll` or `libcurl.dll` |

---

## Good Things to Know

- **Why cURL uses Windows Schannel:** Older versions of this pack used a MinGW cURL build that dragged in 10 extra DLLs (`libcrypto-3.dll`, `libgcc_s_dw2-1.dll`, `libwinpthread-1.dll`, etc.), which sometimes tripped Windows 11 Smart App Control. Rebuilding cURL against Schannel drops all 10 extras and gets TLS updates straight from Windows Update.
- **Shared `zlib1.dll`:** Both `libcocos2d.dll` and `libcurl.dll` import `zlib1.dll`. If you ever rebuild cURL or zlib yourself, make sure the DLL name stays `zlib1.dll` (not `z.dll`).
- **FMOD 2.03.16 (requires `ois-patcher`):** FMOD 2.02+ added a second `headerversion` parameter to `FMOD_System_Create`. Without `ois-patcher`'s runtime shim (`fix_fmod_system_create_compat`), the game still launches but audio stays silent. You **must** install this pack through `ois-patcher` (`v0.4.3-PR_0.1+`).
- **`libwebsockets` 5.1.0 & OpenSSL 1.1.1:** Neither `ois.exe` nor `ois_server.exe` imports any `WebSocket` / `SocketIO` symbols from `libcocos2d.dll` (or OpenSSL directly). `websockets.dll` is now statically built from `libwebsockets v5.1.0` with native Windows Schannel TLS behind a 14-function C ABI shim (`websockets_shim/`). As a result, `libssl-1_1.dll` and `libcrypto-1_1.dll` are no longer imported by anything in the game or this pack.
- **Not bundled on purpose:** `steam_api.dll` (Valve's binary; Steam manages its own copy) and `iconv.dll` (unused stock file, left alone).

---

## Checking File Hashes

`manifest.txt` lists the SHA-256 of every file in this pack:

```text
<scope> <sha256> <filename>
```

- `game` = copied into your Objects in Space folder
- `tool` = scripts and docs that stay in the pack folder

Both `ois-patcher` and `Patch_OIS.bat` check these hashes before and after copying. You can also check any file yourself on Windows with:

```text
certutil -hashfile "sqlite3.dll" SHA256
```

After updating any files in the pack, run `Make_Manifest.bat` (Windows) or `./make_manifest.sh` (Linux/macOS) to refresh `manifest.txt`.

---

## Steam File Verification

If you run **Properties -> Installed Files -> Verify integrity of game files** in Steam, Steam puts the 2018 DLLs back. Just re-run `ois-patcher` (or `Patch_OIS.bat`) whenever you want to reapply them.
