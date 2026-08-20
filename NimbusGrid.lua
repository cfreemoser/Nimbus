--[[
	Nimbus grid — secure party pills ConsolePort can scan and walk.
	Each cell is a protected SecureUnitButtonTemplate with a unit id,
	no action attribute, and unprotected visual children.
]]

local addon = Nimbus

local cells = {}
local cellsByUnit = {}
addon.cells = cells
addon.cellsByUnit = cellsByUnit

local shownHP = {} -- lerp cache, keyed by unit

local HEALTHY_ALPHA = 0.25
local DAMAGED_FILL = 0.55
local RANGE_FADE = 0.38
local LERP = 10 -- hp fill speed

local function Clamp(v, a, b)
	if v < a then return a end
	if v > b then return b end
	return v
end

local function ClassColor(unit)
	local _, class = UnitClass(unit)
	local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
	if c then
		return c.r, c.g, c.b
	end
	return 0.72, 0.70, 0.68
end

local function UnitIncoming(unit)
	if UnitGetIncomingHeals then
		return UnitGetIncomingHeals(unit) or 0
	end
	return 0
end

local function UnitAbsorb(unit)
	if UnitGetTotalAbsorbs then
		return UnitGetTotalAbsorbs(unit) or 0
	end
	return 0
end

function addon.UnitInHealRange(unit)
	if not unit or unit == "player" then
		return true
	end
	if not UnitExists(unit) then
		return false
	end
	local db = addon.GetDB()
	if db and db.rangeSpell and db.rangeSpell ~= "" and IsSpellInRange then
		local r = IsSpellInRange(db.rangeSpell, unit)
		if r == 1 or r == true then
			return true
		end
		if r == 0 or r == false then
			return false
		end
	end
	if UnitInRange then
		local inRange, checked = UnitInRange(unit)
		if checked then
			return inRange
		end
	end
	if CheckInteractDistance then
		return CheckInteractDistance(unit, 4) and true or false
	end
	return true
end

local function TruncateName(name, maxChars)
	if not name then
		return ""
	end
	if #name <= maxChars then
		return name
	end
	return string.sub(name, 1, maxChars - 1) .. "..."
end

local function Edge(parent, layer)
	local t = parent:CreateTexture(nil, layer)
	t:SetColorTexture(1, 1, 1, 1)
	return t
end

local function BuildHairline(visual)
	local top = Edge(visual, "OVERLAY")
	top:SetHeight(1)
	top:SetPoint("TOPLEFT", 2, -1)
	top:SetPoint("TOPRIGHT", -2, -1)
	local bot = Edge(visual, "OVERLAY")
	bot:SetHeight(1)
	bot:SetPoint("BOTTOMLEFT", 2, 1)
	bot:SetPoint("BOTTOMRIGHT", -2, 1)
	local left = Edge(visual, "OVERLAY")
	left:SetWidth(1)
	left:SetPoint("TOPLEFT", 1, -2)
	left:SetPoint("BOTTOMLEFT", 1, 2)
	local right = Edge(visual, "OVERLAY")
	right:SetWidth(1)
	right:SetPoint("TOPRIGHT", -1, -2)
	right:SetPoint("BOTTOMRIGHT", -1, 2)
	visual.hair = { top, bot, left, right }
end

local function SetHairColor(visual, r, g, b, a)
	for i = 1, #visual.hair do
		visual.hair[i]:SetColorTexture(r, g, b, a or 0.9)
	end
end

local function MakeCell(index, unit)
	local name = "NimbusUnit" .. index
	local cell = CreateFrame("Button", name, NimbusHost, "SecureUnitButtonTemplate")
	cell:SetSize(addon.CELL_W, addon.CELL_H)
	cell:RegisterForClicks("AnyUp", "AnyDown")
	cell:SetAttribute("unit", unit)
	cell:SetAttribute("type", "target")
	cell:SetAttribute("*type1", "target")
	cell:SetAttribute("type1", "target")
	cell:SetAttribute("type2", "togglemenu")
	cell:SetAttribute("*type2", "togglemenu")
	-- Never set `action`. ConsolePort would classify this as a bar.

	cell.unitId = unit
	cell:SetFrameStrata("MEDIUM")
	cell:SetFrameLevel(10)

	-- Unprotected visual child so Securescan does not index decorations.
	local visual = CreateFrame("Frame", name .. "Visual", cell)
	visual:SetAllPoints()
	visual:SetFrameLevel(cell:GetFrameLevel() + 1)
	cell.visual = visual

	visual.bg = visual:CreateTexture(nil, "BACKGROUND")
	visual.bg:SetAllPoints()
	visual.bg:SetColorTexture(0.04, 0.04, 0.05, 0.55)

	visual.wash = visual:CreateTexture(nil, "BORDER")
	visual.wash:SetAllPoints()
	visual.wash:SetColorTexture(1, 1, 1, 0.08)

	visual.fill = visual:CreateTexture(nil, "ARTWORK")
	visual.fill:SetPoint("TOPLEFT", 2, -2)
	visual.fill:SetPoint("BOTTOMLEFT", 2, 2)
	visual.fill:SetWidth(1)
	visual.fill:SetColorTexture(1, 1, 1, 0.28)

	visual.incoming = visual:CreateTexture(nil, "ARTWORK")
	visual.incoming:SetPoint("TOPLEFT", visual.fill, "TOPRIGHT", 0, 0)
	visual.incoming:SetPoint("BOTTOMLEFT", visual.fill, "BOTTOMRIGHT", 0, 0)
	visual.incoming:SetWidth(1)
	visual.incoming:SetColorTexture(0.85, 0.95, 0.80, 0.22)
	visual.incoming:Hide()

	visual.absorb = visual:CreateTexture(nil, "ARTWORK")
	visual.absorb:SetPoint("TOPLEFT", visual.fill, "TOPRIGHT", 0, 0)
	visual.absorb:SetPoint("BOTTOMLEFT", visual.fill, "BOTTOMRIGHT", 0, 0)
	visual.absorb:SetWidth(1)
	visual.absorb:SetColorTexture(0.75, 0.85, 1.0, 0.18)
	visual.absorb:Hide()

	BuildHairline(visual)

	visual.deadLine = visual:CreateTexture(nil, "OVERLAY")
	visual.deadLine:SetColorTexture(0.55, 0.55, 0.55, 0.7)
	visual.deadLine:SetHeight(1)
	visual.deadLine:SetPoint("LEFT", 10, 0)
	visual.deadLine:SetPoint("RIGHT", -10, 0)
	visual.deadLine:Hide()

	visual.role = visual:CreateTexture(nil, "OVERLAY")
	visual.role:SetSize(5, 5)
	visual.role:SetPoint("LEFT", 8, 0)
	visual.role:SetColorTexture(0.7, 0.7, 0.7, 0.0)

	visual.name = visual:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	visual.name:SetPoint("LEFT", 18, 0)
	visual.name:SetPoint("RIGHT", -10, 0)
	visual.name:SetJustifyH("LEFT")
	visual.name:SetTextColor(0.88, 0.86, 0.82, 0.9)

	visual.status = visual:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	visual.status:SetPoint("RIGHT", -8, 0)
	visual.status:SetTextColor(0.70, 0.70, 0.72, 0.85)
	visual.status:SetText("")

	local function PulseEdge()
		local t = visual:CreateTexture(nil, "OVERLAY")
		t:SetColorTexture(0.62, 0.32, 0.95, 0)
		t:SetDrawLayer("OVERLAY", 6)
		return t
	end
	visual.pulseTop = PulseEdge()
	visual.pulseTop:SetHeight(2)
	visual.pulseTop:SetPoint("TOPLEFT", 0, 1)
	visual.pulseTop:SetPoint("TOPRIGHT", 0, 1)
	visual.pulseBot = PulseEdge()
	visual.pulseBot:SetHeight(2)
	visual.pulseBot:SetPoint("BOTTOMLEFT", 0, -1)
	visual.pulseBot:SetPoint("BOTTOMRIGHT", 0, -1)
	visual.pulseLeft = PulseEdge()
	visual.pulseLeft:SetWidth(2)
	visual.pulseLeft:SetPoint("TOPLEFT", -1, 0)
	visual.pulseLeft:SetPoint("BOTTOMLEFT", -1, 0)
	visual.pulseRight = PulseEdge()
	visual.pulseRight:SetWidth(2)
	visual.pulseRight:SetPoint("TOPRIGHT", 1, 0)
	visual.pulseRight:SetPoint("BOTTOMRIGHT", 1, 0)
	visual.pulse = { visual.pulseTop, visual.pulseBot, visual.pulseLeft, visual.pulseRight }

	visual.sockets = {}
	for si = 1, 3 do
		local sock = visual:CreateTexture(nil, "OVERLAY")
		sock:SetSize(6, 6)
		sock:SetPoint("BOTTOMLEFT", 8 + (si - 1) * 9, 4)
		sock:SetColorTexture(0.82, 0.82, 0.84, 0)
		sock:Hide()
		visual.sockets[si] = sock
	end
	visual.sockTime = visual:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	visual.sockTime:SetPoint("BOTTOMRIGHT", -6, 3)
	visual.sockTime:SetTextColor(0.90, 0.88, 0.82, 0.85)
	visual.sockTime:Hide()

	shownHP[unit] = 1
	cells[index] = cell
	cellsByUnit[unit] = cell
	return cell
end

function addon.CreateGrid()
	if #cells > 0 then
		return
	end
	for i = 1, addon.MAX_CELLS do
		local unit = addon.PARTY_UNITS[i] or ("raid" .. i)
		MakeCell(i, unit)
	end
	NimbusHost:SetWidth(addon.CELL_W)
end

local function RoleColor(unit)
	if not UnitGroupRolesAssigned then
		return nil
	end
	local role = UnitGroupRolesAssigned(unit)
	if role == "TANK" then
		return 0.95, 0.78, 0.28
	elseif role == "HEALER" then
		return 0.35, 0.85, 0.45
	elseif role == "DAMAGER" then
		return 0.55, 0.55, 0.58
	end
	return nil
end

function addon.PaintCell(cell, dt)
	if not cell then
		return
	end
	local unit = cell.unitId
	local visual = cell.visual
	local db = addon.GetDB()
	if not unit or not visual or not db then
		return
	end
	if not cell:IsShown() then
		return
	end
	if not UnitExists(unit) then
		return
	end

	local maxhp = UnitHealthMax(unit) or 1
	if maxhp < 1 then
		maxhp = 1
	end
	local hp = UnitHealth(unit) or 0
	local frac = Clamp(hp / maxhp, 0, 1)
	local inc = UnitIncoming(unit)
	local absorb = UnitAbsorb(unit)
	local incFrac = Clamp((hp + inc) / maxhp, 0, 1)
	local absFrac = Clamp((hp + absorb) / maxhp, 0, 1)

	local cur = shownHP[unit] or frac
	if dt and dt > 0 then
		cur = cur + (frac - cur) * Clamp(dt * LERP, 0, 1)
	else
		cur = frac
	end
	shownHP[unit] = cur

	local innerW = (cell:GetWidth() or addon.CELL_W) - 4
	visual.fill:SetWidth(math.max(1, innerW * cur))

	if inc > 0 and incFrac > cur then
		visual.incoming:Show()
		visual.incoming:SetWidth(math.max(1, innerW * (incFrac - cur)))
	else
		visual.incoming:Hide()
	end
	if absorb > 0 and absFrac > cur then
		visual.absorb:Show()
		visual.absorb:SetWidth(math.max(1, innerW * (absFrac - cur)))
	else
		visual.absorb:Hide()
	end

	local cr, cg, cb = ClassColor(unit)
	visual.wash:SetColorTexture(cr, cg, cb, 0.10)
	SetHairColor(visual, cr, cg, cb, 0.85)

	local dead = UnitIsDeadOrGhost(unit)
	local connected = UnitIsConnected(unit)
	local inRange = addon.UnitInHealRange(unit)
	local focused = addon.focusedCell == cell
	local needsDispel = addon.UnitNeedsDispel and addon.UnitNeedsDispel(unit)
	cell.needsDispel = needsDispel

	if visual.pulse then
		if needsDispel and not dead then
			local a = 0.30 + 0.65 * math.abs(math.sin(GetTime() * 6))
			for i = 1, #visual.pulse do
				visual.pulse[i]:SetColorTexture(0.62, 0.32, 0.95, a)
				visual.pulse[i]:Show()
			end
		else
			for i = 1, #visual.pulse do
				visual.pulse[i]:SetColorTexture(0.62, 0.32, 0.95, 0)
			end
		end
	end

	if dead then
		visual.fill:SetColorTexture(0.38, 0.38, 0.40, 0.35)
		visual.bg:SetColorTexture(0.06, 0.06, 0.07, 0.45)
		visual.deadLine:Show()
		visual.name:SetTextColor(0.55, 0.55, 0.55, 0.8)
	else
		visual.deadLine:Hide()
		local fillA = HEALTHY_ALPHA
		if frac < 0.999 then
			fillA = DAMAGED_FILL
		end
		if frac < 0.35 then
			local pulse = 0.55 + 0.45 * math.sin(GetTime() * 5)
			visual.fill:SetColorTexture(0.82, 0.16, 0.14, fillA * (0.7 + 0.3 * pulse))
		else
			visual.fill:SetColorTexture(cr * 0.55 + 0.2, cg * 0.55 + 0.2, cb * 0.55 + 0.2, fillA)
		end
		visual.bg:SetColorTexture(0.04, 0.04, 0.05, db.dimHealthy and frac > 0.95 and 0.32 or 0.55)
		visual.name:SetTextColor(0.90, 0.88, 0.84, 0.92)
	end

	if db.showNames then
		local maxChars = (cell:GetWidth() or addon.CELL_W) < 130 and 8 or 14
		visual.name:SetText(TruncateName(UnitName(unit), maxChars))
		visual.name:Show()
	else
		visual.name:Hide()
	end

	if addon.PaintSockets then
		addon.PaintSockets(cell)
	end

	if not connected then
		visual.status:SetText("DC")
		visual.bg:SetColorTexture(0.05, 0.05, 0.06, 0.28)
	elseif dead then
		visual.status:SetText("")
	else
		visual.status:SetText("")
	end

	local rr, rg, rb = RoleColor(unit)
	if rr then
		visual.role:SetColorTexture(rr, rg, rb, 0.9)
	else
		visual.role:SetColorTexture(0, 0, 0, 0)
	end

	local alpha = 1
	if not inRange and not dead then
		alpha = RANGE_FADE
	end
	if db.dimHealthy and frac > 0.95 and not dead and connected and not focused and not needsDispel then
		alpha = alpha * 0.72
	end
	visual:SetAlpha(alpha)

	if focused then
		visual:SetScale(1.04)
	else
		visual:SetScale(1)
	end
end

function addon.PaintUnit(unit)
	local cell = cellsByUnit[unit]
	if cell then
		addon.PaintCell(cell)
	end
end

function addon.PaintAll(dt)
	for i = 1, #cells do
		addon.PaintCell(cells[i], dt)
	end
	addon.UpdateHealthyDim()
end

function addon.UpdateHealthyDim()
	local db = addon.GetDB()
	if not db or not NimbusHost then
		return
	end
	-- Never hide the grid in combat. Dim is per-cell; host stays up.
	if addon.ShouldShowGrid() then
		if not NimbusHost:IsShown() and not InCombatLockdown() then
			NimbusHost:Show()
		end
	else
		if NimbusHost:IsShown() and not InCombatLockdown() then
			NimbusHost:Hide()
		end
	end
end

function addon.UpdateVisibility()
	addon.UpdateHealthyDim()
end

local function Watch(cell, on)
	if on then
		if RegisterUnitWatch then
			RegisterUnitWatch(cell)
		end
	else
		if UnregisterUnitWatch then
			UnregisterUnitWatch(cell)
		end
		cell:Hide()
	end
end

local function RaidCap()
	local n = addon.RaidSize and addon.RaidSize() or 0
	if n <= 10 then return 10 end
	if n <= 15 then return 15 end
	if n <= 20 then return 20 end
	if n <= 25 then return 25 end
	return 40
end

local function LayoutParty()
	wipe(cellsByUnit)
	local y = 0
	local shown = 0
	for i = 1, addon.MAX_CELLS do
		local cell = cells[i]
		Watch(cell, false)
		if i <= 5 then
			local unit = addon.PARTY_UNITS[i]
			cell.unitId = unit
			cell:SetAttribute("unit", unit)
			cell:SetSize(addon.CELL_W, addon.CELL_H)
			cellsByUnit[unit] = cell
			if UnitExists(unit) and (unit ~= "player" or addon.ShouldShowGrid()) then
				cell:ClearAllPoints()
				cell:SetPoint("TOPLEFT", NimbusHost, "TOPLEFT", 0, y)
				Watch(cell, true)
				cell:Show()
				y = y - (addon.CELL_H + addon.CELL_GAP)
				shown = shown + 1
			else
				cell:Hide()
			end
		else
			cell:SetAttribute("unit", nil)
			cell:Hide()
		end
	end
	NimbusHost:SetWidth(addon.CELL_W)
	if shown == 0 then
		NimbusHost:Hide()
	else
		NimbusHost:SetHeight(shown * addon.CELL_H + math.max(0, shown - 1) * addon.CELL_GAP)
		NimbusHost:Show()
	end
end

local function LayoutRaid()
	wipe(cellsByUnit)
	local cap = RaidCap()
	local cols = math.ceil(cap / 5)
	local w, h = addon.RAID_CELL_W, addon.RAID_CELL_H
	if cap >= 40 then
		w, h = 96, 28
	elseif cap >= 25 then
		w, h = 108, 32
	end
	local gap, groupGap = addon.RAID_GAP, addon.RAID_GROUP_GAP
	for i = 1, addon.MAX_CELLS do
		local cell = cells[i]
		Watch(cell, false)
		if i <= cap then
			local unit = "raid" .. i
			cell.unitId = unit
			cell:SetAttribute("unit", unit)
			cell:SetSize(w, h)
			cellsByUnit[unit] = cell
			if UnitExists(unit) and UnitIsUnit(unit, "player") then
				cellsByUnit["player"] = cell
			end
			local col = math.floor((i - 1) / 5)
			local row = (i - 1) % 5
			cell:ClearAllPoints()
			cell:SetPoint("TOPLEFT", NimbusHost, "TOPLEFT", col * (w + groupGap), -row * (h + gap))
			Watch(cell, true)
		else
			cell:SetAttribute("unit", nil)
			cell:Hide()
		end
	end
	NimbusHost:SetWidth(cols * w + math.max(0, cols - 1) * groupGap)
	NimbusHost:SetHeight(5 * h + 4 * gap)
	NimbusHost:Show()
end

function addon.LayoutGrid()
	if InCombatLockdown() then
		addon.pendingLayout = true
		return
	end
	if #cells == 0 then
		return
	end
	if addon.InRaid and addon.InRaid() then
		LayoutRaid()
	else
		LayoutParty()
	end
	addon.PaintAll()
	if addon.BindJump then
		addon.BindJump()
	end
end

function addon.StartTicker()
	if addon._ticker then
		return
	end
	local acc = 0
	NimbusHost:SetScript("OnUpdate", function(_, elapsed)
		acc = acc + elapsed
		addon.TickCursor(elapsed)
		if acc >= 0.05 then
			addon.PaintAll(acc)
			if addon.UpdateNeedTarget then
				addon.UpdateNeedTarget()
			end
			acc = 0
		end
	end)
end
