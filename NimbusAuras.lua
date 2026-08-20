--[[
	1–3 class-aware aura sockets. Presence only: filled = up, hollow = missing.
	Timer text only on the focused cell.
]]

local addon = Nimbus

-- Base ids; names resolved with GetSpellInfo. Only shown if the player knows the spell.
local SOCKET_IDS = {
	PALADIN = { 53563, 1044, 6940 }, -- Beacon, Freedom, Sacrifice
	DRUID = { 33763, 774, 8936 },    -- Lifebloom, Rejuvenation, Regrowth
	PRIEST = { 139, 17 },            -- Renew, Power Word: Shield
	SHAMAN = { 974, 61295 },         -- Earth Shield, Riptide
}

local socketSpells = {}
addon.socketSpells = socketSpells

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

function addon.RefreshSockets()
	for i = #socketSpells, 1, -1 do
		socketSpells[i] = nil
	end
	local _, class = UnitClass("player")
	local ids = class and SOCKET_IDS[class]
	if not ids then
		return
	end
	for i = 1, #ids do
		local id = ids[i]
		if SpellKnown(id) then
			local name = GetSpellInfo(id)
			if name then
				socketSpells[#socketSpells + 1] = name
				if #socketSpells >= 3 then
					break
				end
			end
		end
	end
end

local function IsPlayerSource(source)
	if type(source) ~= "string" then
		return true
	end
	if source == "player" then
		return true
	end
	return UnitIsUnit and UnitIsUnit(source, "player")
end

function addon.UnitHasAura(unit, spellName)
	if not unit or not spellName or not UnitExists(unit) then
		return false
	end
	for i = 1, 40 do
		local name, rank, icon, count, extra, duration, expireOrLeft, source
		if UnitAura then
			name, rank, icon, count, extra, duration, expireOrLeft, source = UnitAura(unit, i, "HELPFUL")
			if name and type(rank) == "number" then
				icon, count, extra, duration, expireOrLeft, source = rank, icon, count, extra, duration, expireOrLeft
			end
		elseif UnitBuff then
			name, rank, icon, count, duration, expireOrLeft = UnitBuff(unit, i)
		else
			return false
		end
		if not name then
			break
		end
		if name == spellName and IsPlayerSource(source) then
			local remain
			if type(expireOrLeft) == "number" and expireOrLeft > 0 then
				if expireOrLeft > GetTime() then
					remain = expireOrLeft - GetTime()
				else
					remain = expireOrLeft
				end
			elseif type(duration) == "number" and duration > 0 then
				remain = duration
			end
			return true, remain
		end
	end
	return false
end

function addon.PaintSockets(cell)
	local visual = cell and cell.visual
	if not visual or not visual.sockets then
		return
	end
	local unit = cell:GetAttribute("unit") or cell.unitId
	local focused = addon.focusedCell == cell
	local timer
	for i = 1, 3 do
		local sock = visual.sockets[i]
		local name = socketSpells[i]
		if not name then
			sock:Hide()
		else
			sock:Show()
			local up, remain = addon.UnitHasAura(unit, name)
			if up then
				sock:SetColorTexture(0.42, 0.86, 0.58, 0.92)
				if focused and remain and remain > 0 then
					if not timer or remain < timer then
						timer = remain
					end
				end
			else
				sock:SetColorTexture(0.82, 0.82, 0.84, 0.18)
			end
		end
	end
	if visual.sockTime then
		if focused and timer and timer > 0 then
			visual.sockTime:SetText(string.format("%d", math.floor(timer + 0.5)))
			visual.sockTime:Show()
		else
			visual.sockTime:SetText("")
			visual.sockTime:Hide()
		end
	end
end
