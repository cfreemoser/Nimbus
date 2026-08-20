--[[
	Nimbus — a quiet halo for the people who need you.
	Party / raid frames designed for Steam Deck / ConsolePort.
	Never replaces ConsolePort's raid cursor. Frames only.
]]

Nimbus = Nimbus or {}

local addon = Nimbus
local DB

BINDING_HEADER_NIMBUS = "Nimbus"
BINDING_NAME_NIMBUS_JUMPNEED = "Jump to need"

addon.PARTY_UNITS = { "player", "party1", "party2", "party3", "party4" }
addon.MAX_CELLS = 40

addon.CELL_W = 176
addon.CELL_H = 44
addon.CELL_GAP = 10
addon.RAID_CELL_W = 118
addon.RAID_CELL_H = 34
addon.RAID_GAP = 6
addon.RAID_GROUP_GAP = 10

local defaults = {
	locked = false,
	showSolo = true,
	showNames = true,
	dimHealthy = true,
	muteCPCursor = true,
	hideBlizzard = true,
	scale = 1.15,
	point = "BOTTOMLEFT",
	relPoint = "BOTTOMLEFT",
	x = 24,
	y = 210,
	rangeSpell = "",
}

local function CopyDefaults(src, dst)
	dst = dst or {}
	for k, v in pairs(src) do
		if type(v) == "table" then
			dst[k] = CopyDefaults(v, dst[k])
		elseif dst[k] == nil then
			dst[k] = v
		end
	end
	return dst
end

function addon.CharKey()
	local name = UnitName("player") or "Unknown"
	local realm = GetRealmName() or "Realm"
	return name .. "-" .. realm
end

function addon.GetDB()
	return DB
end

function addon.HasConsolePort()
	return _G.ConsolePort ~= nil and _G.ConsolePortRaidCursor ~= nil
end

function addon.InGroup()
	return IsInGroup and IsInGroup() or GetNumPartyMembers and (GetNumPartyMembers() > 0) or GetNumRaidMembers and (GetNumRaidMembers() > 0)
end

function addon.InRaid()
	if IsInRaid then
		return IsInRaid()
	end
	if GetNumRaidMembers then
		return GetNumRaidMembers() > 0
	end
	return false
end

function addon.RaidSize()
	if GetNumGroupMembers and addon.InRaid() then
		return GetNumGroupMembers()
	end
	if GetNumRaidMembers then
		return GetNumRaidMembers() or 0
	end
	return 0
end

local function NumParty()
	if GetNumSubgroupMembers then
		return GetNumSubgroupMembers()
	end
	if GetNumPartyMembers then
		return GetNumPartyMembers()
	end
	return 0
end

function addon.ShouldShowGrid()
	if not DB then
		return false
	end
	if addon.InGroup() or NumParty() > 0 then
		return true
	end
	return DB.showSolo
end

function addon.ApplyPosition()
	if InCombatLockdown() then
		addon.pendingPosition = true
		return
	end
	addon.pendingPosition = nil
	local host = NimbusHost
	if not host or not DB then
		return
	end
	host:ClearAllPoints()
	host:SetPoint(DB.point, UIParent, DB.relPoint, DB.x, DB.y)
	host:SetScale(DB.scale or 1.15)
	host:SetMovable(not DB.locked)
end

function addon.OnDragStart(frame)
	if not DB or DB.locked or InCombatLockdown() then
		return
	end
	frame:StartMoving()
end

function addon.OnDragStop(frame)
	frame:StopMovingOrSizing()
	if not DB then
		return
	end
	local point, _, relPoint, x, y = frame:GetPoint()
	DB.point, DB.relPoint, DB.x, DB.y = point, relPoint, x, y
	addon.ApplyPosition()
end

function addon.ResetPosition()
	if not DB then
		return
	end
	DB.point, DB.relPoint, DB.x, DB.y = defaults.point, defaults.relPoint, defaults.x, defaults.y
	addon.ApplyPosition()
end

function addon.QueueLayout()
	if InCombatLockdown() then
		addon.pendingLayout = true
		return
	end
	addon.pendingLayout = nil
	if addon.LayoutGrid then
		addon.LayoutGrid()
	end
	if addon.UpdateVisibility then
		addon.UpdateVisibility()
	end
	if DB and DB.hideBlizzard and addon.HideBlizzardFrames then
		addon.HideBlizzardFrames()
	end
end

local events = CreateFrame("Frame")
addon.events = events

events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, event, ...)
	if addon[event] then
		addon[event](addon, ...)
	end
end)

function addon:ADDON_LOADED(name)
	if name == "ConsolePort" then
		if addon.InitCursor then
			addon.InitCursor()
		end
		if addon.MuteConsolePortCursor then
			addon.MuteConsolePortCursor()
		end
		if addon.BindJump then
			addon.BindJump()
		end
		return
	end
	if name ~= "Nimbus" then
		return
	end
	NimbusDB = NimbusDB or {}
	NimbusDB.chars = NimbusDB.chars or {}
	local key = addon.CharKey()
	NimbusDB.chars[key] = CopyDefaults(defaults, NimbusDB.chars[key])
	DB = NimbusDB.chars[key]
	addon.db = DB

	events:RegisterEvent("PLAYER_LOGIN")
	events:RegisterEvent("PLAYER_ENTERING_WORLD")
	events:RegisterEvent("GROUP_ROSTER_UPDATE")
	events:RegisterEvent("PLAYER_REGEN_ENABLED")
	events:RegisterEvent("PLAYER_REGEN_DISABLED")
	events:RegisterEvent("UNIT_HEALTH")
	events:RegisterEvent("UNIT_MAXHEALTH")
	events:RegisterEvent("UNIT_CONNECTION")
	events:RegisterEvent("UNIT_FLAGS")
	events:RegisterEvent("PLAYER_DEAD")
	events:RegisterEvent("PLAYER_ALIVE")
	events:RegisterEvent("PLAYER_UNGHOST")
	pcall(events.RegisterEvent, events, "PARTY_MEMBERS_CHANGED")
	pcall(events.RegisterEvent, events, "RAID_ROSTER_UPDATE")
	pcall(events.RegisterEvent, events, "UNIT_HEAL_PREDICTION")
	pcall(events.RegisterEvent, events, "UNIT_HEALTH_FREQUENT")
	pcall(events.RegisterEvent, events, "UNIT_ABSORB_AMOUNT_CHANGED")
	pcall(events.RegisterEvent, events, "UNIT_IN_RANGE_UPDATE")
	pcall(events.RegisterEvent, events, "UNIT_DISTANCE_CHECK_UPDATE")
	pcall(events.RegisterEvent, events, "UNIT_AURA")
	pcall(events.RegisterEvent, events, "SPELLS_CHANGED")
	pcall(events.RegisterEvent, events, "UPDATE_BINDINGS")
	pcall(events.RegisterEvent, events, "PLAYER_TALENT_UPDATE")
	pcall(events.RegisterEvent, events, "CHARACTER_POINTS_CHANGED")
end

function addon:PLAYER_LOGIN()
	addon.ApplyPosition()
	if addon.CreateGrid then
		addon.CreateGrid()
	end
	if addon.CreateHalo then
		addon.CreateHalo()
	end
	if addon.InitCursor then
		addon.InitCursor()
	end
	if addon.InitNeed then
		addon.InitNeed()
	end
	if addon.RefreshSockets then
		addon.RefreshSockets()
	end
	addon.QueueLayout()
	if addon.StartTicker then
		addon.StartTicker()
	end
end

function addon:PLAYER_ENTERING_WORLD()
	addon.QueueLayout()
	if addon.MuteConsolePortCursor then
		addon.MuteConsolePortCursor()
	end
end

function addon:GROUP_ROSTER_UPDATE()
	addon.QueueLayout()
end

addon.PARTY_MEMBERS_CHANGED = addon.GROUP_ROSTER_UPDATE
addon.RAID_ROSTER_UPDATE = addon.GROUP_ROSTER_UPDATE

function addon:PLAYER_REGEN_ENABLED()
	if addon.pendingPosition then
		addon.ApplyPosition()
	end
	if addon.pendingLayout then
		addon.QueueLayout()
	end
	if DB and DB.hideBlizzard and addon.HideBlizzardFrames then
		addon.HideBlizzardFrames()
	end
	if addon.BindJump then
		addon.BindJump()
	end
end

function addon:PLAYER_REGEN_DISABLED()
	-- Visuals keep updating. Protected layout waits until regen.
end

function addon:UNIT_HEALTH(unit)
	if addon.PaintUnit then
		addon.PaintUnit(unit)
	end
end

addon.UNIT_MAXHEALTH = addon.UNIT_HEALTH
addon.UNIT_HEAL_PREDICTION = addon.UNIT_HEALTH
addon.UNIT_ABSORB_AMOUNT_CHANGED = addon.UNIT_HEALTH
addon.UNIT_HEALTH_FREQUENT = addon.UNIT_HEALTH

function addon:UNIT_CONNECTION(unit)
	if addon.PaintUnit then
		addon.PaintUnit(unit)
	end
end

addon.UNIT_FLAGS = addon.UNIT_CONNECTION
addon.UNIT_IN_RANGE_UPDATE = addon.UNIT_CONNECTION
addon.UNIT_DISTANCE_CHECK_UPDATE = addon.UNIT_CONNECTION

function addon:PLAYER_DEAD()
	if addon.PaintUnit then
		addon.PaintUnit("player")
	end
end

addon.PLAYER_ALIVE = addon.PLAYER_DEAD
addon.PLAYER_UNGHOST = addon.PLAYER_DEAD

function addon:UNIT_AURA(unit)
	if addon.PaintUnit then
		addon.PaintUnit(unit)
	end
	if addon.UpdateNeedTarget then
		addon.UpdateNeedTarget()
	end
end

function addon:SPELLS_CHANGED()
	if addon.RefreshDispelTypes then
		addon.RefreshDispelTypes()
	end
	if addon.RefreshSockets then
		addon.RefreshSockets()
	end
end

addon.PLAYER_TALENT_UPDATE = addon.SPELLS_CHANGED
addon.CHARACTER_POINTS_CHANGED = addon.SPELLS_CHANGED

function addon:UPDATE_BINDINGS()
	if addon.BindJump then
		addon.BindJump()
	end
end
