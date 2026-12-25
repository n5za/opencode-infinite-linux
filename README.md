# OpenCode Infinite — Linux (ready-to-run)

> Welcome 👋 — by [n5za](https://github.com/n5za)

Ready-to-run Linux setup for **OpenCode Infinite Desktop** — the OpenCode desktop app with built-in **Infinite** (auto IP rotation / WARP proxy modes) so free-model limits don’t stop your work.

This repo gives you an **easy 1-command install** that downloads the official Linux builds from upstream and sets everything up.

- Upstream project: https://gitlab.com/jekooo/opencode-infinite

## ✅ What you get

- **OpenCode Infinite Desktop (AppImage)** — full desktop UI with the Infinite bar:
  - `Auto / WARP / Tor / Proxy / SOCKS5 / Psiphon / Lantern / URnetwork / Mullvad / Windscribe / None`
  - **Status**, **Change IP**, **Auto-rotate**, **Settings**
- **OpenCode Infinite Rune** — native portable Linux build (no Electron).

**How Infinite works:** when a free-model rate/usage limit is hit, it rotates the exit IP and continues automatically (Auto tries WARP → Psiphon → Lantern). Auto-rotate is ON by default.

## 🚀 Install (easy, Bash)

```bash
git clone https://github.com/n5za/opencode-infinite-linux.git
cd opencode-infinite-linux
bash scripts/install.sh
```

One-liner (does the same):

```bash
curl -fsSL https://raw.githubusercontent.com/n5za/opencode-infinite-linux/main/scripts/install.sh | bash
```

The installer will:
- download the official Linux release (AppImage + Rune) to `~/Applications/OpenCodeInfinite/`
- verify the AppImage SHA512 against the official manifest
- install the desktop launcher + icon (menu entry: **OpenCode Infinite**)

## ▶️ Run / Enter

- Open your app menu and launch **OpenCode Infinite**  
  *(or run it directly)*:
```bash
~/Applications/OpenCodeInfinite/OpenCode-Infinite-2.65.0.AppImage
```

Inside the app: pick **Auto** (or **WARP**), keep **Auto-rotate ON**, then use OpenCode normally.  
Use **Status / Change IP** to confirm the exit IP changes. When the free limit is reached, Infinite rotates the IP and resumes.

## 🧪 Verified

Tested on Arch Linux (Hyprland): app launches, WARP/builtin proxy connects (`warp=on`), `opencode/big-pickle` responds, and the Infinite auto-rotate/rate-limit recovery flow is enabled.

## Notes

- Config/state: `~/.config/ai.opencode.desktop/` (`infinite.json`, tokens, logs).
- Built-in WARP uses the bundled wireproxy (no system `warp-cli` needed).
- Don’t run Electron + Rune with WARP at the same time (they share ports).
- For Tor mode on Arch: `sudo pacman -S --needed tor`

## Credits

Upstream: [jekooo/opencode-infinite](https://gitlab.com/jekooo/opencode-infinite) (GPLv3).  
Linux convenience installer by [n5za](https://github.com/n5za).
