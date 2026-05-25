# 💣 Bomb Chase

> A fast-paced team-based Roblox game where one player holds a ticking bomb — pass it before it blows, or your team pays the price.

[![Play on Roblox](https://img.shields.io/badge/Play%20on-Roblox-00B2FF?style=for-the-badge&logo=roblox&logoColor=white)](https://www.roblox.com/games/75476224240423/BOMB-CHASE)

---

## 🎮 How It Works

1. **Queue up** at any arena in the lobby
2. Once enough players are ready, two teams are formed and teleported in
3. A **random player** starts with the bomb — they move faster but the clock is ticking
4. **Tag another player** to pass the bomb before the timer runs out
5. If the bomb **explodes on you**, the opposing team scores a point
6. **First team to 5 points wins** — survivors get XP, money, and a win streak bonus

---

## 🗺️ Arenas

Six arenas are live at a time, each with unique hazards. Maps **automatically rotate** every ~3–4 minutes between rounds.

| Arena | Hazard |
|---|---|
| 🏖️ Beach Arena | — |
| 🛣️ Road Arena | — |
| 🏰 Fort Arena | — |
| 🌋 Lava Arena | Rising lava kills on contact |
| 🏔️ Valley Arena | — |
| 🚀 Space Arena | Rotating rings |

---

## ✨ Features

- **Team matchmaking** — balanced 2v2+ queue system per arena
- **Persistent player data** — Level, XP, Wins, Kills, Streak, and Money saved via ProfileStore
- **Leveling system** — earn XP from wins, level up to unlock cosmetic colors on your nameplate
- **Shop & Inventory** — spend in-game money on cosmetic bombs
- **Collectible bombs** — dozens of bomb skins (Void, Lava, Heaven, Halloween, Christmas, and more)
- **Redeem codes** — enter codes for free rewards
- **Leaderboards** — compete globally for top Wins, Kills, Level, and Streak
- **Tutorial** — guided first-game walkthrough for new players
- **Settings** — toggle trees, shadows, studs, time of day, snow, and music
- **VIP gamepass** — animated gradient nameplate
- **Fly gamepass** — fly around the lobby

---

## 🗂️ Project Structure

```
src/
├── server/                  # Server-side scripts (ServerScriptService)
│   ├── Game.server.luau         # Core game loop — rounds, scoring, map rotation
│   ├── DataManager.server.luau  # ProfileStore data loading & migration
│   ├── Queue.server.luau        # Matchmaking & ready-up system
│   ├── Setup.server.luau        # Character setup, hitboxes, VIP handling
│   ├── ShopServer.server.luau   # Shop purchase validation
│   ├── Inventory.server.luau    # Inventory management
│   ├── AdminCommands.server.luau
│   ├── LeaderboardHandler.server.luau
│   └── Modules/
│       ├── BombModule.luau          # Bomb give/pass/explode logic
│       ├── HitboxModule.luau        # Hitbox creation & detection
│       ├── PlayerStatsModule.luau   # Stat get/set/add helpers
│       ├── QueueModule.luau         # Queue state management
│       ├── TimeoutModule.luau       # Post-death timeout system
│       ├── InventoryModule.luau
│       ├── GamblingModule.luau
│       ├── RobuxModule.luau
│       ├── TutorialModule.luau
│       └── RingRotation.luau        # SpaceArena ring logic
│
├── client/                  # Client-side scripts (StarterPlayer / StarterGui)
│   ├── StarterPlayerScripts/
│   │   ├── GameCountdown.client.luau
│   │   ├── GetBombEffects.client.luau
│   │   ├── TopBar UiHandler.client.luau
│   │   ├── WindController.client.luau   # Wind VFX (WindShake + Octree)
│   │   ├── FlyController.client.luau
│   │   ├── MoneyCounter.client.luau
│   │   └── ...
│   ├── HUD/                 # In-game HUD button scripts
│   ├── Menu/                # Main menu button scripts
│   └── ShiftLockButton/
│
└── shared/                  # Shared modules (ReplicatedStorage)
    ├── Modules/
    │   ├── BombModule.luau
    │   ├── ImpactVFX.luau
    │   ├── CraterModule.luau
    │   └── ViewportModule.luau
    └── Packages/
        ├── TopbarPlus/          # Custom topbar icon library
        └── VoxelDestruction/    # Voxel explosion effects
```

---

## 🛠️ Local Development

This project uses **[Rojo](https://rojo.space/)** to sync local files into Roblox Studio.

### Prerequisites

- [Roblox Studio](https://www.roblox.com/create)
- [Rojo](https://rojo.space/docs/v7/installation/) v7.7.0+
- The [Rojo Studio plugin](https://www.roblox.com/library/13916111004/Rojo)

### Setup

```bash
# Clone the repo
git clone https://github.com/your-username/Bomb-Chase.git
cd Bomb-Chase

# Start the Rojo sync server
rojo serve default.project.json
```

Then open `Bomb-Chase.rbxl` in Roblox Studio and click **Connect** in the Rojo plugin.

---

## 📦 Third-Party Packages

| Package | Use |
|---|---|
| [ProfileStore](https://github.com/MadStudioRoblox/ProfileStore) | Player data persistence |
| [TopbarPlus](https://github.com/1ForeverHD/TopbarPlus) | Custom topbar icons |
| [VoxelDestruction](https://devforum.roblox.com/t/voxel-destruction-module/1427334) | Bomb explosion VFX |

---

## 📄 License

This project is source-available for reference. Please do not copy or republish the game or its assets without permission.
