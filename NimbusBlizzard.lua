--[[
	Hide Blizzard party / compact raid hard enough that ConsolePort's
	secure scan does not still collect them as walkable nodes.
]]

local addon = Nimbus

local sink

local function EnsureSink()
	if sink then
		return sink
	end
	sink = CreateFrame("Frame", "NimbusBlizzardSink", UIParent)
	sink:Hide()
	return sink
end

local function Swallow(frame)
	if not frame then
		return
	end
	if InCombatLockdown() then
		return
	end
	pcall(frame.UnregisterAllEvents, frame)
	if frame.Hide then
		frame:Hide()
	end
	if frame.SetParent then
		frame:SetParent(EnsureSink())
	end
	if frame.SetAlpha then
		frame:SetAlpha(0)
	end
	if not frame.__nimbusSwallowed and frame.Hide then
		frame.__nimbusSwallowed = true
		hooksecurefunc(frame, "Show", function(self)
			if not addon.GetDB() or not addon.GetDB().hideBlizzard then
				return
			end
			if InCombatLockdown() then
				return
			end
			self:Hide()
		end)
	end
end

local function Names()
	local list = {
		"CompactRaidFrameManager",
		"CompactRaidFrameContainer",
		"CompactPartyFrame",
		"CompactRaidGroup1",
		"CompactRaidGroup2",
		"CompactRaidGroup3",
		"CompactRaidGroup4",
		"CompactRaidGroup5",
		"CompactRaidGroup6",
		"CompactRaidGroup7",
		"CompactRaidGroup8",
		"PartyFrame",
		"PartyMemberBackground",
		"PartyMemberBuffTooltip",
	}
	for i = 1, 4 do
		list[#list + 1] = "PartyMemberFrame" .. i
		list[#list + 1] = "PartyMemberFrame" .. i .. "PetFrame"
	end
	for i = 1, 5 do
		list[#list + 1] = "CompactPartyFrameMember" .. i
		list[#list + 1] = "CompactPartyFramePet" .. i
	end
	for i = 1, 40 do
		list[#list + 1] = "CompactRaidFrame" .. i
	end
	return list
end

function addon.HideBlizzardFrames()
	local db = addon.GetDB()
	if not db or not db.hideBlizzard then
		return
	end
	if InCombatLockdown() then
		return
	end
	if CompactRaidFrameManager_SetSetting then
		pcall(CompactRaidFrameManager_SetSetting, "IsShown", "0")
	end
	local list = Names()
	for i = 1, #list do
		Swallow(_G[list[i]])
	end
end

-- Compact raid addon loads late on some flavors.
local watcher = CreateFrame("Frame")
watcher:RegisterEvent("ADDON_LOADED")
watcher:SetScript("OnEvent", function(_, _, name)
	if name == "Blizzard_CompactRaidFrames" or name == "Blizzard_CUFProfiles" then
		if addon.HideBlizzardFrames then
			addon.HideBlizzardFrames()
		end
	end
end)
