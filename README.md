# AthCore_Guild - Athenaeum Guild Module

Guild roster, M+ leaderboards, keystone tracking, and dungeon teleports in a single combined window.

## Features

### Guild Roster (Left Panel)
- Online guild members list with class-colored names
- Level display with zone and rank info on hover
- Right-click for Whisper or Invite to Party
- Rank summary showing online count per guild rank

### M+ Leaderboards (Right Panel)
- Three leaderboard charts: M+ Rating, Highest Key, Total Runs
- Top 3 highlighted with gold/silver/bronze medals
- Guild-wide sync via addon messages
- "My M+ Stats" section showing your personal rating, current keystone, and season best per dungeon

### Guild Keystones (Popup)
- View online guild members' current Mythic+ keystones via the `/gkeys` button
- Includes your own keystone automatically
- Sorted by key level (highest first)

### Dungeon Teleports
- Quick-access buttons for all 8 Midnight Season 1 M+ dungeon teleports
- Click to cast the teleport spell directly

## Slash Commands

- `/athguild` - Toggle the guild window
- `/gkeys` - Request and display guild keystones
- `/ath guild` - Open via AthCore (if installed)

## Modular Design

Works standalone but gains unified minimap icon, shared theme, and Z-axis window management when paired with **AthCore**.

Other modules: AthCore_Chat, AthCore_BiS, AthCore_Stats, AthCore_Notes, AthCore_EPGP.

## Installation

1. Extract to `World of Warcraft/_retail_/Interface/AddOns/AthCore_Guild/`
2. (Recommended) Also install AthCore for the unified experience
3. Reload UI or restart WoW
