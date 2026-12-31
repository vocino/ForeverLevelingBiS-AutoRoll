# ForeverLevelingBiS-AutoRoll

Auto-rolls Need/Greed on loot while leveling in WoW Forever, using
[Forever Leveling BiS](https://www.curseforge.com/wow/addons/forever-leveling-bis)
scores through its public API. One job: the roll.

I built this for myself. It is only for me. If you find value in
it, go for it.

## How it rolls

- Upgrade for your main spec (gain at or above Forever Leveling
  BiS's own upgrade threshold): **Need**
- Gear that is not an upgrade, including unscored gear, gear
  you cannot wear, and non-gear (mounts, reagents, recipes):
  **Greed** (turn off *Greed non-upgrades* to leave it unrolled)
- Bind on equip/use: **Greed at most**, never auto-Need (turn off
  *Greed Bind on Equip* to leave BoE/BoU unrolled)
- Level 60: **inert**. Leveling only, baked in, no setting
- Forever Leveling BiS missing or outdated: no roll, no error

Every auto-roll prints one chat line with the item and, on Need,
the gain, so you can audit it while you level (toggle with
*Chat messages*).

## Use

- Settings (Addon Options): *ForeverLevelingBiS-AutoRoll* —
  Enable auto-roll, Greed non-upgrades, Greed Bind on Equip,
  Chat messages. All on by default, saved per character
- `/flroll` toggles, `/flroll on` and `/flroll off` are explicit,
  `/flroll options` opens the settings panel
- Default on below 60
- Addon compartment click toggles too

Requires Forever Leveling BiS installed for scoring. Without it,
rolls stay manual.

## Install

Copy the `ForeverLevelingBiS-AutoRoll` folder into
`World of Warcraft\_forever_\Interface\AddOns`, or grab a release
zip and unpack it there. Remove the old `FLBiSAutoRoll` folder if
you have it, so the two don't both load. The saved on/off toggle
resets to on under the new name.

## Credits

Forever Leveling BiS by Timearc, and its public API
(`ForeverLevelingBiS_API`): https://github.com/thunder426/ForeverLevelingBiS-API
Nothing of it is copied; this addon calls the API of the copy you
installed.

MIT.
