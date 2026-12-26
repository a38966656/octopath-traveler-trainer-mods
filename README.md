# Octopath Traveler Trainer, Cheats & Mods (PC / Steam)

A Windows PC **trainer, mod menu, and live item/stat editor for Octopath Traveler (Steam)** with **48+ built-in cheats and 3 custom panels** (Boss Challenges, 509-Item Spawner, and Character Editor) powered by **[Hexinton Mod](https://www.hexinton.com)**.

Attach directly to the Steam PC build of *Octopath Traveler* without hunting down outdated Cheat Engine tables or hex-editing saves. Toggle **One-Hit Kills**, **Enemy Shields at 1**, **H'aanit's Hidden Superboss Summons**, **100x Leaves/EXP/JP Multipliers**, and **All 509 Items** live in-game.

[![Octopath Traveler PC trainer and mods showcase thumbnail showing H'aanit summoning Runestorm Darkness superboss with Hexinton Mod menu](assets/thumbnail.jpg)](https://youtu.be/9sy3m1X7nKA)

- **Watch Live Demo:** [Summoning Hidden Superbosses at Lv.1 in Octopath Traveler (YouTube)](https://youtu.be/9sy3m1X7nKA)
- **Official Octopath Traveler Mod Page (Hexinton Mod):** https://hexinton.com/mods/e8fa29fe-c2ba-4054-8e1d-485b92aad146
- **Hexinton Mod Home:** https://www.hexinton.com
- **Discord Support & Mod Requests:** https://discord.gg/fpJQhEbtHB
- **Supported Game:** [Octopath Traveler on Steam (AppID 921570)](https://store.steampowered.com/app/921570/OCTOPATH_TRAVELER/)

---

## Table of Contents

- [Compatibility Matrix](#compatibility-matrix)
- [Features Overview](#features-overview)
- [Installation and Usage](#installation-and-usage)
- [Documentation](#documentation)
- [Frequently Asked Questions](#frequently-asked-questions)
- [Package Source Code](#package-source-code)

---

## Compatibility Matrix

| Property | Supported Configuration |
|---|---|
| **Game Title** | Octopath Traveler |
| **Platform / Store** | Steam PC (`AppID 921570`) |
| **Operating System** | Windows 10 / Windows 11 (64-bit) |
| **Game Mode** | Offline Single-Player |
| **Dependencies** | None (no Cheat Engine or `.pak` loader required) |
| **Runtime** | [Hexinton Mod](https://www.hexinton.com) Desktop App |

---

## Features Overview

| Category | Feature | What It Does In-Game |
|---|---|---|
| **Combat Cheats** | **One-Hit Kills** | Defeat standard enemies and chapter bosses in a single hit. |
| **Combat Cheats** | **Enemy Shields at 1** | Break any enemy or boss shield on the first weakness hit. |
| **Combat Cheats** | **H'aanit's Boss Skills** | Unlock and summon hidden endgame superbosses (`Dragon`, `Winnehild, Warbringer`, `Dreisang, the Archmagus`, `Balogar, the Runeblade`, `Steorra, Starseer`) directly in battle. |
| **Combat Cheats** | **Unlimited H'aanit Summons** | Keep infinite summon charges for captured beasts and superbosses. |
| **Combat Cheats** | **Reduce Duel Opponent HP to 1** | Win Olberic Challenge and H'aanit Provoke duels in one turn. |
| **Combat Cheats** | **Enemies Cannot Cast Spells** | Stop enemy casters and bosses from casting magic. |
| **Custom Editor** | **Add Items (All 509 Items)** | Searchable spawner for all `509` items, plus one-click bulk buttons for **all 192 weapons**, **all 177 equipment pieces**, and alchemic materials. |
| **Custom Editor** | **Character Editor** | Live editor for Level (`1–99`), EXP, JP, and stats for every traveler. |
| **Custom Editor** | **Boss Challenges (77 Bosses)** | Load and fight any of the game's `77` bosses from a free-roaming map without replaying story chapters. |
| **Economy & EXP** | **Battle EXP / JP / Money Multipliers** | Customize combat multipliers freely (up to `100x` Money Gain Multiplier) or reset back to defaults anytime. |
| **Economy & EXP** | **No Money Spending & Min Item Qty** | Buy shop gear without losing Leaves and lock minimum consumable counts. |

---

## Installation and Usage

1. Download the **[Octopath Traveler Trainer on Hexinton Mod](https://hexinton.com/mods/e8fa29fe-c2ba-4054-8e1d-485b92aad146)** for Windows 10 or Windows 11.
2. Search for **Octopath Traveler** in the Hexinton Mod game library.
3. Click **Play** (or launch *Octopath Traveler* through Steam first; the trainer attaches automatically).
4. Load into your save file, then toggle cheats or open the **Add Items**, **Character Editor**, or **Boss Challenges** panels while playing.

---

## Documentation

Detailed guides and release notes hosted directly in this repository:

- [Boss Summons, 509-Item Spawner & Custom Editors Guide](docs/boss-summons-and-items.md) — Walkthrough for H'aanit's superboss summons, Boss Challenges (77 encounters), bulk weapons/armor spawning, and safe multiplier setups.
- [Troubleshooting & Save Safety](docs/troubleshooting.md) — Fixes for game attachment, Steam PC compatibility, and backing up your local saves.
- [Changelog](CHANGELOG.md) — Release history and package updates.

---

## Frequently Asked Questions

### Does this Octopath Traveler trainer work on the Steam PC version?
Yes. All 48+ cheats and the 3 custom editors are built and tested on the Steam PC edition of *Octopath Traveler* (`AppID 921570`).

### Do I need Cheat Engine to use these Octopath Traveler mods?
No. Everything runs inside **[Hexinton Mod](https://www.hexinton.com)** with hotkeys, search panels, and automatic updates — no manual `.CT` table setup needed.

### Can H'aanit really summon hidden endgame bosses early in the game?
Yes. Turning on **H'aanit's Boss Skills** adds hidden endgame bosses (including Winnehild, Dreisang, Balogar, Steorra, and Dragon) directly into H'aanit's in-battle Summon Beast menu, as shown in the [YouTube showcase](https://youtu.be/9sy3m1X7nKA).

### Is it safe for my save file?
This trainer is built strictly for offline single-player PC play. Make a quick manual save in a separate slot before bulk-spawning all 509 items or editing traveler levels.

---

## Package Source Code

Open-source Lua scripts, Cheat Engine Auto-Assembler (`.cea`) modules, and item catalogs included in this repository:

- **Studio Manifest:** [`packages/octopath-traveler.studio/manifest.json`](packages/octopath-traveler.studio/manifest.json)
- **Field Commands & Auxiliary Engine:** [`packages/octopath-traveler.field-commands/auxiliary-core.lua`](packages/octopath-traveler.field-commands/auxiliary-core.lua), [`Field-Commands-v3.cea`](packages/octopath-traveler.field-commands/Field-Commands-v3.cea)
- **Inventory & Bulk Item Spawner (`509` Items / `192` Weapons / `177` Equipment):** [`packages/octopath-traveler.inventory/inventory.lua`](packages/octopath-traveler.inventory/inventory.lua), [`bulk.lua`](packages/octopath-traveler.inventory/bulk.lua), [`add-item.cea`](packages/octopath-traveler.inventory/add-item.cea), [`all-weapons.cea`](packages/octopath-traveler.inventory/all-weapons.cea), [`all-equipment.cea`](packages/octopath-traveler.inventory/all-equipment.cea), [`all-materials.cea`](packages/octopath-traveler.inventory/all-materials.cea), [`valid-items.json`](packages/octopath-traveler.inventory/valid-items.json)
