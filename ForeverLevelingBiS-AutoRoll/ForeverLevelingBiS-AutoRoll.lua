local _, ns = ...

-- ForeverLevelingBiS-AutoRoll: one job, the roll.
-- While leveling, Need on gear Forever Leveling BiS scores as an
-- upgrade, Greed on scored gear that is not. Everything else is
-- left alone. Inert at 60.

local GOLD = "|cffffd100"
local GRAY = "|cff9d9d9d"
local GREEN = "|cff1eff00"
local RED = "|cffff4040"
local RESET = "|r"

local ROLL_NEED = 1
local ROLL_GREED = 2
local MAX_LEVEL = 60
local BIND_ON_EQUIP = 2
local BIND_ON_USE = 3

local function say(text)
	DEFAULT_CHAT_FRAME:AddMessage(GOLD .. "FL Roll" .. RESET .. " " .. text)
end

local function play(on)
	local kit = SOUNDKIT or {}
	local sound = on and (kit.IG_MAINMENU_OPTION_CHECKBOX_ON or 856)
		or (kit.IG_MAINMENU_OPTION_CHECKBOX_OFF or 857)
	PlaySound(sound)
end

-- The decision, pure and testable. Returns ROLL_NEED, ROLL_GREED,
-- or nil for "do not roll".
-- state: { enabled, level, gain, upgradeGain, boe, canNeed, canGreed,
--   greedNonUpgrades, boeGreed }. The two option flags default to true
-- when nil, preserving the original behavior for old callers.
function ns.decide(state)
	if not state.enabled then
		return nil
	end
	if state.level >= MAX_LEVEL then
		return nil
	end
	local greedNonUpgrades = state.greedNonUpgrades ~= false
	local boeGreed = state.boeGreed ~= false
	-- A nil gain (unscored, unwearable, or non-gear) is not an
	-- upgrade, but it is still Greed-eligible: it is stuff you do
	-- not need, and leaving it unrolled lets the window expire.
	local upgrade = state.gain ~= nil and state.gain >= (state.upgradeGain or 0.05)
	if upgrade and not state.boe and state.canNeed then
		return ROLL_NEED
	end
	if state.boe then
		if boeGreed and state.canGreed then
			return ROLL_GREED
		end
		return nil
	end
	if upgrade then
		if state.canGreed then
			return ROLL_GREED
		end
		return nil
	end
	if greedNonUpgrades and state.canGreed then
		return ROLL_GREED
	end
	return nil
end

-- Fill missing saved-variable fields with the shipped defaults.
-- Existing installs keep what they picked; new installs get all on.
local function ensureDefaults(db)
	if db.enabled == nil then
		db.enabled = true
	end
	if db.greedNonUpgrades == nil then
		db.greedNonUpgrades = true
	end
	if db.boeGreed == nil then
		db.boeGreed = true
	end
	if db.chat == nil then
		db.chat = true
	end
	return db
end

local function isBoE(link, rollID)
	-- bindType from item info: 1 BoP, 2 BoE, 3 BoU. No localized text.
	local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
	if getInfo then
		local bindType = select(14, getInfo(link))
		if bindType == BIND_ON_EQUIP or bindType == BIND_ON_USE then
			return true
		end
		if bindType ~= nil then
			return false
		end
	end
	-- Fallback: scan the roll tooltip for the bind line.
	if C_TooltipInfo and C_TooltipInfo.GetLootRollItem then
		local data = C_TooltipInfo.GetLootRollItem(rollID)
		if data and data.lines then
			for i = 2, math.min(4, #data.lines) do
				local text = data.lines[i].leftText
				if text and (text == ITEM_BIND_ON_EQUIP or text == ITEM_BIND_ON_USE) then
					return true
				end
			end
		end
	end
	-- Unknown bind type: treat as BoE. Greed is the safe failure.
	return true
end

-- Rolls this addon started, so confirm dialogs are only answered
-- for our own rolls. rollID -> rollType
local pending = {}

local function onLootRoll(rollID)
	local db = ForeverLevelingBiSAutoRollDB
	if not db or not db.enabled then
		return
	end
	if UnitLevel("player") >= MAX_LEVEL then
		return
	end
	local flb = ForeverLevelingBiS_API
	if not flb or (flb.version or 1) < 4 or not flb.GetGain then
		return
	end
	local link = GetLootRollItemLink(rollID)
	if not link then
		return
	end
	local gain, loading = flb.GetGain(link)
	if loading then
		-- Item data not ready. One retry shortly, roll window is long.
		C_Timer.After(0.5, function()
			if pending[rollID] == nil then
				onLootRoll(rollID)
			end
		end)
		return
	end
	local _, _, _, _, _, canNeed, canGreed = GetLootRollItemInfo(rollID)
	local roll = ns.decide({
		enabled = db.enabled,
		level = UnitLevel("player"),
		gain = gain,
		upgradeGain = flb.UPGRADE_GAIN or 0.05,
		boe = isBoE(link, rollID),
		canNeed = canNeed and true or false,
		canGreed = canGreed and true or false,
		greedNonUpgrades = db.greedNonUpgrades,
		boeGreed = db.boeGreed,
	})
	if not roll then
		return
	end
	pending[rollID] = roll
	RollOnLoot(rollID, roll)
	if db.chat == false then
		return
	end
	if roll == ROLL_NEED then
		say(GREEN .. "Need" .. RESET .. " " .. link
			.. GRAY .. string.format(" (+%.1f)", gain) .. RESET)
	else
		say(RED .. "Greed" .. RESET .. " " .. link)
	end
end

local function onConfirmRoll(rollID, rollType)
	if pending[rollID] == rollType then
		ConfirmLootRoll(rollID, rollType)
		pending[rollID] = nil
		-- Hide the confirm popup Blizzard shows alongside the event.
		StaticPopup_Hide("CONFIRM_LOOT_ROLL")
	end
end

local function setEnabled(on, announce)
	ForeverLevelingBiSAutoRollDB.enabled = on
	play(on)
	if announce then
		if on then
			say("on. Need on upgrades, Greed otherwise, off at 60")
		else
			say("off. Rolls are yours")
		end
	end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("START_LOOT_ROLL")
frame:RegisterEvent("CONFIRM_LOOT_ROLL")
frame:RegisterEvent("CANCEL_LOOT_ROLL")
frame:SetScript("OnEvent", function(_, event, arg1, arg2)
	if event == "ADDON_LOADED" and arg1 == "ForeverLevelingBiS-AutoRoll" then
		ForeverLevelingBiSAutoRollDB = ensureDefaults(ForeverLevelingBiSAutoRollDB or {})
	elseif event == "PLAYER_LOGIN" then
		ForeverLevelingBiSAutoRollDB = ensureDefaults(ForeverLevelingBiSAutoRollDB or {})
		if ForeverLevelingBiSAutoRollDB.enabled and UnitLevel("player") < MAX_LEVEL then
			if ForeverLevelingBiS_API then
				say("armed. " .. GRAY .. "/flroll options" .. RESET)
			else
				say("waiting on Forever Leveling BiS, rolls are manual until it loads")
			end
		end
	elseif event == "START_LOOT_ROLL" then
		onLootRoll(arg1)
	elseif event == "CONFIRM_LOOT_ROLL" then
		onConfirmRoll(arg1, arg2)
	elseif event == "CANCEL_LOOT_ROLL" then
		pending[arg1] = nil
	end
end)

SLASH_FOREVERLEVELINGBISAUTOROLL1 = "/flroll"
SlashCmdList["FOREVERLEVELINGBISAUTOROLL"] = function(msg)
	msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
	if msg == "on" then
		setEnabled(true, true)
	elseif msg == "off" then
		setEnabled(false, true)
	elseif msg == "" then
		setEnabled(not ForeverLevelingBiSAutoRollDB.enabled, true)
	elseif msg == "options" or msg == "config" or msg == "settings" then
		if ns.openOptions then
			ns.openOptions()
		else
			say("options need the Addon Options panel (Settings)")
		end
	else
		say("usage: /flroll [on|off|options]")
	end
end

-- Addon Options panel (Settings). Proxy settings read/write the
-- per-character table so /flroll and the panel never drift apart.
local function registerOptions()
	if not Settings or not Settings.RegisterVerticalLayoutCategory then
		return
	end
	if not (EventUtil and EventUtil.ContinueOnAddOnLoaded) then
		return
	end
	EventUtil.ContinueOnAddOnLoaded("ForeverLevelingBiS-AutoRoll", function()
		ForeverLevelingBiSAutoRollDB = ensureDefaults(ForeverLevelingBiSAutoRollDB or {})
		local category = Settings.RegisterVerticalLayoutCategory("ForeverLevelingBiS-AutoRoll")

		local function addCheckbox(label, tooltip, varName, get, set)
			local setting = Settings.RegisterProxySetting(category, varName,
				Settings.VarType.Boolean, label, true, get, set)
			Settings.CreateCheckbox(category, setting, tooltip)
		end

		addCheckbox("Enable auto-roll",
			"Need upgrades and Greed other scored gear while leveling. Inert at 60.",
			"FOREVERLEVELINGBISAUTOROLL_ENABLED",
			function() return ForeverLevelingBiSAutoRollDB.enabled ~= false end,
			function(value)
				ForeverLevelingBiSAutoRollDB.enabled = value
				play(value)
			end)

		addCheckbox("Greed non-upgrades",
			"Greed scored gear that is not an upgrade. Turn off to leave it unrolled.",
			"FOREVERLEVELINGBISAUTOROLL_GREED_NON_UPGRADES",
			function() return ForeverLevelingBiSAutoRollDB.greedNonUpgrades ~= false end,
			function(value) ForeverLevelingBiSAutoRollDB.greedNonUpgrades = value end)

		addCheckbox("Greed Bind on Equip",
			"Greed Bind on Equip / Bind on Use items at most. Turn off to leave them unrolled. Auto-Need never applies to them.",
			"FOREVERLEVELINGBISAUTOROLL_BOE_GREED",
			function() return ForeverLevelingBiSAutoRollDB.boeGreed ~= false end,
			function(value) ForeverLevelingBiSAutoRollDB.boeGreed = value end)

		addCheckbox("Chat messages",
			"Print one chat line for every auto-roll.",
			"FOREVERLEVELINGBISAUTOROLL_CHAT",
			function() return ForeverLevelingBiSAutoRollDB.chat ~= false end,
			function(value) ForeverLevelingBiSAutoRollDB.chat = value end)

		Settings.RegisterAddOnCategory(category)
		ns.optionsCategory = category
	end)
end
registerOptions()

function ns.openOptions()
	local category = ns.optionsCategory
	if category and Settings and Settings.OpenToCategory then
		if category.GetID then
			Settings.OpenToCategory(category:GetID())
		else
			Settings.OpenToCategory(category)
		end
	end
end

-- Addon compartment: click toggles, hover teaches.
function ForeverLevelingBiSAutoRoll_CompartmentClick()
	setEnabled(not ForeverLevelingBiSAutoRollDB.enabled, true)
end

function ForeverLevelingBiSAutoRoll_CompartmentEnter(_, button)
	GameTooltip:SetOwner(button, "ANCHOR_LEFT")
	GameTooltip:SetText(GOLD .. "ForeverLevelingBiS-AutoRoll" .. RESET)
	GameTooltip:AddLine("Need on upgrades while leveling, Greed otherwise", 1, 1, 1)
	local state = ForeverLevelingBiSAutoRollDB.enabled and "on" or "off"
	GameTooltip:AddLine("Currently " .. state .. ". Click to toggle. /flroll options for settings", 0.6, 0.6, 0.6)
	GameTooltip:Show()
end

function ForeverLevelingBiSAutoRoll_CompartmentLeave()
	GameTooltip:Hide()
end
