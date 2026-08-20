--[[
	Dispel pulse + jump-to-need.
	Ranking is insecure. Apply selects the existing Nimbus cell so
	ConsolePort's raid cursor (and heal reroute) follow. Never rebinds
	the keys CP uses to walk the grid.
]]

local addon = Nimbus

local HP_CUTOFF = 0.85
local VIOLET = { 0.62, 0.32, 0.95 }

-- Classic-family spells. Presence in the spellbook means we can dispel that type.
local DISPEL_SPELLS = {
	{ id = 527,  Magic = true },             -- Priest: Dispel Magic
	{ id = 988,  Magic = true },             -- Priest: Dispel Magic rank 2
	{ id = 528,  Disease = true },           -- Priest: Cure Disease
	{ id = 552,  Disease = true },           -- Priest: Abolish Disease
	{ id = 4987, Magic = true, Poison = true, Disease = true }, -- Paladin: Cleanse
	{ id = 1152, Poison = true, Disease = true }, -- Paladin: Purify
	{ id = 2782, Curse = true },              -- Druid: Remove Curse
	{ id = 2893, Poison = true },            -- Druid: Abolish Poison
	{ id = 8946, Poison = true },            -- Druid: Cure Poison
	{ id = 526,  Poison = true, Disease = true }, -- Shaman: Cure Poison / Cure Toxins
	{ id = 2870, Disease = true },           -- Shaman: Cure Disease
	{ id = 51886, Curse = true },            -- Shaman: Cleanse Spirit (Wrath)
	{ id = 475,  Curse = true },             -- Mage: Remove Lesser Curse
}

local dispelTypes = {}
addon.dispelTypes = dispelTypes

local function SpellKnown(id)
	if not id then
		return false
	end
	if IsPlayerSpell and IsPlayerSpell(id) then
		return true
	end
	if IsSpellKnown and IsSpellKnown(id) then
		return true
	end
	return false
end

function addon.RefreshDispelTypes()
	wipe(dispelTypes)
	for i = 1, #DISPEL_SPELLS do
		local row = DISPEL_SPELLS[i]
		if SpellKnown(row.id) then
			if row.Magic then dispelTypes.Magic = true end
			if row.Curse then dispelTypes.Curse = true end
			if row.Disease then dispelTypes.Disease = true end
			if row.Poison then dispelTypes.Poison = true end
		end
	end
end

local function IsDispelType(v)
	return v == "Magic" or v == "Curse" or v == "Disease" or v == "Poison"
end

function addon.DebuffDispelType(unit, index)
	if not UnitDebuff then
		return nil, true
	end
	local a, b, c, d, e, f, g, h, _, j = UnitDebuff(unit, index)
	if a == nil then
		return nil, true
	end
	if IsDispelType(e) then return e end
	if IsDispelType(d) then return d end
	if IsDispelType(c) then return c end
	if IsDispelType(b) then return b end
	if IsDispelType(j) then return j end
	return nil, false
end

function addon.UnitNeedsDispel(unit)
	if not unit or not UnitExists(unit) then
		return false
	end
	if UnitIsDeadOrGhost(unit) then
		return false
	end
	if not dispelTypes.Magic and not dispelTypes.Curse and not dispelTypes.Disease and not dispelTypes.Poison then
		return false
	end
	for i = 1, 40 do
		local dtype, done = addon.DebuffDispelType(unit, i)
		if done then
			break
		end
		if dtype and dispelTypes[dtype] then
			return true
		end
	end
	return false
end

function addon.CellForUnit(unit)
	if not unit then
		return nil
	end
	local direct = addon.cellsByUnit and addon.cellsByUnit[unit]
	if direct and (direct:GetAttribute("unit") == unit or direct.unitId == unit) then
		return direct
	end
	for i = 1, #(addon.cells or {}) do
		local cell = addon.cells[i]
		if cell and (cell:GetAttribute("unit") == unit or cell.unitId == unit) then
			return cell
		end
	end
	return nil
end

local function Incoming(unit)
	if UnitGetIncomingHeals then
		return UnitGetIncomingHeals(unit) or 0
	end
	return 0
end

function addon.RankNeed()
	local best, bestScore
	local fx, fy
	if addon.focusedCell and addon.focusedCell.GetCenter then
		fx, fy = addon.focusedCell:GetCenter()
	end
	for i = 1, #(addon.cells or {}) do
		local cell = addon.cells[i]
		if cell and cell:IsVisible() then
			local unit = cell:GetAttribute("unit") or cell.unitId
			if unit and UnitExists(unit) and (not UnitIsEnemy or not UnitIsEnemy("player", unit)) then
				local inRange = addon.UnitInHealRange(unit)
				local score
				if addon.UnitNeedsDispel(unit) then
					score = inRange and 1000 or 800
				elseif not UnitIsDeadOrGhost(unit) then
					local maxhp = UnitHealthMax(unit) or 1
					if maxhp < 1 then
						maxhp = 1
					end
					local frac = (UnitHealth(unit) + Incoming(unit)) / maxhp
					if frac < HP_CUTOFF then
						score = (inRange and 500 or 300) + (1 - frac) * 100
					end
				end
				if score then
					local dist = 0
					if fx then
						local x, y = cell:GetCenter()
						if x then
							dist = (x - fx) * (x - fx) + (y - fy) * (y - fy)
						end
					end
					local final = score * 100000 - dist
					if not best or final > bestScore then
						best, bestScore = cell, final
					end
				end
			end
		end
	end
	return best
end

function addon.UpdateNeedTarget()
	local cell = addon.RankNeed()
	local unit = "none"
	if cell then
		unit = cell:GetAttribute("unit") or cell.unitId or "none"
	end
	addon.hotCell = cell
	if NimbusHost and NimbusHost.SetAttribute then
		NimbusHost:SetAttribute("hotunit", unit)
	end
	return cell
end

function addon.ApplyNeedVisual()
	local unit = NimbusHost and NimbusHost.GetAttribute and NimbusHost:GetAttribute("hotunit")
	if not unit or unit == "none" then
		return
	end
	local cell = addon.CellForUnit(unit)
	if cell then
		addon.PlaceHalo(cell)
	end
end

function addon.JumpToNeed()
	addon.UpdateNeedTarget()
	addon.ApplyNeedVisual()
end

local function RefreshJumpRefs()
	local jump = _G.NimbusJumpButton
	if not jump or InCombatLockdown() then
		return
	end
	jump:SetFrameRef("host", NimbusHost)
	for i = 1, #(addon.cells or {}) do
		jump:SetFrameRef("cell" .. i, addon.cells[i])
	end
	if _G.ConsolePortRaidCursor then
		jump:SetFrameRef("cp", _G.ConsolePortRaidCursor)
	end
end

function addon.BindJump()
	if InCombatLockdown() then
		addon.pendingJumpBind = true
		return
	end
	addon.pendingJumpBind = nil
	local jump = _G.NimbusJumpButton
	if not jump then
		return
	end
	ClearOverrideBindings(jump)
	local k1, k2 = GetBindingKey("NIMBUS_JUMPNEED")
	if k1 then
		SetOverrideBindingClick(jump, false, k1, "NimbusJumpButton", "LeftButton")
	end
	if k2 then
		SetOverrideBindingClick(jump, false, k2, "NimbusJumpButton", "LeftButton")
	end
	RefreshJumpRefs()
end

function addon.InitNeed()
	addon.RefreshDispelTypes()
	if _G.NimbusJumpButton then
		addon.BindJump()
		return
	end
	local jump = CreateFrame("Button", "NimbusJumpButton", UIParent, "SecureHandlerClickTemplate")
	jump:RegisterForClicks("AnyUp", "AnyDown")
	jump:SetSize(1, 1)
	jump:SetPoint("TOPLEFT", UIParent, "TOPLEFT", -80, 80)
	jump:Hide()

	jump:WrapScript(jump, "PreClick", [[
		local host = self:GetFrameRef("host")
		local unit = host and host:GetAttribute("hotunit")
		if not unit or unit == "" or unit == "none" then
			return
		end
		local found
		for i = 1, 40 do
			local cell = self:GetFrameRef("cell"..i)
			if cell and cell:IsShown() and cell:GetAttribute("unit") == unit then
				found = cell
				break
			end
		end
		if not found then
			return
		end
		local cp = self:GetFrameRef("cp")
		if cp then
			control:RunFor(cp, [[
				curnode = ...
				self::PostNodeSelect()
			]], found)
		end
	]])

	jump:HookScript("OnClick", function()
		addon.ApplyNeedVisual()
	end)

	addon.BindJump()
end
