# Roblox Hide and Seek

A complete starter game for Roblox Studio. It automatically builds a colorful lobby and arena when play begins.

## Features

- 15-second intermission
- Random seeker each round
- 20-second hiding period with the seeker frozen
- 2-minute seek period
- Touch-to-tag gameplay
- Hiders win if anyone survives
- Wins and Coins leaderboard
- Seeker highlight and role/status UI
- Automatic map, lobby, obstacles, and spawn creation
- Works with 1 player for Studio testing; 2+ players recommended

## Install in Roblox Studio

1. Open Roblox Studio and create a new **Baseplate** experience.
2. In **Explorer**, open `ServerScriptService`.
3. Insert a **Script**, rename it `HideAndSeekServer`, then replace its contents with `src/ServerScriptService/HideAndSeekServer.server.lua`.
4. Open `StarterPlayer > StarterPlayerScripts`.
5. Insert a **LocalScript**, rename it `HideAndSeekClient`, then replace its contents with `src/StarterPlayer/StarterPlayerScripts/HideAndSeekClient.client.lua`.
6. Delete the original Baseplate if you want; the game creates its own map.
7. Click **Test > Start** and choose 2 or more players.
8. Publish with **File > Publish to Roblox**.

## Quick customization

At the top of the server script, edit `CONFIG`:

- `IntermissionTime`: wait between rounds
- `HideTime`: time given to hide
- `SeekTime`: maximum seeking time
- `MinPlayers`: set to `2` before publishing if you do not want solo test rounds
- `TagDistance`: extra validation distance for tags

Change the obstacle list in `buildWorld()` to redesign the arena. Each entry contains position, size, and color.

## Game flow

1. Players wait in the lobby.
2. One player is selected as seeker.
3. Hiders teleport into the arena while the seeker is frozen.
4. When hiding time ends, the seeker is released.
5. The seeker tags players by touching them.
6. The seeker wins by tagging every hider; otherwise surviving hiders win.

## Recommended Studio settings

- Enable **Game Settings > Security > Enable Studio Access to API Services** only if you later add DataStore saving.
- This starter intentionally uses session-only scores, so no API access is currently required.
- Test with several simulated players through the **Test** tab.

