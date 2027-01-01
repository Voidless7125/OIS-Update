# Objects in Space — Updated 32-Bit DLLs (OIS-Update)

A community-maintained set of newer 32-bit DLLs for *Objects in Space*. The game shipped in 2018 with older runtime libraries, and this pack swaps in newer, cleaner builds where we can — without needing the game's source code.

> **Tip:** The easiest way to install these is through [**ois-patcher**](https://github.com/l33way/ois-patcher) (or the [pre-release fork](https://github.com/Voidless7125/ois-patcher)), which applies these DLLs alongside the bugfixes, backs up your originals, and lets you undo everything anytime.

---

## What's Inside

- Newer 32-bit builds of **FMOD (2.03.16)**, **SQLite (3.55.0)**, **cURL (8.21.0, Schannel)**, **zlib (1.3.2)**, **OpenAL Soft (1.25.2)**, **libtiff (4.7.2)**, **libmpg123 (1.33.7)**, **libvorbis (1.3.7)**, and **libwebsockets (2.4.2)**.
- **No extra MinGW runtime clutter:** `libcurl.dll` is built against Windows' built-in TLS (Schannel), so the 10 extra MinGW/OpenSSL DLLs from older releases are gone.
- **Note on FMOD 2.03.16:** FMOD 2.02+ changed `FMOD_System_Create` to take a `headerversion` argument. If you're using `ois-patcher` (v0.4.3-PR_0.1+), its runtime shim handles this automatically so audio works right out of the box!
- Every file is checked against `manifest.txt` (SHA-256) before and after copying.

See [SECURITY.md](SECURITY.md) for the full version table and notes on what's included or left alone.

---

## How to Install

Run [**ois-patcher**](https://github.com/l33way/ois-patcher) (or its GUI launcher `ois_launcher.py`). It finds your game install, backs up your original DLLs, checks every file against `manifest.txt` (SHA-256), and lets you undo everything anytime.

*(If you run Steam's **Verify integrity of game files**, Steam puts the 2018 DLLs back — just re-run `ois-patcher` to reapply.)*

---

## Community & Support

This is a hobby project by players, for players — not an official Flat Earth Games release.
If you run into crashes, audio quirks, or install issues, drop by the [Steam discussion thread](https://steamcommunity.com/app/824070/discussions/0/573795849686060451/) or open an issue on [GitHub](https://github.com/l33way/ois-patcher/issues).
