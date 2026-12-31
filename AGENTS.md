# AGENTS.md

World of Warcraft Forever addon (Interface 16001, installs into
`World of Warcraft\_forever_\Interface\AddOns`). "ForeverLevelingBiS-AutoRoll"
auto-rolls loot while leveling using the
ForeverLevelingBiS API; it does not ship with that addon.

## Layout

- `ForeverLevelingBiS-AutoRoll/ForeverLevelingBiS-AutoRoll.toc`
  — addon manifest: title,
  `SavedVariablesPerCharacter: ForeverLevelingBiSAutoRollDB`,
  `OptionalDeps: ForeverLevelingBiS`, addon-compartment functions.
  Bump `## Version` here on release.
- `ForeverLevelingBiS-AutoRoll/ForeverLevelingBiS-AutoRoll.lua`
  — the whole addon (single file).
- `tests/run.lua` — stubbed-WoW-globals harness driving `ns.decide`.
- `README.md` — user-facing behavior and install steps; keep it in
  sync with roll rules below.

## Commands

- `lua tests/run.lua` (from repo root) — 20 cases over `ns.decide`;
  exit 0 only if all pass. Run after any change to the decision logic.

## Behavior

- Below level 60 only; inert at 60 (baked in, no setting).
- Upgrade for main spec (gain >= ForeverLevelingBiS `UPGRADE_GAIN`,
  default 0.05): Need. Anything else rollable that is not an
  upgrade — scored non-upgrades, unscored or unwearable gear,
  non-gear: Greed unless *Greed non-upgrades* is off, then
  untouched.
- BoE/BoU: Greed at most, never auto-Need; untouched when
  *Greed Bind on Equip* is off.
- Missing/outdated `ForeverLevelingBiS_API` (needs
  `version >= 4` and `GetGain`): untouched, no roll, no error.
- Options (Settings panel, all default on, saved per character):
  Enable auto-roll, Greed non-upgrades, Greed Bind on Equip,
  Chat messages. `/flroll` toggles (also `/flroll on|off`,
  `/flroll options` opens the panel, and the addon compartment
  toggles); default on below 60.
  Every auto-roll prints one chat line for auditing unless
  *Chat messages* is off.

## Conventions

- Keep the roll decision pure and testable: `ns.decide(state)` in
  `ForeverLevelingBiS-AutoRoll.lua` takes
  `{enabled, level, gain, upgradeGain, boe, canNeed, canGreed,
  greedNonUpgrades, boeGreed}` (option flags default true when nil)
  and returns Need (1), Greed (2), or nil. New roll rules go there;
  add a case to `tests/run.lua`.
- WoW-only calls (events, `C_Item`, `C_TooltipInfo`, frames) stay
  outside `ns.decide`; the test harness stubs those globals.
- Tabs for indentation in Lua, matching the existing file.
- One job: the roll. Don't copy ForeverLevelingBiS data or logic;
  call its public API (`ForeverLevelingBiS_API.GetGain(link)`).
