# ForeverLevelingBiS-AutoRoll

Auto-rolls Need/Greed on loot while leveling in WoW Forever, using
[Forever Leveling BiS](https://www.curseforge.com/wow/addons/forever-leveling-bis)
scores through its public API. One job: the roll.

I built this for myself. It is only for me. If you find value in
it, go for it.

## How it rolls

- Upgrade for your main spec (gain at or above Forever Leveling
  BiS's own upgrade threshold): **Need**
- Scored gear that is not an upgrade: **Greed**
- Bind on equip: **Greed at most**, never auto-Need
- Non-gear (mounts, reagents, recipes): **untouched**, you roll
- Level 60: **inert**. Leveling only, baked in, no setting
- Forever Leveling BiS missing or item unscored: no roll, no error

Every auto-roll prints one chat line with the item and, on Need,
the gain, so you can audit it while you level.

## Use

- `/flroll` toggles, `/flroll on` and `/flroll off` are explicit
- Default on below 60, saved per character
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
