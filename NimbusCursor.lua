--[[
	Nimbus cursor — halo follows ConsolePort's raid cursor node.
	Fallback D-pad walker is armed only when ConsolePort is absent.
	Two cursors at once is a defect.
]]

local addon = Nimbus

local halo
local haloTarget
local haloAge = 0
local fallbackArmed = false
local muteAcc = 0

local NIMBUS_GOLD = { 0.96, 0.90, 0.72 }
local RANGE_STEEL = { 0.30, 0.55, 1.0 }

local function HaloEdge(parent)
	local t = parent:CreateTexture(nil, "OVERLAY")
	t:SetColorTexture(1, 1, 1, 1)
	t:SetDrawLayer("OVERLAY", 7)
	return t
end

function addon.CreateHalo()
	if halo then
		return halo
	end
	halo = CreateFrame("Frame", "NimbusHalo", NimbusHost)
	halo:SetFrameStrata("MEDIUM")
	halo:SetFrameLevel(40)
	halo:SetSize(addon.CELL_W + 10, addon.CELL_H + 10)
	halo:Hide()

	local pad = 5
	halo.top = HaloEdge(halo)
	halo.top:SetHeight(2)
	halo.top:SetPoint("TOPLEFT", pad, -1)
	halo.top:SetPoint("TOPRIGHT", -pad, -1)

	halo.bot = HaloEdge(halo)
	halo.bot:SetHeight(2)
	halo.bot:SetPoint("BOTTOMLEFT", pad, 1)
	halo.bot:SetPoint("BOTTOMRIGHT", -pad, 1)

	halo.left = HaloEdge(halo)
	halo.left:SetWidth(2)
	halo.left:SetPoint("TOPLEFT", 1, -pad)
	halo.left:SetPoint("BOTTOMLEFT", 1, pad)

	halo.right = HaloEdge(halo)
	halo.right:SetWidth(2)
	halo.right:SetPoint("TOPRIGHT", -1, -pad)
	halo.right:SetPoint("BOTTOMRIGHT", -1, pad)

	halo.glow = halo:CreateTexture(nil, "BACKGROUND")
	halo.glow:SetAllPoints()
	halo.glow:SetColorTexture(NIMBUS_GOLD[1], NIMBUS_GOLD[2], NIMBUS_GOLD[3], 0.07)
	halo.glow:SetBlendMode("ADD")

	addon.halo = halo
	return halo
end

local function ColorHalo(r, g, b, a)
	if not halo then
		return
	end
	local edges = { halo.top, halo.bot, halo.left, halo.right }
	for i = 1, #edges do
		edges[i]:SetColorTexture(r, g, b, a or 0.95)
	end
	halo.glow:SetColorTexture(r, g, b, 0.08)
end

function addon.PlaceHalo(cell)
	if not halo or not cell then
		haloTarget = nil
		addon.focusedCell = nil
		if halo then
			halo:Hide()
		end
		return
	end
	if haloTarget ~= cell then
		haloAge = 0
		haloTarget = cell
	end
	addon.focusedCell = cell
	halo:ClearAllPoints()
	halo:SetPoint("CENTER", cell, "CENTER", 0, 0)
	halo:SetSize((cell:GetWidth() or addon.CELL_W) + 10, (cell:GetHeight() or addon.CELL_H) + 10)
	halo:Show()

	local unit = cell.unitId
	local inRange = addon.UnitInHealRange(unit)
	if inRange then
		local cr, cg, cb = 1, 1, 1
		if UnitClass then
			local _, class = UnitClass(unit)
			local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
			if c then
				cr = 0.55 + c.r * 0.45
				cg = 0.55 + c.g * 0.45
				cb = 0.55 + c.b * 0.45
			end
		end
		ColorHalo(NIMBUS_GOLD[1] * 0.65 + cr * 0.35, NIMBUS_GOLD[2] * 0.65 + cg * 0.35, NIMBUS_GOLD[3] * 0.65 + cb * 0.35, 0.95)
	else
		ColorHalo(RANGE_STEEL[1], RANGE_STEEL[2], RANGE_STEEL[3], 0.85)
	end
end

local function VisibleCells()
	local t = {}
	for i = 1, #(addon.cells or {}) do
		local cell = addon.cells[i]
		if cell and cell:IsVisible() and UnitExists(cell.unitId) then
			t[#t + 1] = cell
		end
	end
	return t
end

local function CellFromNode(node)
	if not node then
		return nil
	end
	if addon.cellsByUnit[node] then
		return addon.cellsByUnit[node]
	end
	for i = 1, #(addon.cells or {}) do
		local cell = addon.cells[i]
		if cell == node or cell:GetName() == node then
			return cell
		end
		-- CP may report a child; walk up a couple of parents.
		local p = node
		if type(p) == "table" and p.GetParent then
			for _ = 1, 4 do
				if p == cell then
					return cell
				end
				p = p.GetParent and p:GetParent()
				if not p then
					break
				end
			end
		end
	end
	return nil
end

function addon.GetConsolePortNode()
	local cursor = _G.ConsolePortRaidCursor
	if not cursor then
		return nil
	end
	if cursor.IsShown and not cursor:IsShown() then
		return nil
	end
	local node = cursor.GetAttribute and cursor:GetAttribute("node")
	if node then
		return node
	end
	-- Fallback: the cursor is CENTER-anchored to curnode.
	if cursor.GetPoint then
		local _, rel = cursor:GetPoint()
		return rel
	end
	return nil
end

function addon.GetConsolePortUnit()
	local cursor = _G.ConsolePortRaidCursor
	if not cursor or not cursor.GetAttribute then
		return nil
	end
	return cursor:GetAttribute("cursorunit")
end

function addon.MuteConsolePortCursor()
	local db = addon.GetDB()
	if not db or not db.muteCPCursor then
		return
	end
	local cursor = _G.ConsolePortRaidCursor
	if not cursor then
		return
	end
	-- Hide art only. Input, bindings, and heal reroute stay with CP.
	if cursor.Display then
		cursor.Display:SetAlpha(0)
	end
	if cursor.Border then
		cursor.Border:SetAlpha(0)
	end
	if cursor.UnitPortrait then
		cursor.UnitPortrait:SetAlpha(0)
	end
	if cursor.Health then
		cursor.Health:SetAlpha(0)
	end
	if cursor.GetRegions then
		local regions = { cursor:GetRegions() }
		for i = 1, #regions do
			local r = regions[i]
			if r and r.SetAlpha then
				r:SetAlpha(0)
			end
		end
	end
end

local function FollowConsolePort()
	local node = addon.GetConsolePortNode()
	local cell = CellFromNode(node)
	if not cell then
		local unit = addon.GetConsolePortUnit()
		if unit then
			cell = addon.cellsByUnit[unit]
		end
	end
	if cell then
		addon.PlaceHalo(cell)
	end
end

local function MoveFallback(dir)
	local list = VisibleCells()
	if #list == 0 then
		return
	end
	local cur = addon.focusedCell or list[1]
	local cx, cy = cur:GetCenter()
	if not cx then
		addon.PlaceHalo(list[1])
		return
	end
	local best, bestScore
	for i = 1, #list do
		local cell = list[i]
		if cell ~= cur then
			local x, y = cell:GetCenter()
			if x then
				local dx, dy = x - cx, y - cy
				local ok = false
				if dir == "UP" and dy > 4 then
					ok = true
				elseif dir == "DOWN" and dy < -4 then
					ok = true
				elseif dir == "LEFT" and dx < -4 then
					ok = true
				elseif dir == "RIGHT" and dx > 4 then
					ok = true
				end
				if ok then
					local score = (dx * dx) + (dy * dy)
					-- Prefer the axis we asked for.
					if dir == "UP" or dir == "DOWN" then
						score = score + dx * dx
					else
						score = score + dy * dy
					end
					if not best or score < bestScore then
						best, bestScore = cell, score
					end
				end
			end
		end
	end
	if best then
		addon.PlaceHalo(best)
	end
end

function addon.InitCursor()
	fallbackArmed = not addon.HasConsolePort()
	if addon.HasConsolePort() then
		NimbusHost:EnableGamePadButton(false)
		NimbusHost:SetScript("OnGamePadButtonDown", nil)
		addon.MuteConsolePortCursor()
		return
	end
	-- Native GamePad walker only when CP is not loaded.
	NimbusHost:EnableGamePadButton(true)
	NimbusHost:SetScript("OnGamePadButtonDown", function(_, button)
		if button == "DPADUP" or button == "PADDUP" then
			MoveFallback("UP")
		elseif button == "DPADDOWN" or button == "PADDDOWN" then
			MoveFallback("DOWN")
		elseif button == "DPADLEFT" or button == "PADDLEFT" then
			MoveFallback("LEFT")
		elseif button == "DPADRIGHT" or button == "PADDRIGHT" then
			MoveFallback("RIGHT")
		end
	end)
	local list = VisibleCells()
	if list[1] then
		addon.PlaceHalo(list[1])
	end
end

function addon.TickCursor(elapsed)
	haloAge = haloAge + (elapsed or 0)
	if addon.HasConsolePort() then
		if fallbackArmed then
			-- CP appeared later; disarm fallback immediately.
			fallbackArmed = false
			NimbusHost:EnableGamePadButton(false)
			NimbusHost:SetScript("OnGamePadButtonDown", nil)
			addon.MuteConsolePortCursor()
		end
		muteAcc = muteAcc + (elapsed or 0)
		if muteAcc > 2 then
			muteAcc = 0
			addon.MuteConsolePortCursor()
		end
		FollowConsolePort()
	else
		if not fallbackArmed then
			addon.InitCursor()
		end
		if not addon.focusedCell then
			local list = VisibleCells()
			if list[1] then
				addon.PlaceHalo(list[1])
			end
		else
			addon.PlaceHalo(addon.focusedCell)
		end
	end
	if halo and halo:IsShown() then
		-- 150ms settle: fade the ring in, no bounce.
		local t = haloAge / 0.15
		if t > 1 then
			t = 1
		end
		halo:SetAlpha(0.35 + 0.65 * t)
	end
end

function addon.JumpToNeed()
	-- Ranking lands in a later milestone. Binding exists so Deck paddles can be assigned now.
end
