-- Stubbed WoW globals, then drive ns.decide directly.
DEFAULT_CHAT_FRAME = { AddMessage = function() end }
SOUNDKIT = {}
function PlaySound() end
function CreateFrame()
	return { RegisterEvent = function() end, SetScript = function() end }
end
function UnitLevel() return 30 end
SlashCmdList = {}

local ns = {}
local chunk = assert(loadfile("ForeverLevelingBiS-AutoRoll/ForeverLevelingBiS-AutoRoll.lua"))
chunk("ForeverLevelingBiS-AutoRoll", ns)

local decide = ns.decide
local base = {
	enabled = true, level = 30, gain = 1.0, upgradeGain = 0.05,
	boe = false, canNeed = true, canGreed = true,
	greedNonUpgrades = true, boeGreed = true,
}
local function with(patch)
	local state = {}
	for k, v in pairs(base) do state[k] = v end
	for k, v in pairs(patch) do state[k] = v end
	return state
end

local cases = {
	{ "upgrade rolls Need", with({}), 1 },
	{ "exact threshold rolls Need", with({ gain = 0.05 }), 1 },
	{ "non-upgrade Greeds", with({ gain = 0.01 }), 2 },
	{ "downgrade Greeds", with({ gain = -3 }), 2 },
	{ "BoE upgrade caps at Greed", with({ boe = true }), 2 },
	{ "level 60 does nothing", with({ level = 60 }), nil },
	{ "level 59 still rolls", with({ level = 59 }), 1 },
	{ "disabled does nothing", with({ enabled = false }), nil },
	{ "unscored item Greeds",
		(function() local s = with({}) s.gain = nil return s end)(), 2 },
	{ "unscored BoE Greeds",
		(function() local s = with({ boe = true }) s.gain = nil return s end)(), 2 },
	{ "unscored BoE pass leaves it alone",
		(function() local s = with({ boe = true, boeGreed = false }) s.gain = nil return s end)(), nil },
	{ "unscored with greed off leaves it alone",
		(function() local s = with({ greedNonUpgrades = false }) s.gain = nil return s end)(), nil },
	{ "unscored cannot Greed does nothing",
		(function() local s = with({ canGreed = false }) s.gain = nil return s end)(), nil },
	{ "cannot Need falls to Greed", with({ canNeed = false }), 2 },
	{ "cannot Greed on upgrade Needs", with({ canGreed = false }), 1 },
	{ "cannot roll at all does nothing",
		with({ canNeed = false, canGreed = false }), nil },
	{ "greed off leaves non-upgrades alone", with({ gain = 0.01, greedNonUpgrades = false }), nil },
	{ "greed off still Needs upgrades", with({ greedNonUpgrades = false }), 1 },
	{ "greed off still Greeds upgrades without Need", with({ canNeed = false, greedNonUpgrades = false }), 2 },
	{ "BoE pass leaves BoE upgrades alone", with({ boe = true, boeGreed = false }), nil },
	{ "BoE pass leaves BoE non-upgrades alone", with({ gain = 0.01, boe = true, boeGreed = false }), nil },
	{ "BoE pass still Greeds non-BoE non-upgrades", with({ gain = 0.01, boeGreed = false }), 2 },
	{ "missing flags default to old behavior on upgrades",
		{ enabled = true, level = 30, gain = 1.0, upgradeGain = 0.05, boe = false, canNeed = true, canGreed = true }, 1 },
	{ "missing flags default to old behavior off upgrades",
		{ enabled = true, level = 30, gain = 0.01, upgradeGain = 0.05, boe = false, canNeed = true, canGreed = true }, 2 },
}

local failed = 0
for _, case in ipairs(cases) do
	local got = decide(case[2])
	if got ~= case[3] then
		failed = failed + 1
		print(string.format("FAIL %s: got %s, want %s",
			case[1], tostring(got), tostring(case[3])))
	else
		print("ok   " .. case[1])
	end
end
os.exit(failed == 0 and 0 or 1)
