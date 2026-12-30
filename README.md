<div align="center">

<!-- HERO BANNER -->
<img src="docs/daily_rewards_showcase.jpg" alt="Trending Studded Cartoon UI Pack — Live Roblox Studio Showcase" width="100%" style="border-radius:14px;" />

<br />

# ⚡ Trending Studded Cartoon UI Pack
### **Zero-Lag · Glass-Studded · Drop-In Luau UI System for Roblox**

*Five trending simulator windows, a full 7-system UI kit, 7 custom transparent cartoon icons with idle & hover effects, and an Owner-locked English Admin Panel — engineered without a single `CanvasGroup` or `RenderStepped` loop.*

<br />

[![Platform](https://img.shields.io/badge/Platform-Roblox_Studio-00A2FF?style=for-the-badge&logo=roblox&logoColor=white)](https://create.roblox.com/)
[![Language](https://img.shields.io/badge/Language-Luau-2C2D72?style=for-the-badge&logo=lua&logoColor=white)](https://luau.org/)
[![Zero Lag](https://img.shields.io/badge/CanvasGroup-0_Used-22C55E?style=for-the-badge)](#performance--zindex-contract)
[![Icons](https://img.shields.io/badge/Custom_Icons-18_Transparent_PNGs-F59E0B?style=for-the-badge)](#custom-cartoon-icon-library)
[![Templates](https://img.shields.io/badge/Blank_Templates-54_PNGs-EC4899?style=for-the-badge)](#-blank-ui-templates-pack)
[![Guide](https://img.shields.io/badge/Design_Guide-7--Page_PDF-7C3AED?style=for-the-badge)](docs/Studded_Cartoon_UI_Theme_Guide.pdf)
[![License](https://img.shields.io/badge/License-MIT-111827?style=for-the-badge)](LICENSE)

<br />

[✨ Showcase](#-visual-showcase) · [🚀 Install in 60s](#-install-in-60-seconds) · [🏗️ Architecture](#️-system-architecture) · [🎨 Design Tokens](#-color-token-matrix) · [🧩 Icon Library](#-custom-cartoon-icon-library) · [⌨️ Hotkeys](#️-hotkey--panel-map) · [📘 PDF Guide](docs/Studded_Cartoon_UI_Theme_Guide.pdf)

</div>

---

## ✨ Visual Showcase

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/daily_rewards_showcase.jpg" alt="Daily Rewards Glass-Studded Window" width="100%" />
      <br /><sub><b>Trending Glass-Studded Pack</b> — <code>DAILY</code>, <code>SETTINGS</code>, <code>GIFT</code>, <code>CONFIRM</code>, <code>REBIRTH</code></sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/ui_kit_modal.jpg" alt="7-System Cartoon UI Kit Modal" width="100%" />
      <br /><sub><b>7-System Cartoon UI Kit</b> — Rarity cards, XP/HP/EN bars, toggles, tabs &amp; slider</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/icons_preview.png" alt="13 Custom Cartoon Icons" width="100%" />
      <br /><sub><b>13 Custom 256×256 PNG Icons</b> — Anti-aliased transparent cutouts, zero fringe</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/admin_panel_preview.jpg" alt="Studded Admin Panel" width="100%" />
      <br /><sub><b>English Admin Panel</b> — Rate-limited, Creator-only, lightweight Fly &amp; Announcements</sub>
    </td>
  </tr>
</table>

---

## 🔥 Why This Pack Hits Different

| Typical Free Roblox UI Kits | ⚡ Trending Studded Cartoon UI Pack |
|---|---|
| Heavy `CanvasGroup` transparency & blur causing mobile FPS drops | **0 `CanvasGroup` instances** — crisp layered `Frame` / `ImageLabel` studs |
| `RenderStepped` loops spinning gradients every frame | **Event-driven `TweenService`** — idle CPU usage stays near zero |
| Broken `ZIndex` where text hides behind button backgrounds | **Deterministic `ZIndexBehavior.Global`** layering contract |
| Hard-coded, unsearchable, messy Explorer hierarchies | **Pure Luau drop-in modules** — copy, paste, press Play |
| Mixed languages or unvalidated Admin RemoteEvents | **100% English**, rate-limited, Creator-locked server validation |

---

## 📦 What's Inside

```text
Trending_Studded_UI_Pack/
├── TrendingStuddedPackClient.luau   # 5-panel Glass-Studded pack (Daily, Settings, Gift, Confirm, Rebirth)
├── CartoonIconButtonsClient.luau    # 7 custom cartoon icon buttons + sheen sweep, bob, spin & popups
├── CartoonUIKitClient.luau          # 7-system showcase kit (rarity cards, bars, toggles, slider, 3D tag)
├── BirthdayAdminClient.luau         # Side-menu Admin Panel (MAIN | WEATHER 5 AM Blue Hour | ANNOUNCE)
├── BirthdayAdminServer.luau         # Timed server-wide 5 AM Blue Hour + Creator-locked admin handler
├── BirthdayWindowManager.luau       # Mutual-exclusion modal manager (watches ScreenGui.Enabled)
├── MainHUDJuiceClient.luau          # UIScale bounce, tilt, spinning Settings gear & pulsing VIP badge
├── CozyAdminClient.luau             # Compact English Admin Panel UI (F2 / right-side ADMIN button)
├── CozyAdminServer.luau             # Rate-limited, Creator-only server handler + auto RemoteEvent
├── PixelAdminKit.rbxm               # Bonus drop-in Roblox Studio model
├── icons/                           # 18 crisp 256×256 transparent PNGs ready to re-upload
│   ├── coin.png   · shop.png    · inventory.png · weapons.png · tasks.png
│   ├── settings.png · special.png · gems.png    · gift.png    · rebirth.png
│   ├── codes.png  · spin.png    · vip.png       · group.png   · cash_stack.png
│   └── clock.png  · egg.png     · index_book.png
├── templates/                       # 43 blank glossy, studded & event UI PNG templates
│   ├── buttons/                     # 8 slanted cartoon button bases (red→pink)
│   ├── banners/                     # 4 wide slanted banner pills (red, gold, cyan, green)
│   ├── panels/                      # 4 glass-studded window frames (cyan, purple, green, dark)
│   ├── badges/                      # 4 status badges (!, +, check, red dot)
│   ├── event_ui/                    # 10 striped headers, tabs, gloss-slash pills & toggles
│   ├── profile_group/               # 13 Profile & Group Reward templates (stat bars, 3D buttons, chips, ring)
│   └── admin/                       # 11 Admin Panel frames, announce banner & 7 action buttons
├── references/                      # 7 layout reference screenshots + placement guide README
│   └── admin/                       # Live Admin Panel & broadcast banner references
└── docs/
    ├── Studded_Cartoon_UI_Theme_Guide.pdf   # 7-page editorial design system + templates & AI prompts
    ├── daily_rewards_showcase.jpg
    ├── ui_kit_modal.jpg
    ├── icons_preview.png
    └── admin_panel_preview.jpg
```

---

## 🏗️ System Architecture

```mermaid
flowchart LR
    subgraph Client["StarterPlayer → StarterPlayerScripts"]
        A["TrendingStuddedPackClient<br/>(F6 · 5 Glass Panels)"]
        B["CartoonIconButtonsClient<br/>(H · 7 Icons + Effects)"]
        C["CartoonUIKitClient<br/>(F4 · 7 Systems + 3D Tag)"]
        D["CozyAdminClient<br/>(F2 · Admin UI + Fly)"]
    end

    subgraph Shared["ReplicatedStorage"]
        R(("CozyAdminRemote<br/>RemoteEvent"))
    end

    subgraph Server["ServerScriptService"]
        S["CozyAdminServer<br/>(Rate Limit + Creator Lock)"]
    end

    subgraph Assets["Roblox Asset IDs"]
        T["Studs Tile<br/>6927295847"]
        I["7 Cartoon PNG Icons"]
    end

    D -- "SPEED / HEAL / TP / ANNOUNCE" --> R
    R -- "Validated Execution" --> S
    S -- "ANNOUNCE_SHOW" --> R
    R -- "Banner Broadcast" --> D

    T -.-> A & C & D
    I -.-> B
```

---

## 🚀 Install in 60 Seconds

<details open>
<summary><b>Step 1 — Client UI Scripts</b> (<code>StarterPlayer → StarterPlayerScripts</code>)</summary>

Create a **`LocalScript`** for each file you want and paste its contents:
1. `TrendingStuddedPackClient.luau` — 5-panel Glass-Studded Cyan/Purple pack
2. `CartoonIconButtonsClient.luau` — 7 animated cartoon icon buttons + currency bar
3. `CartoonUIKitClient.luau` — Full 7-system UI showcase modal + 3D `BillboardGui` / `Highlight`
4. `BirthdayAdminClient.luau` — Side-menu Admin Panel (`MAIN` | `WEATHER` | `ANNOUNCE`, *requires `BirthdayAdminServer.luau`*)
5. `BirthdayWindowManager.luau` — Mutual-exclusion modal manager (zero overlapping windows)
6. `MainHUDJuiceClient.luau` — Snappy bounce, hover tilt, spinning gear & pulsing `VIP` badge
7. `CozyAdminClient.luau` — Compact Admin Panel client *(requires `CozyAdminServer.luau`)*

</details>

<details>
<summary><b>Step 2 — Admin Server Script</b> (<code>ServerScriptService</code>)</summary>

Create a **`Script`** named `CozyAdminServer` and paste `CozyAdminServer.luau`.
- Automatically creates `ReplicatedStorage.CozyAdminRemote` on startup.
- Locked to **`game.CreatorId`** in live servers *(enabled in Studio for testing)*.
- Add trusted teammates inside `EXTRA_ADMINS` at the top of the script.

</details>

<details>
<summary><b>Step 3 — Re-Upload Icons (Optional, Recommended for Teams)</b></summary>

The scripts already include working uploaded `rbxassetid://` IDs. If you want your own group/account to own the icons:
1. Upload the 7 PNGs inside [`icons/`](icons) via **Creator Dashboard → Creations → Development Items → Decals/Images**.
2. Replace the IDs inside the `ICONS` table at the top of `CartoonIconButtonsClient.luau`.

</details>

---

## ⌨️ Hotkey & Panel Map

| Hotkey | Trigger | Action | Script |
| :---: | :---: | :--- | :--- |
| <kbd>F6</kbd> | Top pill bar | Open / close **Daily Rewards, Settings, Gift, Confirm, Rebirth** | `TrendingStuddedPackClient.luau` |
| <kbd>H</kbd> | Always-on HUD | Toggle the **7-icon cartoon button cluster** & coin bar | `CartoonIconButtonsClient.luau` |
| <kbd>F4</kbd> | `UI KIT !` | Open / close the **7-system Cartoon UI Kit modal** | `CartoonUIKitClient.luau` |
| <kbd>G</kbd> / <kbd>F5</kbd> | `SHOW TOAST` | Trigger the **LEVEL UP!** toast banner + `+100 $` popup | `CartoonUIKitClient.luau` |
| <kbd>F2</kbd> | `ADMIN` | Open / close the **English Admin Panel** *(Creator / Studio only)* | `CozyAdminClient.luau` |

---

## 🎨 Color Token Matrix

Every component uses a consistent **bright-top → saturated-bottom** two-stop gradient framed by a chunky rounded black `UIStroke`:

| Component | Top Stop | Bottom Stop | Visual Preview |
| :--- | :---: | :---: | :--- |
| **Daily / Cyan Ribbon** | `#62E4FF` | `#1C8AE8` | ![](https://img.shields.io/badge/62E4FF-→_1C8AE8-1C8AE8?style=flat-square&color=62E4FF&labelColor=1C8AE8) |
| **Gift / Magenta Header** | `#F876FF` | `#9420E0` | ![](https://img.shields.io/badge/F876FF-→_9420E0-9420E0?style=flat-square&color=F876FF&labelColor=9420E0) |
| **Shop Primary Banner** | `#FF9AA8` | `#E6193B` | ![](https://img.shields.io/badge/FF9AA8-→_E6193B-E6193B?style=flat-square&color=FF9AA8&labelColor=E6193B) |
| **Coin / Legendary Gold** | `#FFEC68` | `#EE7E16` | ![](https://img.shields.io/badge/FFEC68-→_EE7E16-EE7E16?style=flat-square&color=FFEC68&labelColor=EE7E16) |
| **Health / Claim Green** | `#7AF862` | `#2AB234` | ![](https://img.shields.io/badge/7AF862-→_2AB234-2AB234?style=flat-square&color=7AF862&labelColor=2AB234) |
| **Inventory Peach** | `#FFF4D6` | `#F5A352` | ![](https://img.shields.io/badge/FFF4D6-→_F5A352-F5A352?style=flat-square&color=FFF4D6&labelColor=F5A352) |
| **Settings Sky Blue** | `#A8F0FF` | `#4C7BFF` | ![](https://img.shields.io/badge/A8F0FF-→_4C7BFF-4C7BFF?style=flat-square&color=A8F0FF&labelColor=4C7BFF) |
| **Special Moves Lime** | `#FFF6D1` | `#D9F27E` | ![](https://img.shields.io/badge/FFF6D1-→_D9F27E-D9F27E?style=flat-square&color=FFF6D1&labelColor=D9F27E) |
| **Dark Modal Surface** | `#3A3C54` | `#222234` | ![](https://img.shields.io/badge/3A3C54-→_222234-222234?style=flat-square&color=3A3C54&labelColor=222234) |

---

## 🧩 Custom Cartoon Icon Library

| Preview | Name | File | Asset ID | Built-in Effect |
| :---: | :--- | :--- | :--- | :--- |
| <img src="icons/coin.png" width="44" /> | **Coin** | [`icons/coin.png`](icons/coin.png) | `rbxassetid://111081875098635` | Gentle rock + green `+` popup |
| <img src="icons/shop.png" width="44" /> | **Shop** | [`icons/shop.png`](icons/shop.png) | `rbxassetid://131585394889145` | Gloss sheen sweep + pulsing `!` |
| <img src="icons/inventory.png" width="44" /> | **Inventory** | [`icons/inventory.png`](icons/inventory.png) | `rbxassetid://111425547981425` | Hover tilt + icon hop |
| <img src="icons/weapons.png" width="44" /> | **Weapons** | [`icons/weapons.png`](icons/weapons.png) | `rbxassetid://79705289333343` | Hover tilt + icon hop |
| <img src="icons/tasks.png" width="44" /> | **Tasks** | [`icons/tasks.png`](icons/tasks.png) | `rbxassetid://94723286387666` | Hover tilt + icon hop |
| <img src="icons/settings.png" width="44" /> | **Settings** | [`icons/settings.png`](icons/settings.png) | `rbxassetid://86595996583837` | Smooth 360° continuous spin |
| <img src="icons/special.png" width="44" /> | **Special Moves** | [`icons/special.png`](icons/special.png) | `rbxassetid://112638109966958` | Floating idle bob |
| <img src="icons/gems.png" width="44" /> | **Gems** | [`icons/gems.png`](icons/gems.png) | `rbxassetid://98694643726800` | Bonus giveaway icon |
| <img src="icons/gift.png" width="44" /> | **Gift** | [`icons/gift.png`](icons/gift.png) | `rbxassetid://118606709876532` | Bonus giveaway icon |
| <img src="icons/rebirth.png" width="44" /> | **Rebirth** | [`icons/rebirth.png`](icons/rebirth.png) | `rbxassetid://124439099188098` | Bonus giveaway icon |
| <img src="icons/codes.png" width="44" /> | **Codes** | [`icons/codes.png`](icons/codes.png) | `rbxassetid://80522199510092` | Bonus giveaway icon |
| <img src="icons/spin.png" width="44" /> | **Spin Wheel** | [`icons/spin.png`](icons/spin.png) | `rbxassetid://121315388696887` | Bonus giveaway icon |
| <img src="icons/vip.png" width="44" /> | **VIP Crown** | [`icons/vip.png`](icons/vip.png) | `rbxassetid://111932772853292` | Bonus giveaway icon |
| <img src="icons/group.png" width="44" /> | **Group / Team** | [`icons/group.png`](icons/group.png) | *Upload to own* | Original vector PNG |
| <img src="icons/cash_stack.png" width="44" /> | **Cash Stack** | [`icons/cash_stack.png`](icons/cash_stack.png) | *Upload to own* | Original vector PNG |
| <img src="icons/clock.png" width="44" /> | **Playtime Clock** | [`icons/clock.png`](icons/clock.png) | *Upload to own* | Original vector PNG |
| <img src="icons/egg.png" width="44" /> | **Spotted Egg** | [`icons/egg.png`](icons/egg.png) | *Upload to own* | Original vector PNG |
| <img src="icons/index_book.png" width="44" /> | **Index Book** | [`icons/index_book.png`](icons/index_book.png) | *Upload to own* | Original vector PNG |

---

## 🎁 Blank UI Templates Pack

Need custom buttons or windows for your own game? Drop any icon or text right onto these **43 blank transparent PNG templates** in Photoshop, Photopea, Canva, Figma, or Roblox Studio:

<div align="center">
  <img src="docs/templates_preview.png" alt="20 Blank Cartoon & Glass-Studded UI Templates" width="100%" />
  <br /><br />
  <img src="docs/event_templates_preview.png" alt="10 Original Event / Quest / Settings UI Templates" width="100%" />
  <br /><br />
  <img src="docs/profile_group_preview.png" alt="13 Profile & Group Reward Templates + 5 Original Icons" width="100%" />
</div>

| Category | Folder | Count | What's Included |
| :--- | :--- | :---: | :--- |
| **Slanted Buttons** | [`templates/buttons/`](templates/buttons) | `8` | Glossy studded skewed bases (`red`, `orange`, `yellow`, `green`, `cyan`, `blue`, `purple`, `pink`) |
| **Wide Banners** | [`templates/banners/`](templates/banners) | `4` | Slanted pill banners (`red`, `gold`, `cyan`, `green`) |
| **Glass Windows** | [`templates/panels/`](templates/panels) | `4` | Semi-transparent studded windows with ribbon headers (`cyan`, `purple`, `green`, `dark`) |
| **Status Badges** | [`templates/badges/`](templates/badges) | `4` | Chunky glossy alert (`!`), add (`+`), checkmark (`✓`), and red dot badges |
| **Event / Quest / Settings** | [`templates/event_ui/`](templates/event_ui) | `10` | 4 diagonal-stripe headers (`red`, `orange`, `cyan`, `gold`), active/inactive pill tabs, gloss-slash `CLAIM` / `LOCKED` pills & sleek dark `ON`/`OFF` toggles |
| **Profile & Group Reward** | [`templates/profile_group/`](templates/profile_group) | `13` | Green studded header, gold avatar ring, 5 glossy stat bars (`green`, `orange`, `blue`, `cyan`, `purple`), 3 thick-lipped 3D CTA buttons & 3 reward chips |
| **Admin Panel Pack** | [`templates/admin/`](templates/admin) | `11` | Complete dark studded panel frame, header, body, purple-to-cyan announce banner & 7 action button bases ([live refs](references/admin/README.md)) |

> 👀 Not sure which template goes where? Check the **[`references/` placement guide](references/README.md)** with 7 annotated layout screenshots!

---

## ⚙️ Performance & ZIndex Contract

```text
Layer z + 3  →  Stroked Typography  (GothamBlack · UIStroke Contextual)
Layer z + 2  →  Top Candy Sheen     (White Frame · Transparency 0.72)
Layer z + 1  →  Studded Gradient    (rbxassetid://6927295847 · UIGradient)
Layer z      →  Interactive Button  (TextButton · UIStroke Border · UICorner)
```

| Interaction | Target Property | Duration | Easing |
| :--- | :--- | :---: | :--- |
| **Hover Enter** | `UIScale → 1.06–1.07` | `0.15s–0.16s` | `Back.Out` |
| **Press Down** | `UIScale → 0.90–0.91` | `0.07s` | `Quad.Out` |
| **Modal Open** | `UIScale 0.65 → 1.0` | `0.24s–0.26s` | `Back.Out` |
| **Modal Close** | `UIScale 1.0 → 0.65` | `0.14s` | `Quad.In` |
| **Toast Banner** | `Y: -70 → +42 px` | `0.32s` | `Back.Out` |
| **Floating Popup** | `Y: -56 px` + Fade | `0.95s–1.0s` | `Quad.Out` |
| **Progress Bar** | `Fill.Size` width | `0.28s` | `Back.Out` |

---

<div align="center">

### 📘 Want the Printable Design System & AI Prompt Library?
Open **[`docs/Studded_Cartoon_UI_Theme_Guide.pdf`](docs/Studded_Cartoon_UI_Theme_Guide.pdf)** — 7 full pages of dark-cover editorial polish, color swatches, embedded icon previews, all 43 blank templates, motion specs, and copy-paste prompts.

<br />

<sub>Built with care by <b>Project-Nikhil</b> · Licensed under the <a href="LICENSE">MIT License</a> · ⭐ Star this repo if it leveled up your Roblox UI!</sub>

</div>
