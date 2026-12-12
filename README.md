# convene-import

Scripts that find your Wuthering Waves **Convene Record URL** on your own computer, so you can paste it into Convene to import your pull history.

Both scripts are copies of [WuWa Tracker's import scripts](https://github.com/wuwatracker/wuwatracker), with a small change described in [NOTICE.md](NOTICE.md).

## Use it

1. Open your Convene History in game once, then close it.
2. Run the command for your system.
3. The URL is printed and copied to your clipboard. Paste it into Convene.

**Windows (PowerShell):**

```powershell
iwr -UseBasicParsing -Headers @{"User-Agent"="Mozilla/5.0"} https://raw.githubusercontent.com/convene-lab/convene-import/v1.0.0/import.ps1 | iex
```

**Linux / macOS (bash):**

```bash
curl -fsSL https://raw.githubusercontent.com/convene-lab/convene-import/v1.0.0/import.sh | bash
```

Read the script before you run it. They are short, and the version in the command is pinned to a release tag.

**Android (Termux + Shizuku):**

Start Shizuku, and have `rish` and `rish_shizuku.dex` in your Termux home folder. Download `android.sh`, then run:

```bash
bash android.sh
```

It reads the game's `Client.log` through Shizuku and falls back to `logcat`. It makes no network requests. Set `RISH=/path/to/rish` if yours is elsewhere, or pass a `Client.log` path as the first argument.

## What the scripts do

- Look for `Client.log` and `debug.log` in common install locations, the registry (Windows), Steam, Wine, Lutris, and bottle folders.
- Decode `Client.log` locally and print the newest Convene Record URL.
- Make **no network requests**, except the Windows "retry as Administrator" step, which downloads `import.ps1` from this repository again.

On Windows the script can, only after asking you:

- remove a setting from `Engine.ini` that stops the game from writing logs (a `.backup` copy is saved first);
- remove permission rules that block reading `Client.log`;
- restart itself as Administrator.

## Licenses

- `import.ps1`: GPL-3.0. See `LICENSES/GPL-3.0.txt`.
- `android.sh`: MIT, same terms as `import.sh`.
- `import.sh`: MIT. The license text is in the header of the file.
