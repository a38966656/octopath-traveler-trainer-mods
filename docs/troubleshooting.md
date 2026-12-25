# Octopath Traveler Trainer Troubleshooting & Save Safety

Common setup fixes and save-backup tips for running the **Octopath Traveler PC trainer** (`AppID 921570`) on Windows 10 and Windows 11.

---

## Trainer Does Not Attach to Octopath Traveler

1. **Confirm Steam PC Version**: This package targets the Steam Windows PC build (`AppID 921570`). Store builds with different executables (such as Xbox Game Pass / Microsoft Store) are not guaranteed to match memory layouts.
2. **Load Into a Save First**: Launch the game and load past the title screen into a playable town or field map before enabling custom panels (**Add Items**, **Character Editor**, **Boss Challenges**).
3. **Run Consistently**: Launch both Steam and [Hexinton Mod](https://www.hexinton.com) under the same Windows user permission level.

---

## Backing Up Your Octopath Traveler Steam Save

Before bulk-spawning all 509 items, using **Set All Owned Item Quantities to 1**, or triggering endgame bosses early via **Boss Challenges**, make a quick backup of your save folder:

```text
%USERPROFILE%\Documents\My Games\Octopath_Traveler\<SteamID>\SaveGames\
```

Copy the `SaveGames` folder to a safe backup directory, or keep Slot 1 as your untouched vanilla playthrough and experiment in Slot 2.

---

## Multipliers Stayed Active After Turning Off Cheats

If your post-battle EXP, JP, or Leaves still look higher or lower than normal after unchecking a multiplier, click **Reset Battle Reward Multipliers** once while loaded into your save to restore standard `1x` values cleanly.

---

## Boss Challenges Won't Trigger

Make sure you are standing on an open field or town map — not inside an active battle, dialogue cutscene, fast-travel screen, or shop menu.

---

## Need Help or Want a New Feature?

Join the community Discord for support or feature requests: https://discord.gg/fpJQhEbtHB

Back to [README](../README.md) | [Boss Summons & Items Guide](boss-summons-and-items.md) | [Changelog](../CHANGELOG.md)
