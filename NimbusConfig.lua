--[[
	Nimbus setup — one compact panel, PallyCue-shaped.
	/nimbus or /nm  ·  /nm reset  ·  /nm lock
]]

local addon = Nimbus

local GOLD = { 0.95, 0.78, 0.28 }
local ONCOL = { 0.35, 0.85, 0.45 }
local OFFCOL = { 0.50, 0.48, 0.46 }
local ROW_IDLE = { 1, 1, 1, 0.045 }
local ROW_HOVER = { 0.95, 0.78, 0.28, 0.16 }

local ROW_H = 30
local ROW_GAP = 3
local PANEL_W = 360
local setupCursorY = 0
local setupButtons = {}
local setupControls = {}

local ICONS = {
	showSolo = "Interface\\Icons\\Spell_Holy_DevotionAura",
	showNames = "Interface\\Icons\\INV_Misc_Note_01",
	dimHealthy = "Interface\\Icons\\Spell_Holy_PowerWordShield",
	muteCPCursor = "Interface\\Icons\\Spell_Holy_Silence",
	hideBlizzard = "Interface\\Icons\\Spell_Holy_DivineIntervention",
	locked = "Interface\\Icons\\INV_Misc_Key_03",
	scale = "Interface\\Icons\\INV_Misc_Spyglass_02",
	reset = "Interface\\Icons\\INV_Misc_Map_01",
	close = "Interface\\Icons\\Spell_Holy_HolyBolt",
}

local function Paint(tex, color)
	tex:SetColorTexture(unpack(color))
end

local function MakeHeader(parent, text)
	local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	label:SetPoint("TOPLEFT", 16, setupCursorY)
	label:SetText(text)
	label:SetTextColor(unpack(GOLD))
	setupCursorY = setupCursorY - 14
	local line = parent:CreateTexture(nil, "ARTWORK")
	line:SetHeight(1)
	line:SetPoint("TOPLEFT", 16, setupCursorY + 3)
	line:SetPoint("TOPRIGHT", -16, setupCursorY + 3)
	line:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 0.22)
	setupCursorY = setupCursorY - 4
end

local function MakeRow(parent, index, kind, key, title, col)
	col = col or 0
	local width, x
	if col == 0 then
		width, x = PANEL_W - 32, 16
	elseif col == 1 then
		width, x = 160, 16
	else
		width, x = 160, 184
	end
	local btn = CreateFrame("Button", "NimbusSetupBtn" .. index, parent)
	btn:SetSize(width, ROW_H)
	btn:SetPoint("TOPLEFT", x, setupCursorY)
	btn:EnableMouse(true)
	btn:RegisterForClicks("AnyUp")

	btn.bg = btn:CreateTexture(nil, "BACKGROUND")
	btn.bg:SetAllPoints()
	Paint(btn.bg, ROW_IDLE)

	btn.accent = btn:CreateTexture(nil, "BORDER")
	btn.accent:SetWidth(3)
	btn.accent:SetPoint("TOPLEFT")
	btn.accent:SetPoint("BOTTOMLEFT")
	btn.accent:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 0.0)

	btn.icon = btn:CreateTexture(nil, "ARTWORK")
	btn.icon:SetSize(22, 22)
	btn.icon:SetPoint("LEFT", 8, 0)
	btn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

	btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	btn.label:SetPoint("LEFT", btn.icon, "RIGHT", 8, 0)
	btn.label:SetPoint("RIGHT", col == 0 and -100 or -34, 0)
	btn.label:SetJustifyH("LEFT")
	btn.label:SetText(title)

	btn.value = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	btn.value:SetPoint("RIGHT", -10, 0)
	btn.value:SetJustifyH("RIGHT")

	btn.kind, btn.key, btn.title = kind, key, title
	btn:SetScript("OnEnter", function(self)
		Paint(self.bg, ROW_HOVER)
		self.accent:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 0.95)
	end)
	btn:SetScript("OnLeave", function(self)
		Paint(self.bg, ROW_IDLE)
		self.accent:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 0.0)
	end)
	btn:SetScript("OnClick", function()
		local db = addon.GetDB()
		if not db then
			return
		end
		if kind == "toggle" then
			db[key] = not db[key]
			if key == "locked" then
				addon.ApplyPosition()
			end
			if key == "hideBlizzard" and db.hideBlizzard then
				addon.HideBlizzardFrames()
			end
			if key == "muteCPCursor" then
				addon.MuteConsolePortCursor()
			end
			addon.QueueLayout()
			addon.RefreshSetup()
		elseif kind == "scale" then
			local s = db.scale or 1.15
			if s < 1.6 then
				s = s + 0.1
			else
				s = 0.85
			end
			db.scale = math.floor(s * 10 + 0.5) / 10
			addon.ApplyPosition()
			addon.RefreshSetup()
		elseif kind == "reset" then
			addon.ResetPosition()
		elseif kind == "close" then
			parent:Hide()
		end
	end)

	if col ~= 1 then
		setupCursorY = setupCursorY - ROW_H - ROW_GAP
	end
	setupControls[key or ("row" .. index)] = btn
	setupButtons[#setupButtons + 1] = btn
	return btn
end

function addon.BuildSetup()
	local f = NimbusSetup
	if f.built then
		return
	end
	f.built = true
	f:EnableMouse(true)
	f:SetMovable(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", function(self) self:StartMoving() end)
	f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)

	local bg = f:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	bg:SetColorTexture(0.08, 0.08, 0.10, 0.97)

	local function Stroke(p1, p2, w, h)
		local t = f:CreateTexture(nil, "BORDER")
		t:SetColorTexture(GOLD[1], GOLD[2], GOLD[3], 0.75)
		t:SetPoint(p1)
		t:SetPoint(p2)
		if w then t:SetWidth(w) end
		if h then t:SetHeight(h) end
	end
	Stroke("TOPLEFT", "TOPRIGHT", nil, 2)
	Stroke("BOTTOMLEFT", "BOTTOMRIGHT", nil, 1)
	Stroke("TOPLEFT", "BOTTOMLEFT", 1, nil)
	Stroke("TOPRIGHT", "BOTTOMRIGHT", 1, nil)

	local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	title:SetPoint("TOP", 0, -10)
	title:SetText("Nimbus")
	title:SetTextColor(unpack(GOLD))

	local sub = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	sub:SetPoint("TOP", title, "BOTTOM", 0, 0)
	sub:SetText("A quiet halo for the people who need you.")

	setupCursorY = -36
	MakeHeader(f, "LAYOUT")
	MakeRow(f, 1, "scale", "scale", "Scale", 0)
	MakeRow(f, 2, "toggle", "locked", "Lock frame", 1)
	MakeRow(f, 3, "reset", "reset", "Reset HUD", 2)

	MakeHeader(f, "LOOK")
	MakeRow(f, 4, "toggle", "showNames", "Names", 1)
	MakeRow(f, 5, "toggle", "dimHealthy", "Dim when healthy", 2)
	MakeRow(f, 6, "toggle", "showSolo", "Show solo", 1)
	MakeRow(f, 7, "toggle", "hideBlizzard", "Hide Blizzard frames", 2)

	MakeHeader(f, "CONTROLLER")
	MakeRow(f, 8, "toggle", "muteCPCursor", "Mute CP cursor art", 0)

	local hint = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	hint:SetPoint("TOPLEFT", 16, setupCursorY - 8)
	hint:SetPoint("TOPRIGHT", -16, setupCursorY - 8)
	hint:SetJustifyH("LEFT")
	if addon.HasConsolePort() then
		hint:SetText("ConsolePort raid cursor moves the halo. Nimbus does not steal the D-pad.")
	else
		hint:SetText("No ConsolePort: D-pad walks these pills. Load CP and that walker turns off.")
	end

	f:SetHeight(90 - setupCursorY)
end

function addon.RefreshSetup()
	if not NimbusSetup.built then
		return
	end
	local db = addon.GetDB()
	for _, btn in ipairs(setupButtons) do
		if btn.kind == "toggle" then
			local on = db[btn.key]
			btn.label:SetText(btn.title)
			btn.value:SetText(on and "ON" or "OFF")
			btn.value:SetTextColor(unpack(on and ONCOL or OFFCOL))
			btn.icon:SetTexture(ICONS[btn.key] or "Interface\\Icons\\INV_Misc_QuestionMark")
		elseif btn.kind == "scale" then
			btn.label:SetText("Scale")
			btn.value:SetText(string.format("%.1f", db.scale or 1.15))
			btn.value:SetTextColor(unpack(GOLD))
			btn.icon:SetTexture(ICONS.scale)
		elseif btn.kind == "reset" then
			btn.label:SetText("Reset HUD")
			btn.value:SetText("")
			btn.icon:SetTexture(ICONS.reset)
		elseif btn.kind == "close" then
			btn.label:SetText("Close")
			btn.value:SetText("")
			btn.icon:SetTexture(ICONS.close)
		end
	end
end

function addon.ToggleSetup()
	addon.BuildSetup()
	if NimbusSetup:IsShown() then
		NimbusSetup:Hide()
	else
		addon.RefreshSetup()
		NimbusSetup:Show()
	end
end

SLASH_NIMBUS1 = "/nimbus"
SLASH_NIMBUS2 = "/nm"
SlashCmdList.NIMBUS = function(msg)
	msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
	local db = addon.GetDB()
	if msg == "reset" then
		addon.ResetPosition()
	elseif msg == "lock" then
		if db then
			db.locked = not db.locked
			addon.ApplyPosition()
			DEFAULT_CHAT_FRAME:AddMessage("|cfff3c747Nimbus|r lock " .. (db.locked and "ON" or "OFF"))
		end
	elseif msg:match("^scale") then
		local n = tonumber(msg:match("scale%s+([%d%.]+)"))
		if n and db then
			if n < 0.7 then n = 0.7 end
			if n > 2.0 then n = 2.0 end
			db.scale = math.floor(n * 10 + 0.5) / 10
			addon.ApplyPosition()
			DEFAULT_CHAT_FRAME:AddMessage(string.format("|cfff3c747Nimbus|r scale %.1f", db.scale))
		end
	else
		addon.ToggleSetup()
	end
end
