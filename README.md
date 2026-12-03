# AWTRIX NG Christmas Native App

A native **Berry** app for **AWTRIX NG** (Ulanzi TC002 52×16 & TC001 32×8 / ESP32 LED matrices) that counts down to Christmas, transitions to a live `HH:MM:SS` timer on Christmas Eve, lights up an animated Christmas tree with falling snow and presents, and scrolls festive humor on Christmas Day.

> **[Launch Live Interactive Preview in Browser →](https://gosieg.github.io/awtrix-ng-christmas/)** (switch modes, toggle 52×16 / 32×8, and test the Select button)

## Previews

| Days Countdown | Animated Tree Scene | Christmas Day |
| :---: | :---: | :---: |
| ![Days Countdown](docs/previews/countdown.gif) | ![Tree Scene](docs/previews/tree.gif) | ![Christmas Day](docs/previews/xmas_day.gif) |

## Features

- **Automatic Countdown & Auto-Hide Off-Season:** Uses `should_show()` to stay out of your clock rotation outside the holiday window (default `25` days before December 25), working offline for any year including leap years.
- **Countdown Mode (Dec 1–24):** Alternates every 10 seconds between a clean, static countdown (`24 DAYS` / `CHRISTMAS`, or a live `HH:MM:SS` countdown to midnight on Christmas Eve) and a full-screen animated Christmas tree scene with falling snow, presents, a snowman, and twinkling ornaments.
- **Christmas Day Celebration (Dec 25):**
  - **Phase 1 — Animated Christmas Tree:** Sequentially lights up twinkling multicolored ornaments under a glowing golden star with gently falling snow.
  - **Phase 2 — Holiday Humor:** Pairs an animated mini Christmas tree on the left with a `DEC 25` fairy-light header and rotating Christmas one-liners scrolling across the right.
- **Interactive Naughty-or-Nice Check & Controls:** Press **Select** (middle button) to open a `<COAL | NICE>` self-report—press **Left** for a cheeky "Plot Twist: Still on the Nice List!" gag or **Right** for a classic Nice List badge! Outside the game, **Left** / **Right** cycle messages (or toggle Countdown ↔ Tree scene). The rotary **Knob** stays global.
- **Dual Resolution Support:** Tailored layouts for both **52×16** (Ulanzi TC002) and **32×8** (Ulanzi TC001) matrices.

## Installation

1. Open your AWTRIX NG **Web UI** (`http://<your-clock-ip>`).
2. Go to the **Apps / Scripts** editor and create a new script named `christmas`.
3. Paste the contents of [`christmas.be`](christmas.be) and save.
4. Click the **gear icon (⚙)** next to the **Christmas** app in the Apps tab to configure:
   - **Countdown days before Dec 25:** How many days before Christmas the app enters rotation (default `25`).
   - **Live HH:MM:SS timer on Christmas Eve:** Show a live countdown to midnight on December 24 (default `true`).
   - **Test mode (0=auto, 1=days, 2=eve, 3=xmas):** Preview any mode immediately without waiting for the date!
   - **Always show (off-season preview):** Keep the app in rotation year-round.
