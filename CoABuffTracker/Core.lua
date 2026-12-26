-- Base de donnees des buffs de classe de Conquest of Azeroth.
-- Source : liste des buffs a duree (version simple / "Greater") par statistique,
-- regles anti-cumul du serveur (deux buffs de la meme categorie ne se cumulent pas).
-- Chaque paire = { simple, greater } (IDs de sorts). Les noms sont lus dans le
-- client via GetSpellInfo, donc ca marche quelle que soit la langue du jeu.
-- extra = autres rangs du meme buff (detection uniquement).

COABT_CATEGORIES = {
	{ key = "STA", label = "Endurance", pairs = {
		{ 680302, nil,    class = "Barbarian" },        -- Enduring Shout
		{ 706630, 680299, class = "Bloodmage" },        -- Sanguinary Offering
		{ 803667, 803730, class = "Knight of Xoroth" }, -- Mark of Rivendare
		{ 800199, 680286, class = "Necromancer" },      -- Foul Mandate
		{ 800198, 680298, class = "Reaper" },           -- Rite of Resolve
	} },
	{ key = "STR", label = "Force", pairs = {
		{ 300856, 680280, class = "Guardian" },         -- Honor
		{ 706589, 680300, class = "Knight of Xoroth" }, -- Mark of Korth'azz
		{ 578126, 578130, class = "Reaper" },           -- Rite of Power
	} },
	{ key = "AGI", label = "Agilite", pairs = {
		{ 300857, nil,    class = "Barbarian" },        -- Brutal Shout
		{ 800212, 680308, class = "Felsworn" },         -- Illidari Intuition
		{ 561237, 561241, class = "Runemaster" },       -- Etching of the Dextrous
		{ 706634, 680306, class = "Templar" },          -- Gift of Zeal
		{ 803177, 680312, class = "Venomancer" },       -- Spider Pheromones
		{ 706741, 680303, class = "Witch Hunter", extra = { 707679, 707680, 707681, 707682, 707683 } }, -- Inquisitor's Edict
	} },
	{ key = "ALL", label = "Toutes les caracteristiques %", pairs = {
		{ 561386, 561387, class = "Cultist" },          -- Whispers of N'Zoth
		{ 561236, 561242, class = "Runemaster" },       -- Etching of the Leylines
		{ 572552, 572553, class = "Sun Cleric" },       -- Devotion of Emperors
		{ 572629, 572630, class = "Templar" },          -- Gift of Fervor
	} },
	{ key = "ARM", label = "Armure + caracteristiques", pairs = {
		{ 523478, nil,    class = "Felsworn" },         -- Man'ari Intuition
		{ 570752, 570756, class = "Primalist" },        -- Earthen Endurance
		{ 523489, 523513, class = "Ranger" },           -- Footpad's Adaptation
		{ 803651, 803657, class = "Venomancer" },       -- Beetle Pheromones
		{ 523485, 523510, class = "Witch Hunter" },     -- Knight's Edict
	} },
	{ key = "AP", label = "Puissance d'attaque", pairs = {
		{ 800197, 680310, class = "Primalist" },        -- Primal Instinct
		{ 800266, 680294, class = "Ranger" },           -- Woodsman's Adaptation
		{ 572384, 572390, class = "Sun Cleric" },       -- Devotion of Dawn
		{ 706742, 680315, class = "Tinker" },           -- Power Module
		{ 707671, 712458, class = "Witch Doctor" },     -- Power Wuju
	} },
	{ key = "SP", label = "Puissance des sorts", pairs = {
		{ 572791, 573067, class = "Cultist" },          -- Whispers of C'thun
		{ 707693, 712460, class = "Knight of Xoroth" }, -- Mark of Blaumeux
		{ 572787, 572790, class = "Necromancer" },      -- Grim Mandate
		{ 575040, 575045, class = "Sun Cleric" },       -- Devotion of Radiance
		{ 707689, 712459, class = "Venomancer" },       -- Toxic Pheromones
		{ 707684, 681442, class = "Witch Hunter" },     -- Witching Edict
	} },
	{ key = "SPI", label = "Esprit", pairs = {
		{ 572400, 572404, class = "Bloodmage" },        -- Bloodsoaked Offering
		{ 801523, 680307, class = "Chronomancer", extra = { 802830, 802831, 802832, 802833, 802834 } }, -- Chromie's Wisdom
		{ 560294, 680872, class = "Witch Doctor" },     -- Spirit Wuju
	} },
	{ key = "MANA", label = "Regeneration de mana", pairs = {
		{ 560289, 680289, class = "Cultist", extra = { 560290, 560291, 560292, 560293, 800194 } }, -- Void Blessing
		{ 561389, 561392, class = "Cultist" },          -- Whispers of Y'shaarj
		{ 572810, 572817, class = "Primalist" },        -- Grove Instinct
		{ 803649, 808060, class = "Pyromancer" },       -- Seal of Al'ar
		{ 804018, 680291, class = "Stormbringer" },     -- Call of the Wind
		{ 800852, 681160, class = "Sun Cleric" },       -- Devotion of Grace
		{ 803658, 803665, class = "Tinker" },           -- Mana Module
	} },
	{ key = "COST", label = "Cout des sorts reduit", pairs = {
		{ nil,    803731, class = "Knight of Xoroth" }, -- Greater Mark of Zeliek
		{ 560295, 561243, class = "Runemaster" },       -- Etching of the Magi
		{ 578344, 800195, class = "Witch Doctor" },     -- Resourceful Wuju
	} },
}

-- CoA Buff Tracker
-- Client Ascension / Conquest of Azeroth (API WoW 3.3.5, Lua 5.1)
-- Suit les buffs de classe CoA (et vos buffs perso) sur chaque membre du
-- groupe/raid, les relance en un clic, et garde l'etat des buffs de vos
-- differents personnages.

local ADDON = "CoABuffTracker"

BINDING_HEADER_COABUFFTRACKER = "CoA Buff Tracker"
_G["BINDING_NAME_CLICK CoABuffTrackerNextButton:LeftButton"] = "Lancer le prochain buff"
BINDING_NAME_COABUFFTRACKER_TOGGLE = "Afficher / cacher la fenetre"

local MAX_ROWS = 40
local MAX_COLS = 20
local MAX_CUSTOM = 12
local CELL = 20
local NAME_W = 90
local PAD = 4
local TITLE_H = 18
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

local charDB, accDB
local frame, nextButton
local rows = {}
local columns = {}
local units = {}
local layoutDirty = true
local ShowProfileMenu -- defini plus bas

-- Profil actif
local function P()
	return charDB.profiles[charDB.profile]
end

local function Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cff33ccff[CoA Buffs]|r " .. tostring(msg))
end

local function Trim(s)
	return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- "|cff71d5ff|Hspell:1459|h[Nom]|h|r" -> "Nom"
local function StripLink(s)
	return s:match("|h%[(.-)%]|h") or s
end

-- Nom francais d'un sort ou d'une classe, si CoA_FR le connait (affichage seulement).
local function Fr(nom, cat)
	if type(nom) ~= "string" or not CoAFR or not CoAFR.Traduire then return nom end
	local avant = CoAFR.muet
	CoAFR.muet = true
	local ok, fr = pcall(CoAFR.Traduire, nom, cat or "sort")
	CoAFR.muet = avant
	return ok and fr or nom
end

local function FrListe(noms)
	local t = {}
	for i, n in ipairs(noms) do t[i] = Fr(n) end
	return table.concat(t, " / ")
end

local function FormatTime(sec)
	if sec >= 3600 then
		return string.format("%dh", math.floor(sec / 3600))
	elseif sec >= 60 then
		return string.format("%dm", math.floor(sec / 60))
	end
	return string.format("%ds", math.floor(sec))
end

-- Nom du sort si le personnage le connait (dans son grimoire), sinon nil
local function KnownName(id)
	if not id then return nil end
	local name = GetSpellInfo(id)
	if not name then return nil end
	if IsSpellKnown and IsSpellKnown(id) then return name end
	if GetSpellInfo(name) then return name end -- recherche par nom = grimoire uniquement
	return nil
end

---------------------------------------------------------------------------
-- Colonnes : categories CoA + buffs perso
---------------------------------------------------------------------------
local function NewColumn(label)
	return { label = label, ids = {}, names = {}, icon = nil, cast = nil, castGreater = nil, sources = {} }
end

local function AddSpellToColumn(col, id)
	if not id then return end
	col.ids[id] = true
	local name, _, icon = GetSpellInfo(id)
	if name then
		col.names[name] = true
		col.icon = col.icon or icon
	end
end

local function BuildCategoryColumn(cat)
	local col = NewColumn(cat.label)
	col.key = cat.key
	for _, p in ipairs(cat.pairs) do
		local single, greater = p[1], p[2]
		AddSpellToColumn(col, single)
		AddSpellToColumn(col, greater)
		if p.extra then
			for _, id in ipairs(p.extra) do AddSpellToColumn(col, id) end
		end
		local sName = single and GetSpellInfo(single)
		local gName = greater and GetSpellInfo(greater)
		table.insert(col.sources, { p.class, sName or gName or "?" })
		if not col.cast then
			local ks, kg = KnownName(single), KnownName(greater)
			if ks or kg then
				col.cast = ks or kg
				col.castGreater = kg or ks
				col.icon = select(3, GetSpellInfo(col.cast)) or col.icon
			end
		end
	end
	return col
end

local function BuildCustomColumn(entry)
	local col = NewColumn(entry.names[1])
	col.custom = true
	for _, n in ipairs(entry.names) do
		col.names[n] = true
		local _, _, icon = GetSpellInfo(n)
		col.icon = col.icon or icon
	end
	if entry.id then AddSpellToColumn(col, entry.id) end
	col.icon = entry.icon or col.icon
	if entry.item then
		col.castType = "item"
		col.cast = entry.item
		col.castGreater = entry.item
		col.icon = col.icon or GetItemIcon(entry.item)
	else
		-- lancable seulement si le sort est dans le grimoire
		local first = GetSpellInfo(entry.names[1]) and entry.names[1] or KnownName(entry.id)
		if first then
			col.castType = "spell"
			col.cast = first
			local second = entry.names[2]
			col.castGreater = (second and GetSpellInfo(second)) and second or first
		end
	end
	return col
end

local function BuildColumns()
	wipe(columns)
	local mode = P().mode
	local mine, all = {}, {}
	for _, cat in ipairs(COABT_CATEGORIES) do
		-- Rien par defaut : une categorie n'est suivie qu'une fois choisie
		if P().chosen and not P().hiddenCats[cat.key] then
			local col = BuildCategoryColumn(cat)
			col.castType = "spell"
			table.insert(all, col)
			if col.cast then table.insert(mine, col) end
		end
	end
	-- Uniquement les buffs que ce personnage peut lancer lui-meme
	local chosen = (mode == "none") and {} or mine
	for _, col in ipairs(chosen) do
		if #columns < MAX_COLS then table.insert(columns, col) end
	end
	for _, entry in ipairs(P().custom) do
		local col = BuildCustomColumn(entry)
		if col.cast and #columns < MAX_COLS then table.insert(columns, col) end
	end
end

-- Lit les buffs d'une unite une seule fois : par nom et par ID
local auraByName, auraById = {}, {}
local function ScanUnit(unit)
	wipe(auraByName)
	wipe(auraById)
	local now = GetTime()
	for i = 1, 40 do
		local name, _, icon, _, _, duration, expirationTime, _, _, _, spellId = UnitBuff(unit, i)
		if not name then break end
		local remaining = false -- false = permanent
		if duration and duration > 0 and expirationTime then
			remaining = expirationTime - now
		end
		local info = { remaining = remaining, icon = icon }
		auraByName[name] = info
		if spellId then auraById[spellId] = info end
	end
end

-- Apres ScanUnit : present(bool), restant (nombre ou false), icone
local function ColumnStatus(col)
	local best
	local function consider(a)
		if a and (not best or (a.remaining or 1e9) > (best.remaining or 1e9)) then best = a end
	end
	for id in pairs(col.ids) do consider(auraById[id]) end
	for n in pairs(col.names) do consider(auraByName[n]) end
	if best then return true, best.remaining, best.icon end
	return false
end

---------------------------------------------------------------------------
-- Base de donnees
---------------------------------------------------------------------------
local function InitDB()
	CoABuffTrackerCharDB = CoABuffTrackerCharDB or {}
	CoABuffTrackerDB = CoABuffTrackerDB or {}
	charDB, accDB = CoABuffTrackerCharDB, CoABuffTrackerDB
	-- migrations : v1.0 "buffs", v1.1-1.3 reglages sans profil
	if charDB.buffs and not charDB.custom then charDB.custom = charDB.buffs end
	charDB.buffs = nil
	if not charDB.profiles then
		local base = { custom = charDB.custom or {}, hiddenCats = charDB.hiddenCats or {}, mode = charDB.mode or "auto" }
		charDB.profiles = { ["Solo"] = base }
		for _, n in ipairs({ "Donjon", "Raid", "PvP" }) do
			local c = { custom = {}, hiddenCats = {}, mode = base.mode }
			for _, e in ipairs(base.custom) do
				local ce = { names = {} }
				for k, v in pairs(e) do if k ~= "names" then ce[k] = v end end
				for x, nm in ipairs(e.names) do ce.names[x] = nm end
				table.insert(c.custom, ce)
			end
			for k, v in pairs(base.hiddenCats) do c.hiddenCats[k] = v end
			charDB.profiles[n] = c
		end
		charDB.profile = "Solo"
	end
	charDB.custom, charDB.hiddenCats, charDB.mode = nil, nil, nil
	if not charDB.profile or not charDB.profiles[charDB.profile] then
		charDB.profile = next(charDB.profiles)
	end
	for _, prof in pairs(charDB.profiles) do
		prof.custom = prof.custom or {}
		prof.hiddenCats = prof.hiddenCats or {}
		if prof.mode ~= "none" then prof.mode = "mine" end
		-- v1.6 : une categorie decochee auparavant = un choix deja fait
		if prof.chosen == nil then prof.chosen = next(prof.hiddenCats) ~= nil end
	end
	charDB.autoProfile = charDB.autoProfile or { none = "Solo", party = "Donjon", raid = "Raid", pvp = "PvP", arena = "PvP" }
	if charDB.autoSwitch == nil then charDB.autoSwitch = true end
	charDB.threshold = charDB.threshold or 300
	if charDB.shown == nil then charDB.shown = true end
	if charDB.locked == nil then charDB.locked = false end
	if charDB.selfOnly == nil then charDB.selfOnly = false end
	charDB.scale = charDB.scale or 1
	accDB.alts = accDB.alts or {}
	accDB.minimapAngle = accDB.minimapAngle or 220
	if accDB.minimapShown == nil then accDB.minimapShown = true end
end

local function CharKey()
	return UnitName("player") .. " - " .. (GetRealmName() or "?")
end

local function SnapshotSelf()
	if not charDB then return end
	local _, class = UnitClass("player")
	local snap = { time = time(), class = class, buffs = {} }
	ScanUnit("player")
	for _, col in ipairs(columns) do
		local present, remaining = ColumnStatus(col)
		table.insert(snap.buffs, {
			name = col.label,
			present = present,
			remaining = remaining or nil,
		})
	end
	accDB.alts[CharKey()] = snap
end

---------------------------------------------------------------------------
-- Interface
---------------------------------------------------------------------------
local function CellOnEnter(self)
	local col = self.col
	if not col then return end
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:AddLine(col.custom and Fr(col.label) or col.label)
	if col.cast then
		GameTooltip:AddLine("Clic : " .. Fr(col.cast), 0.2, 1, 0.2)
		if col.castGreater and col.castGreater ~= col.cast then
			GameTooltip:AddLine("Maj+clic : " .. Fr(col.castGreater), 0.2, 1, 0.2)
		end
	else
		GameTooltip:AddLine("Vous ne pouvez pas lancer ce buff (suivi seulement).", 0.7, 0.7, 0.7)
	end
	if #col.sources > 0 then
		GameTooltip:AddLine("Fourni par :", 1, 0.82, 0)
		for _, s in ipairs(col.sources) do GameTooltip:AddLine("  " .. Fr(s[1], "interface") .. " : " .. Fr(s[2]), 0.8, 0.8, 0.8) end
	end
	local unit = self:GetAttribute("unit")
	if unit and UnitExists(unit) then
		GameTooltip:AddLine("Cible : " .. (UnitName(unit) or unit), 1, 1, 1)
	end
	GameTooltip:Show()
end

local function CreateCell(row, i)
	local b = CreateFrame("Button", nil, row, "SecureActionButtonTemplate")
	b:SetWidth(CELL - 2)
	b:SetHeight(CELL - 2)
	b:SetPoint("LEFT", row, "LEFT", NAME_W + (i - 1) * CELL, 0)
	b:RegisterForClicks("AnyUp")

	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetAllPoints()
	b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

	b.text = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
	b.text:SetPoint("BOTTOM", b, "BOTTOM", 0, 1)

	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	b:SetScript("OnEnter", CellOnEnter)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return b
end

local function CreateRow(index)
	local row = CreateFrame("Frame", nil, frame)
	row:SetHeight(CELL)
	row:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -(TITLE_H + PAD + (index - 1) * CELL))
	row:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)

	row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	row.name:SetPoint("LEFT", row, "LEFT", 0, 0)
	row.name:SetWidth(NAME_W - 4)
	row.name:SetJustifyH("LEFT")

	row.cells = {}
	for i = 1, MAX_COLS do
		row.cells[i] = CreateCell(row, i)
		row.cells[i]:Hide()
	end
	row:Hide()
	return row
end

local function SavePosition()
	local point, _, relPoint, x, y = frame:GetPoint()
	charDB.pos = { point, relPoint, x, y }
end

local function CreateMainFrame()
	frame = CreateFrame("Frame", "CoABuffTrackerFrame", UIParent)
	frame:SetFrameStrata("MEDIUM")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	StrezStyle.Fond(frame, 0.8)
	StrezStyle.Entete(frame, 1)
	frame:SetScript("OnDragStart", function(self)
		if not charDB.locked then self:StartMoving() end
	end)
	frame:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		SavePosition()
	end)

	frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	-- Selecteur de profil (coin haut-droit de la fenetre de suivi)
	local pb = CreateFrame("Button", nil, frame)
	pb:SetHeight(14)
	pb:SetWidth(60)
	pb:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD - 2, -PAD - 1)
	pb:SetFrameLevel(frame:GetFrameLevel() + 10)
	pb:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	pb.text = pb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	pb.text:SetPoint("RIGHT", pb, "RIGHT", 0, 0)
	pb.text:SetJustifyH("RIGHT")
	pb:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
	pb:SetScript("OnClick", function(self) ShowProfileMenu(self) end)
	pb:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine("Profil : " .. charDB.profile)
		GameTooltip:AddLine("Clic : changer de profil", 1, 1, 1)
		GameTooltip:Show()
	end)
	pb:SetScript("OnLeave", function() GameTooltip:Hide() end)
	frame.profileButton = pb

	frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 2, -PAD - 2)
	frame.title:SetPoint("RIGHT", pb, "LEFT", -4, 0)
	frame.title:SetHeight(12)
	frame.title:SetJustifyH("LEFT")
	frame.title:SetText("CoA Buffs")

	-- Lien affiche tant qu'aucun buff n'est choisi : ouvre la selection
	frame.empty = CreateFrame("Button", nil, frame)
	frame.empty:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 2, -(TITLE_H + PAD + 2))
	frame.empty:SetHeight(28)
	frame.empty:SetWidth(170)
	frame.empty.text = frame.empty:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	frame.empty.text:SetPoint("TOPLEFT", frame.empty, "TOPLEFT", 0, 0)
	frame.empty.text:SetJustifyH("LEFT")
	frame.empty.text:SetText("|cff35d0a5> Choisir mes buffs a suivre|r\n|cffa9b8c4(premiere selection)|r")
	frame.empty:SetScript("OnClick", function() CoABuffTracker_ToggleConfig() end)
	frame.empty:SetScript("OnEnter", function(self)
		self.text:SetText("|cffffffff> Choisir mes buffs a suivre|r\n|cffa9b8c4(premiere selection)|r")
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine("Ouvre la configuration pour choisir vos buffs")
		GameTooltip:Show()
	end)
	frame.empty:SetScript("OnLeave", function(self)
		self.text:SetText("|cff35d0a5> Choisir mes buffs a suivre|r\n|cffa9b8c4(premiere selection)|r")
		GameTooltip:Hide()
	end)

	frame:ClearAllPoints()
	if charDB.pos then
		frame:SetPoint(charDB.pos[1], UIParent, charDB.pos[2], charDB.pos[3], charDB.pos[4])
	else
		frame:SetPoint("CENTER", UIParent, "CENTER", -300, 100)
	end
	frame:SetScale(charDB.scale)

	for i = 1, MAX_ROWS do rows[i] = CreateRow(i) end

	-- Poignee de redimensionnement (coin bas-droit) : agrandit / reduit toute la grille
	local grip = CreateFrame("Button", nil, frame)
	grip:SetWidth(16)
	grip:SetHeight(16)
	grip:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
	grip:SetFrameLevel(frame:GetFrameLevel() + 10)
	grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
	grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
	frame.grip = grip

	local function StopResize(self)
		if not self.resizing then return end
		self.resizing = false
		self:SetScript("OnUpdate", nil)
		charDB.scale = frame:GetScale()
		SavePosition()
	end

	grip:SetScript("OnMouseDown", function(self, button)
		if button ~= "LeftButton" or charDB.locked then return end
		if InCombatLockdown() then
			Print("Redimensionnement impossible en combat.")
			return
		end
		local parentEff = UIParent:GetEffectiveScale()
		local eff = frame:GetEffectiveScale()
		self.left = frame:GetLeft() * eff
		self.top = frame:GetTop() * eff
		self.startX = GetCursorPosition()
		self.startW = frame:GetWidth() * eff
		self.startEff = eff
		self.parentEff = parentEff
		self.resizing = true
		self:SetScript("OnUpdate", function(s)
			if InCombatLockdown() then StopResize(s) return end
			local x = GetCursorPosition()
			local newW = math.max(s.startW + (x - s.startX), 20)
			local newEff = s.startEff * newW / s.startW
			local scale = newEff / s.parentEff
			if scale < 0.5 then scale = 0.5 elseif scale > 2.5 then scale = 2.5 end
			newEff = scale * s.parentEff
			frame:SetScale(scale)
			frame:ClearAllPoints()
			frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", s.left / newEff, s.top / newEff)
		end)
	end)
	grip:SetScript("OnMouseUp", StopResize)
	grip:SetScript("OnHide", StopResize)
	grip:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine("Glisser pour redimensionner")
		GameTooltip:Show()
	end)
	grip:SetScript("OnLeave", function() GameTooltip:Hide() end)
	if charDB.locked then grip:Hide() end

	-- Bouton invisible : /click CoABuffTrackerNextButton ou raccourci clavier
	nextButton = CreateFrame("Button", "CoABuffTrackerNextButton", UIParent, "SecureActionButtonTemplate")
	nextButton:RegisterForClicks("AnyUp")
	nextButton:SetAttribute("type", "spell")
	nextButton:Hide()
end

local function BuildUnitList()
	wipe(units)
	if charDB.selfOnly then
		units[1] = "player"
		return
	end
	local nRaid = GetNumRaidMembers()
	if nRaid > 0 then
		for i = 1, nRaid do units[#units + 1] = "raid" .. i end
	else
		units[1] = "player"
		for i = 1, GetNumPartyMembers() do units[#units + 1] = "party" .. i end
	end
end

-- Mise en page des boutons securises : hors combat uniquement
local function Layout()
	if InCombatLockdown() then
		layoutDirty = true
		return
	end
	layoutDirty = false
	BuildColumns()
	BuildUnitList()

	local nCols = #columns
	local nRows = (nCols > 0) and #units or 0

	for r = 1, MAX_ROWS do
		local row = rows[r]
		local unit = units[r]
		if r <= nRows then
			for i = 1, MAX_COLS do
				local cell = row.cells[i]
				local col = columns[i]
				if col then
					cell.col = col
					cell:SetAttribute("unit", unit)
					cell:SetAttribute("spell", nil)
					cell:SetAttribute("shift-spell1", nil)
					cell:SetAttribute("item", nil)
					cell:SetAttribute("shift-item1", nil)
					if col.cast then
						cell:SetAttribute("type", col.castType)
						cell:SetAttribute(col.castType, col.cast)
						cell:SetAttribute("shift-" .. col.castType .. "1", col.castGreater)
					else
						cell:SetAttribute("type", nil)
					end
					cell.icon:SetTexture(col.icon or QUESTION)
					cell:Show()
				else
					cell.col = nil
					cell:Hide()
				end
			end
			row.unit = unit
			row:Show()
		else
			row.unit = nil
			row:Hide()
		end
	end

	frame:SetWidth(PAD * 2 + NAME_W + math.max(nCols, 4) * CELL)
	frame:SetHeight(TITLE_H + PAD * 2 + math.max(nRows, 2) * CELL)
	if nCols == 0 then frame.empty:Show() else frame.empty:Hide() end
	frame.profileButton.text:SetText("|cffffff00[" .. charDB.profile .. "]|r")
	frame.profileButton:SetWidth(math.min(frame.profileButton.text:GetStringWidth() + 4, 90))
	if charDB.shown then frame:Show() else frame:Hide() end
end

-- Mise a jour visuelle (autorisee en combat) + choix du prochain buff
local function Refresh()
	if not frame then return end
	local threshold = charDB.threshold
	local bestUnit, bestSpell, bestScore

	for r = 1, MAX_ROWS do
		local row = rows[r]
		if row:IsShown() and row.unit then
			local unit = row.unit
			local exists = UnitExists(unit)
			local usable = exists and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit)

			if exists then
				local _, class = UnitClass(unit)
				local c = class and RAID_CLASS_COLORS[class]
				row.name:SetText(UnitName(unit) or unit)
				if not usable then
					row.name:SetTextColor(0.5, 0.5, 0.5)
				elseif c then
					row.name:SetTextColor(c.r, c.g, c.b)
				else
					row.name:SetTextColor(1, 1, 1)
				end
				ScanUnit(unit)
			else
				row.name:SetText("-")
				row.name:SetTextColor(0.5, 0.5, 0.5)
				wipe(auraByName)
				wipe(auraById)
			end

			for i = 1, MAX_COLS do
				local cell = row.cells[i]
				local col = cell.col
				if col and cell:IsShown() then
					local present, remaining, icon = ColumnStatus(col)
					if icon then cell.icon:SetTexture(icon) end

					local outOfRange = false
					if col.cast and exists then
						if col.castType == "item" then
							outOfRange = (IsItemInRange(col.cast, unit) == 0)
						else
							outOfRange = (IsSpellInRange(col.cast, unit) == 0)
						end
					end
					local canFix = col.cast and col.castType == "spell" and usable and not outOfRange

					if not present then
						cell.icon:SetDesaturated(true)
						cell.icon:SetVertexColor(1, 0.3, 0.3)
						cell.text:SetText("")
						if canFix and (not bestScore or bestScore > 0) then
							bestUnit, bestSpell, bestScore = unit, col.cast, 0
						end
					else
						cell.icon:SetDesaturated(false)
						if remaining and remaining < threshold then
							cell.icon:SetVertexColor(1, 1, 0.3)
							cell.text:SetText(FormatTime(remaining))
							cell.text:SetTextColor(1, 1, 0.3)
							local score = 1 + remaining
							if canFix and (not bestScore or score < bestScore) then
								bestUnit, bestSpell, bestScore = unit, col.cast, score
							end
						else
							cell.icon:SetVertexColor(1, 1, 1)
							cell.text:SetText(remaining and FormatTime(remaining) or "")
							cell.text:SetTextColor(1, 1, 1)
						end
					end
					cell:SetAlpha(outOfRange and 0.4 or 1)
				end
			end
		end
	end

	if not InCombatLockdown() then
		nextButton:SetAttribute("unit", bestUnit)
		nextButton:SetAttribute("spell", bestSpell)
		nextButton.target = bestUnit and ((UnitName(bestUnit) or bestUnit) .. " : " .. Fr(bestSpell)) or nil
	end
	if nextButton.target then
		frame.title:SetText("CoA Buffs |cffffff00> " .. nextButton.target .. "|r")
	else
		frame.title:SetText("CoA Buffs |cff33ff33(tout est bon)|r")
	end
end

function CoABuffTracker_Toggle()
	if InCombatLockdown() then
		Print("Impossible en combat.")
		return
	end
	charDB.shown = not charDB.shown
	Layout()
	Refresh()
end

---------------------------------------------------------------------------
-- Fenetre de configuration (glisser-deposer) + bouton minimap
---------------------------------------------------------------------------
local config
local CFG_W = 400
local LIST_PER_COL = 6
local MAX_AURA_ICONS = 16
local dragEntry, dragIndex -- buff perso deplace vers la corbeille
local dragAura             -- buff actuel deplace vers la zone d'ajout
local RefreshConfig

local MODE_ORDER = { "mine", "none" }
local MODE_SHORT = {
	mine = "mes buffs de classe + perso",
	none = "buffs perso seulement",
}

local function ApplyChanges()
	if InCombatLockdown() then
		layoutDirty = true
		Print("Changement applique a la fin du combat.")
	else
		Layout()
		Refresh()
		SnapshotSelf()
	end
	if RefreshConfig then RefreshConfig() end
end

---------------------------------------------------------------------------
-- Profils (Solo, Donjon, Raid, PvP...) : chaque profil a sa propre liste
-- de buffs perso, ses categories cochees et son mode d'affichage.
---------------------------------------------------------------------------
local CONTEXTS = {
	{ key = "none",  label = "Monde" },
	{ key = "party", label = "Donjon" },
	{ key = "raid",  label = "Raid" },
	{ key = "pvp",   label = "Champ de bataille" },
	{ key = "arena", label = "Arene" },
}

local menuFrame = CreateFrame("Frame", "CoABuffTrackerMenu", UIParent, "UIDropDownMenuTemplate")

local function CopyEntry(e)
	local c = { names = {} }
	for k, v in pairs(e) do if k ~= "names" then c[k] = v end end
	for i, n in ipairs(e.names) do c.names[i] = n end
	return c
end

local function CopyProfile(p)
	local c = { custom = {}, hiddenCats = {}, mode = p.mode or "mine", chosen = p.chosen }
	for _, e in ipairs(p.custom or {}) do table.insert(c.custom, CopyEntry(e)) end
	for k, v in pairs(p.hiddenCats or {}) do c.hiddenCats[k] = v end
	return c
end

local function SortedProfiles()
	local list = {}
	for name in pairs(charDB.profiles) do table.insert(list, name) end
	table.sort(list)
	return list
end

local function SetProfile(name, silent)
	if not charDB.profiles[name] or charDB.profile == name then return end
	charDB.profile = name
	if not silent then Print("Profil actif : |cffffff00" .. name .. "|r") end
	ApplyChanges()
end

local function CreateProfile(name, copyFrom)
	name = Trim(name or "")
	if name == "" then return end
	if charDB.profiles[name] then
		Print("Le profil '" .. name .. "' existe deja.")
		return
	end
	local src = copyFrom and charDB.profiles[copyFrom]
	charDB.profiles[name] = src and CopyProfile(src) or { custom = {}, hiddenCats = {}, mode = "mine", chosen = false }
	Print("Profil cree : " .. name)
	SetProfile(name, true)
	ApplyChanges()
end

local function DeleteProfile(name)
	if not charDB.profiles[name] then return end
	local count = 0
	for _ in pairs(charDB.profiles) do count = count + 1 end
	if count <= 1 then
		Print("Impossible de supprimer le dernier profil.")
		return
	end
	charDB.profiles[name] = nil
	if charDB.profile == name then charDB.profile = SortedProfiles()[1] end
	for k, v in pairs(charDB.autoProfile) do
		if v == name then charDB.autoProfile[k] = charDB.profile end
	end
	Print("Profil supprime : " .. name)
	ApplyChanges()
end

local function AutoSwitchProfile()
	if not charDB or not charDB.autoSwitch then return end
	local _, instanceType = IsInInstance()
	local target = charDB.autoProfile[instanceType or "none"]
	if target and charDB.profiles[target] and target ~= charDB.profile then
		SetProfile(target)
	end
end

StaticPopupDialogs["COABT_NEW_PROFILE"] = {
	text = "Nom du nouveau profil :",
	button1 = ACCEPT,
	button2 = CANCEL,
	hasEditBox = 1,
	maxLetters = 24,
	OnShow = function(self)
		_G[self:GetName() .. "EditBox"]:SetText("")
		_G[self:GetName() .. "EditBox"]:SetFocus()
	end,
	OnAccept = function(self, data)
		CreateProfile(_G[self:GetName() .. "EditBox"]:GetText(), data)
	end,
	EditBoxOnEnterPressed = function(self)
		local parent = self:GetParent()
		CreateProfile(self:GetText(), parent.data)
		parent:Hide()
	end,
	EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

StaticPopupDialogs["COABT_DELETE_PROFILE"] = {
	text = "Supprimer le profil '%s' ?",
	button1 = YES,
	button2 = NO,
	OnAccept = function(self, data) DeleteProfile(data) end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = 1,
}

local function AskNewProfile(copyFrom)
	local dialog = StaticPopup_Show("COABT_NEW_PROFILE")
	if dialog then dialog.data = copyFrom end
end

-- Menu des profils (fenetre de suivi et fenetre de config)
ShowProfileMenu = function(anchor, onPick)
	local menu = { { text = "Profil de buffs", isTitle = true, notCheckable = true } }
	for _, name in ipairs(SortedProfiles()) do
		table.insert(menu, {
			text = name,
			checked = (onPick == nil and name == charDB.profile),
			func = function()
				if onPick then onPick(name) else SetProfile(name) end
			end,
		})
	end
	if not onPick then
		table.insert(menu, { text = "Nouveau profil...", notCheckable = true, func = function() AskNewProfile(nil) end })
		table.insert(menu, { text = "Configuration...", notCheckable = true, func = function() CoABuffTracker_ToggleConfig() end })
	end
	EasyMenu(menu, menuFrame, anchor, 0, 0, "MENU")
end

local function HasCustom(name)
	for _, e in ipairs(P().custom) do
		for _, n in ipairs(e.names) do
			if n == name then return true end
		end
	end
	return false
end

local function AddCustom(entry)
	if not entry or not entry.names or not entry.names[1] then return end
	if HasCustom(entry.names[1]) then
		Print("Deja suivi : " .. entry.names[1])
		return
	end
	if #P().custom >= MAX_CUSTOM then
		Print("Maximum " .. MAX_CUSTOM .. " buffs perso.")
		return
	end
	if not BuildCustomColumn(entry).cast then
		Print("|cffffaa00Ignore :|r " .. entry.names[1] .. " n'est pas un sort de ce personnage.")
		return
	end
	table.insert(P().custom, entry)
	Print("Ajoute : " .. entry.names[1])
	ApplyChanges()
end

local function RemoveCustom(index)
	local e = table.remove(P().custom, index)
	if e then
		Print("Retire : " .. e.names[1])
		ApplyChanges()
	end
end

-- Ce que porte le curseur (sort du grimoire ou objet) -> entree de buff
local function EntryFromCursor()
	local kind, a, b = GetCursorInfo()
	if kind == "spell" then
		local name = GetSpellName(a, b)
		if name then
			return { names = { name }, icon = GetSpellTexture(a, b) }
		end
	elseif kind == "item" then
		local itemName, _, _, _, _, _, _, _, _, tex = GetItemInfo(a)
		if itemName then
			local spellName = GetItemSpell(a)
			return { names = { spellName or itemName }, item = itemName, icon = tex }
		end
	end
	return nil
end

local function OnDropZoneReceive()
	if dragAura then
		local e = dragAura
		dragAura = nil
		AddCustom(e)
		return
	end
	local entry = EntryFromCursor()
	if entry then
		ClearCursor()
		AddCustom(entry)
	end
end

local function StartDragIcon(tex)
	config.dragIcon.tex:SetTexture(tex or QUESTION)
	config.dragIcon:Show()
end

local function StopDragIcon()
	config.dragIcon:Hide()
end

local function MakeBackdrop(f, r, g, b)
	StrezStyle.Fond(f)
	f:SetBackdropColor(r or 0.1, g or 0.1, b or 0.1, 0.8)
	f:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)
end

local function Header(text, y)
	local fs = config:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	fs:SetPoint("TOPLEFT", config, "TOPLEFT", 14, y)
	fs:SetText(text)
	fs:SetTextColor(StrezStyle.jade[1], StrezStyle.jade[2], StrezStyle.jade[3])
	return fs
end

local function CreateListRow(i)
	local colIdx = math.floor((i - 1) / LIST_PER_COL)
	local rowIdx = (i - 1) % LIST_PER_COL
	local r = CreateFrame("Button", nil, config)
	r:SetWidth(180)
	r:SetHeight(18)
	r:SetPoint("TOPLEFT", config, "TOPLEFT", 14 + colIdx * 188, -368 - rowIdx * 18)
	r:RegisterForDrag("LeftButton")
	r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")

	r.icon = r:CreateTexture(nil, "ARTWORK")
	r.icon:SetWidth(16)
	r.icon:SetHeight(16)
	r.icon:SetPoint("LEFT", r, "LEFT", 0, 0)

	r.text = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	r.text:SetPoint("LEFT", r.icon, "RIGHT", 4, 0)
	r.text:SetWidth(140)
	r.text:SetJustifyH("LEFT")

	r.del = CreateFrame("Button", nil, r)
	r.del:SetWidth(14)
	r.del:SetHeight(14)
	r.del:SetPoint("RIGHT", r, "RIGHT", 0, 0)
	r.del:SetNormalTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
	r.del:SetHighlightTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Highlight", "ADD")
	r.del:SetScript("OnClick", function() RemoveCustom(r.index) end)

	r:SetScript("OnDragStart", function(self)
		dragEntry, dragIndex = P().custom[self.index], self.index
		StartDragIcon(self.icon:GetTexture())
	end)
	r:SetScript("OnDragStop", function(self)
		StopDragIcon()
		if dragEntry and (MouseIsOver(config.trash) or not MouseIsOver(config)) then
			if P().custom[dragIndex] == dragEntry then RemoveCustom(dragIndex) end
		end
		dragEntry, dragIndex = nil, nil
	end)
	r:SetScript("OnEnter", function(self)
		local e = P().custom[self.index]
		if not e then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(FrListe(e.names))
		if e.item then GameTooltip:AddLine("Objet : " .. Fr(e.item, "objet"), 0.8, 0.8, 0.8) end
		GameTooltip:AddLine("Glisser vers la corbeille (ou hors de la fenetre) pour retirer", 0.7, 0.7, 0.7)
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	r:Hide()
	return r
end

local function CreateAuraIcon(unitKey, i, y)
	local b = CreateFrame("Button", nil, config)
	b:SetWidth(20)
	b:SetHeight(20)
	b:SetPoint("TOPLEFT", config, "TOPLEFT", 60 + (i - 1) * 21, y)
	b:RegisterForDrag("LeftButton")
	b:RegisterForClicks("LeftButtonUp")
	b.unit = unitKey
	b.tex = b:CreateTexture(nil, "ARTWORK")
	b.tex:SetAllPoints()
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	local function makeEntry(self)
		return { names = { self.auraName }, id = self.spellId, icon = self.tex:GetTexture() }
	end
	b:SetScript("OnClick", function(self)
		if self.auraName then AddCustom(makeEntry(self)) end
	end)
	b:SetScript("OnDragStart", function(self)
		if not self.auraName then return end
		dragAura = makeEntry(self)
		StartDragIcon(self.tex:GetTexture())
	end)
	b:SetScript("OnDragStop", function()
		StopDragIcon()
		if dragAura and MouseIsOver(config.drop) then OnDropZoneReceive() end
		dragAura = nil
	end)
	b:SetScript("OnEnter", function(self)
		if not self.index then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetUnitBuff(self.unit, self.index)
		GameTooltip:AddLine("Clic ou glisser dans la zone pour suivre ce buff", 0.2, 1, 0.2)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	b:Hide()
	return b
end

local function CreateConfig()
	config = CreateFrame("Frame", "CoABuffTrackerConfig", UIParent)
	config:SetWidth(CFG_W)
	config:SetHeight(600)
	config:SetPoint("CENTER", UIParent, "CENTER", 0, 50)
	config:SetFrameStrata("DIALOG")
	config:SetClampedToScreen(true)
	config:SetMovable(true)
	config:EnableMouse(true)
	config:RegisterForDrag("LeftButton")
	config:SetScript("OnDragStart", config.StartMoving)
	config:SetScript("OnDragStop", config.StopMovingOrSizing)
	StrezStyle.Fond(config)
	StrezStyle.Entete(config, 30, "buffs")
	table.insert(UISpecialFrames, "CoABuffTrackerConfig") -- Echap ferme la fenetre
	config:Hide()

	local title = config:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
	title:SetPoint("TOPLEFT", config, "TOPLEFT", 40, -8)
	title:SetText("CoA Buff Tracker" .. StrezStyle.signature)

	local close = CreateFrame("Button", nil, config, "UIPanelCloseButton")
	StrezStyle.Croix(close)
	close:SetPoint("TOPRIGHT", config, "TOPRIGHT", -5, -4)

	-- 0. Profils
	Header("Profil", -40)
	local prof = CreateFrame("Button", nil, config, "UIPanelButtonTemplate")
	StrezStyle.Bouton(prof)
	prof:SetWidth(150)
	prof:SetHeight(22)
	prof:SetPoint("TOPLEFT", config, "TOPLEFT", 14, -58)
	prof:SetScript("OnClick", function(self) ShowProfileMenu(self) end)
	config.prof = prof

	local function SmallButton(text, x, onClick)
		local b = CreateFrame("Button", nil, config, "UIPanelButtonTemplate")
		StrezStyle.Bouton(b)
		b:SetWidth(66)
		b:SetHeight(22)
		b:SetPoint("TOPLEFT", config, "TOPLEFT", x, -58)
		b:SetText(text)
		b:SetScript("OnClick", onClick)
		return b
	end
	SmallButton("Nouveau", 168, function() AskNewProfile(nil) end)
	SmallButton("Copier", 238, function() AskNewProfile(charDB.profile) end)
	SmallButton("Supprimer", 308, function()
		local d = StaticPopup_Show("COABT_DELETE_PROFILE", charDB.profile)
		if d then d.data = charDB.profile end
	end)

	local auto = CreateFrame("CheckButton", "CoABuffTrackerCfgAuto", config, "UICheckButtonTemplate")
	StrezStyle.Case(auto)
	auto:SetWidth(24)
	auto:SetHeight(24)
	auto:SetPoint("TOPLEFT", config, "TOPLEFT", 14, -82)
	_G[auto:GetName() .. "Text"]:SetText("Changer de profil automatiquement selon le lieu :")
	auto:SetScript("OnClick", function(self)
		charDB.autoSwitch = self:GetChecked() and true or false
		if charDB.autoSwitch then AutoSwitchProfile() end
		RefreshConfig()
	end)
	config.auto = auto

	config.ctx = {}
	for i, ctx in ipairs(CONTEXTS) do
		local x = 14 + (i - 1) * 74
		local lbl = config:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		lbl:SetPoint("TOPLEFT", config, "TOPLEFT", x + 2, -106)
		lbl:SetText(ctx.label)
		local b = CreateFrame("Button", nil, config, "UIPanelButtonTemplate")
		StrezStyle.Bouton(b)
		b:SetWidth(72)
		b:SetHeight(18)
		b:SetPoint("TOPLEFT", config, "TOPLEFT", x, -118)
		b.key = ctx.key
		b:SetScript("OnClick", function(self)
			ShowProfileMenu(self, function(name)
				charDB.autoProfile[self.key] = name
				AutoSwitchProfile()
				RefreshConfig()
			end)
		end)
		config.ctx[i] = b
	end

	-- 1. Categories de buffs de classe
	Header("Vos buffs de classe (les autres sont grises)", -142)
	config.cats = {}
	for i, cat in ipairs(COABT_CATEGORIES) do
		local cb = CreateFrame("CheckButton", "CoABuffTrackerCat" .. i, config, "UICheckButtonTemplate")
		StrezStyle.Case(cb)
		cb:SetWidth(24)
		cb:SetHeight(24)
		local colIdx = math.floor((i - 1) / 5)
		local rowIdx = (i - 1) % 5
		cb:SetPoint("TOPLEFT", config, "TOPLEFT", 14 + colIdx * 188, -158 - rowIdx * 22)
		_G[cb:GetName() .. "Text"]:SetText(cat.label)
		cb.key = cat.key
		cb:SetScript("OnClick", function(self)
			if not P().chosen then
				-- premiere selection : on part de "rien de coche"
				P().chosen = true
				for _, c in ipairs(COABT_CATEGORIES) do P().hiddenCats[c.key] = true end
			end
			P().hiddenCats[self.key] = (not self:GetChecked()) or nil
			ApplyChanges()
		end)
		config.cats[i] = cb
	end

	local mode = CreateFrame("Button", nil, config, "UIPanelButtonTemplate")
	StrezStyle.Bouton(mode)
	mode:SetWidth(CFG_W - 28)
	mode:SetHeight(22)
	mode:SetPoint("TOPLEFT", config, "TOPLEFT", 14, -272)
	mode:SetScript("OnClick", function()
		local idx = 1
		for i, m in ipairs(MODE_ORDER) do
			if m == P().mode then idx = i end
		end
		P().mode = MODE_ORDER[idx % #MODE_ORDER + 1]
		ApplyChanges()
	end)
	config.mode = mode

	-- 2. Buffs perso : zone de depot + corbeille + liste
	Header("Buffs perso (glisser-deposer)", -304)

	local drop = CreateFrame("Button", nil, config)
	drop:SetWidth(CFG_W - 28 - 84)
	drop:SetHeight(40)
	drop:SetPoint("TOPLEFT", config, "TOPLEFT", 14, -322)
	drop:RegisterForClicks("AnyUp")
	MakeBackdrop(drop, 0.05, 0.15, 0.05)
	drop.text = drop:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	drop.text:SetPoint("CENTER")
	drop.text:SetText("Glissez ici un sort du grimoire,\nun objet ou un buff ci-dessous")
	drop:SetScript("OnReceiveDrag", OnDropZoneReceive)
	drop:SetScript("OnClick", OnDropZoneReceive)
	config.drop = drop

	local trash = CreateFrame("Frame", nil, config)
	trash:SetWidth(78)
	trash:SetHeight(40)
	trash:SetPoint("TOPRIGHT", config, "TOPRIGHT", -14, -322)
	MakeBackdrop(trash, 0.2, 0.05, 0.05)
	trash.icon = trash:CreateTexture(nil, "ARTWORK")
	trash.icon:SetWidth(20)
	trash.icon:SetHeight(20)
	trash.icon:SetPoint("TOP", trash, "TOP", 0, -5)
	trash.icon:SetTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
	trash.text = trash:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	trash.text:SetPoint("BOTTOM", trash, "BOTTOM", 0, 5)
	trash.text:SetText("Corbeille")
	config.trash = trash

	config.list = {}
	for i = 1, MAX_CUSTOM do config.list[i] = CreateListRow(i) end
	config.listEmpty = config:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	config.listEmpty:SetPoint("TOPLEFT", config, "TOPLEFT", 14, -370)
	config.listEmpty:SetText("Aucun buff perso.")

	-- 3. Buffs actuellement actifs (vous et votre cible)
	Header("Vos buffs actifs lancables (clic ou glisser)", -484)
	local lp = config:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	lp:SetPoint("TOPLEFT", config, "TOPLEFT", 14, -506)
	lp:SetText("Vous")
	local lt = config:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	lt:SetPoint("TOPLEFT", config, "TOPLEFT", 14, -530)
	lt:SetText("Cible")
	config.targetLabel = lt
	config.auras = { player = {}, target = {} }
	for i = 1, MAX_AURA_ICONS do
		config.auras.player[i] = CreateAuraIcon("player", i, -502)
		config.auras.target[i] = CreateAuraIcon("target", i, -526)
	end

	-- Options
	local mm = CreateFrame("CheckButton", "CoABuffTrackerCfgMinimap", config, "UICheckButtonTemplate")
	StrezStyle.Case(mm)
	mm:SetWidth(24)
	mm:SetHeight(24)
	mm:SetPoint("BOTTOMLEFT", config, "BOTTOMLEFT", 14, 14)
	_G[mm:GetName() .. "Text"]:SetText("Bouton minimap")
	mm:SetScript("OnClick", function(self)
		accDB.minimapShown = self:GetChecked() and true or false
		if accDB.minimapShown then CoABuffTrackerMinimapButton:Show() else CoABuffTrackerMinimapButton:Hide() end
	end)
	config.mm = mm

	local lock = CreateFrame("CheckButton", "CoABuffTrackerCfgLock", config, "UICheckButtonTemplate")
	StrezStyle.Case(lock)
	lock:SetWidth(24)
	lock:SetHeight(24)
	lock:SetPoint("BOTTOMLEFT", config, "BOTTOMLEFT", 150, 14)
	_G[lock:GetName() .. "Text"]:SetText("Verrouiller")
	lock:SetScript("OnClick", function(self)
		charDB.locked = self:GetChecked() and true or false
		if charDB.locked then frame.grip:Hide() else frame.grip:Show() end
	end)
	config.lock = lock

	local solo = CreateFrame("CheckButton", "CoABuffTrackerCfgSolo", config, "UICheckButtonTemplate")
	StrezStyle.Case(solo)
	solo:SetWidth(24)
	solo:SetHeight(24)
	solo:SetPoint("BOTTOMLEFT", config, "BOTTOMLEFT", 270, 14)
	_G[solo:GetName() .. "Text"]:SetText("Moi seulement")
	solo:SetScript("OnClick", function(self)
		charDB.selfOnly = self:GetChecked() and true or false
		ApplyChanges()
	end)
	config.solo = solo

	-- Icone qui suit le curseur pendant un glisser
	local di = CreateFrame("Frame", nil, UIParent)
	di:SetWidth(24)
	di:SetHeight(24)
	di:SetFrameStrata("TOOLTIP")
	di.tex = di:CreateTexture(nil, "OVERLAY")
	di.tex:SetAllPoints()
	di:SetScript("OnUpdate", function(self)
		local x, y = GetCursorPosition()
		local s = UIParent:GetEffectiveScale()
		self:ClearAllPoints()
		self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s + 14, y / s - 14)
	end)
	di:Hide()
	config.dragIcon = di

	local t = 0
	config:SetScript("OnUpdate", function(self, elapsed)
		-- surbrillance de la zone quand on porte quelque chose
		if GetCursorInfo() or dragAura then
			drop:SetBackdropBorderColor(0.2, 1, 0.2, 1)
		else
			drop:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)
		end
		if dragEntry then
			trash:SetBackdropBorderColor(1, 0.2, 0.2, 1)
		else
			trash:SetBackdropBorderColor(0.5, 0.5, 0.5, 1)
		end
		t = t + elapsed
		if t > 1 then
			t = 0
			RefreshConfig()
		end
	end)
	config:SetScript("OnShow", function() RefreshConfig() end)
end

local function RefreshAuraRow(unit, icons)
	local n = 0
	if UnitExists(unit) then
		for i = 1, 40 do
			local name, _, icon, _, _, _, _, _, _, _, spellId = UnitBuff(unit, i)
			if not name then break end
			local castable = (spellId and KnownName(spellId)) or GetSpellInfo(name)
			if castable then
			n = n + 1
			if n > MAX_AURA_ICONS then break end
			local b = icons[n]
			b.auraName, b.spellId, b.index = name, spellId, i
			b.tex:SetTexture(icon)
			b.tex:SetDesaturated(HasCustom(name) and true or false)
			b:Show()
			end
		end
	end
	for i = n + 1, MAX_AURA_ICONS do
		local b = icons[i]
		if b then
			b.auraName, b.spellId, b.index = nil, nil, nil
			b:Hide()
		end
	end
end

RefreshConfig = function()
	if not config or not config:IsShown() then return end
	for i, cb in ipairs(config.cats) do
		cb:SetChecked(P().chosen and not P().hiddenCats[cb.key])
		local text = _G[cb:GetName() .. "Text"]
		if BuildCategoryColumn(COABT_CATEGORIES[i]).cast then
			cb:Enable()
			text:SetTextColor(1, 0.82, 0)
		else
			cb:Disable()
			text:SetTextColor(0.5, 0.5, 0.5)
		end
	end
	config.mode:SetText("Affichage : " .. (MODE_SHORT[P().mode] or P().mode))
	for i, r in ipairs(config.list) do
		local e = P().custom[i]
		if e then
			r.index = i
			local icon = e.icon
			if not icon then
				local _, _, sIcon = GetSpellInfo(e.names[1])
				icon = sIcon or (e.item and GetItemIcon(e.item)) or QUESTION
			end
			r.icon:SetTexture(icon)
			r.text:SetText(Fr(e.names[1]))
			r:Show()
		else
			r.index = nil
			r:Hide()
		end
	end
	if #P().custom == 0 then config.listEmpty:Show() else config.listEmpty:Hide() end
	RefreshAuraRow("player", config.auras.player)
	for _, b in ipairs(config.auras.target) do b:Hide() end
	config.targetLabel:Hide()
	config.mm:SetChecked(accDB.minimapShown)
	config.lock:SetChecked(charDB.locked)
	config.solo:SetChecked(charDB.selfOnly)
	config.prof:SetText("Profil : " .. charDB.profile)
	config.auto:SetChecked(charDB.autoSwitch)
	for _, b in ipairs(config.ctx) do
		b:SetText(charDB.autoProfile[b.key] or "-")
		if charDB.autoSwitch then b:Enable() else b:Disable() end
	end
end

function CoABuffTracker_ToggleConfig()
	if not config then CreateConfig() end
	if config:IsShown() then config:Hide() else config:Show() end
end

local function UpdateMinimapPos(btn)
	local a = math.rad(accDB.minimapAngle)
	btn:ClearAllPoints()
	btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * 80, math.sin(a) * 80)
end

local function CreateMinimapButton()
	local b = CreateFrame("Button", "CoABuffTrackerMinimapButton", Minimap)
	b:SetWidth(31)
	b:SetHeight(31)
	b:SetFrameStrata("MEDIUM")
	b:SetFrameLevel(8)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b:RegisterForDrag("LeftButton")
	b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

	local bg = b:CreateTexture(nil, "BACKGROUND")
	bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	bg:SetWidth(20)
	bg:SetHeight(20)
	bg:SetPoint("TOPLEFT", b, "TOPLEFT", 7, -5)

	local icon = b:CreateTexture(nil, "ARTWORK")
	icon:SetTexture("Interface\\Icons\\Spell_Holy_WordFortitude")
	icon:SetWidth(20)
	icon:SetHeight(20)
	icon:SetPoint("TOPLEFT", b, "TOPLEFT", 7, -5)

	local border = b:CreateTexture(nil, "OVERLAY")
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	border:SetWidth(53)
	border:SetHeight(53)
	border:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
	StrezStyle.Minicarte(b, icon, "buffs", border, bg)

	b:SetScript("OnDragStart", function(self)
		self:SetScript("OnUpdate", function(s)
			local mx, my = Minimap:GetCenter()
			local cx, cy = GetCursorPosition()
			local sc = Minimap:GetEffectiveScale()
			accDB.minimapAngle = math.deg(math.atan2(cy / sc - my, cx / sc - mx))
			UpdateMinimapPos(s)
		end)
	end)
	b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	b:SetScript("OnClick", function(self, button)
		if button == "RightButton" then
			CoABuffTracker_Toggle()
		else
			CoABuffTracker_ToggleConfig()
		end
	end)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("CoA Buff Tracker" .. StrezStyle.signature, 1, 1, 1)
		GameTooltip:AddLine("Clic gauche : configuration", 1, 1, 1)
		GameTooltip:AddLine("Clic droit : afficher / cacher le suivi", 1, 1, 1)
		GameTooltip:AddLine("Glisser : deplacer ce bouton", 0.7, 0.7, 0.7)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)

	UpdateMinimapPos(b)
	if not accDB.minimapShown then b:Hide() end
end

---------------------------------------------------------------------------
-- Commandes
---------------------------------------------------------------------------
local MODE_TEXT = {
	mine = "vos buffs de classe + vos buffs perso",
	none = "vos buffs perso uniquement",
}

local function ListBuffs()
	Print("Mode : " .. (MODE_TEXT[P().mode] or P().mode))
	if #columns == 0 then Print("Aucune colonne affichee.") end
	for _, col in ipairs(columns) do
		local castTxt = col.cast and ("|cff33ff33" .. col.cast .. "|r") or "|cff888888suivi seulement|r"
		Print(string.format("  %s%s : %s", col.custom and "[perso] " or "", col.label, castTxt))
	end
	if #P().custom > 0 then
		Print("Buffs perso (pour /cbt remove) :")
		for i, e in ipairs(P().custom) do
			Print(string.format("  %d. %s", i, table.concat(e.names, " / ")))
		end
	end
end

local function ShowAlts()
	local now = time()
	local any = false
	for key, snap in pairs(accDB.alts) do
		any = true
		local c = snap.class and RAID_CLASS_COLORS[snap.class]
		local color = c and string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255) or "|cffffffff"
		Print(color .. key .. "|r (vu il y a " .. FormatTime(now - snap.time) .. ")")
		if #snap.buffs == 0 then Print("    aucun buff suivi") end
		for _, b in ipairs(snap.buffs) do
			local status
			if not b.present then
				status = "|cffff4444manquant|r"
			elseif not b.remaining then
				status = "|cff33ff33actif|r"
			else
				local left = b.remaining - (now - snap.time)
				status = (left > 0) and ("|cff33ff33" .. FormatTime(left) .. "|r") or "|cffff4444expire|r"
			end
			Print("    " .. b.name .. " : " .. status)
		end
	end
	if not any then Print("Aucun personnage enregistre pour l'instant.") end
end

local function Help()
	Print("Commandes (/cbt ou /coabuff) :")
	Print("  /cbt config  - fenetre de configuration (aussi via le bouton minimap)")
	Print("  /cbt minimap  - afficher / cacher le bouton minimap")
	Print("  /cbt profil [nom | new <nom> | copy <nom> | delete <nom> | auto]  - profils de buffs")
	Print("  /cbt list  - colonnes suivies et sort lance par chacune")
	Print("  /cbt mode mine|none  - afficher vos buffs de classe ou seulement vos buffs perso")
	Print("  /cbt add <sort>[;<variante>]  - ajouter un buff perso (Maj+clic sur un sort du grimoire marche)")
	Print("  /cbt remove <n>  - retirer le buff perso n")
	Print("  /cbt seuil <secondes>  - alerte quand il reste moins (actuel : " .. charDB.threshold .. ")")
	Print("  /cbt solo  - suivre seulement vous / tout le groupe")
	Print("  /cbt next  - infos sur le prochain buff (macro : /click CoABuffTrackerNextButton)")
	Print("  /cbt alts  - etat des buffs de vos autres personnages")
	Print("  /cbt lock | scale <0.5-2.5> | show  (ou glisser le coin bas-droit)")
	Print("Clic sur une case = buff simple, Maj+clic = version Greater.")
end

local function OnSlash(msg)
	msg = Trim(msg or "")
	local cmd, rest = msg:match("^(%S*)%s*(.-)$")
	cmd = (cmd or ""):lower()

	if cmd == "add" or cmd == "ajouter" then
		if rest == "" then Print("Usage : /cbt add <sort>[;<variante>]") return end
		if #P().custom >= MAX_CUSTOM then Print("Maximum " .. MAX_CUSTOM .. " buffs perso.") return end
		local names = {}
		for part in rest:gmatch("[^;]+") do
			local n = Trim(StripLink(part))
			if n ~= "" then names[#names + 1] = n end
		end
		if #names == 0 then return end
		table.insert(P().custom, { names = names })
		Print("Ajoute : " .. table.concat(names, " / "))
		if not GetSpellInfo(names[1]) then
			Print("|cffffaa00Attention :|r '" .. names[1] .. "' n'est pas dans votre grimoire : suivi seulement.")
		end
	elseif cmd == "remove" or cmd == "del" or cmd == "retirer" then
		local n = tonumber(rest)
		if n and P().custom[n] then
			local e = table.remove(P().custom, n)
			Print("Retire : " .. e.names[1])
		else
			Print("Numero invalide. Voir /cbt list")
		end
	elseif cmd == "mode" then
		rest = rest:lower()
		if MODE_TEXT[rest] then
			P().mode = rest
			Print("Mode : " .. MODE_TEXT[rest])
		else
			Print("Usage : /cbt mode mine | none")
			return
		end
	elseif cmd == "list" or cmd == "liste" then
		ListBuffs()
		return
	elseif cmd == "clear" then
		wipe(P().custom)
		Print("Buffs perso retires.")
	elseif cmd == "seuil" or cmd == "threshold" then
		local n = tonumber(rest)
		if n and n >= 0 then
			charDB.threshold = n
			Print("Seuil : " .. n .. " s")
		else
			Print("Usage : /cbt seuil 300")
		end
		return
	elseif cmd == "solo" or cmd == "self" then
		charDB.selfOnly = not charDB.selfOnly
		Print(charDB.selfOnly and "Mode solo : vous seulement." or "Mode groupe : tous les membres.")
	elseif cmd == "next" or cmd == "suivant" then
		Print("Macro : /click CoABuffTrackerNextButton (ou Touches > CoA Buff Tracker).")
		Print(nextButton.target and ("Prochain : " .. nextButton.target) or "Rien a rafraichir.")
		return
	elseif cmd == "alts" or cmd == "persos" then
		SnapshotSelf()
		ShowAlts()
		return
	elseif cmd == "lock" then
		charDB.locked = not charDB.locked
		if charDB.locked then frame.grip:Hide() else frame.grip:Show() end
		Print(charDB.locked and "Fenetre verrouillee." or "Fenetre deverrouillee.")
		return
	elseif cmd == "scale" then
		local n = tonumber(rest)
		if n and n >= 0.5 and n <= 2.5 and not InCombatLockdown() then
			charDB.scale = n
			frame:SetScale(n)
		else
			Print("Usage : /cbt scale 1.2 (hors combat)")
		end
		return
	elseif cmd == "profil" or cmd == "profile" then
		local sub, arg = rest:match("^(%S*)%s*(.-)$")
		sub = (sub or ""):lower()
		if sub == "" or sub == "list" or sub == "liste" then
			Print("Profils (actif : " .. charDB.profile .. ") : " .. table.concat(SortedProfiles(), ", "))
		elseif sub == "new" or sub == "nouveau" then
			CreateProfile(arg)
		elseif sub == "copy" or sub == "copier" then
			CreateProfile(arg, charDB.profile)
		elseif sub == "delete" or sub == "supprimer" then
			DeleteProfile(arg ~= "" and arg or charDB.profile)
		elseif sub == "auto" then
			charDB.autoSwitch = not charDB.autoSwitch
			Print("Changement automatique : " .. (charDB.autoSwitch and "oui" or "non"))
			if charDB.autoSwitch then AutoSwitchProfile() end
		else
			local name = Trim(rest)
			if charDB.profiles[name] then SetProfile(name) else Print("Profil inconnu : " .. name) end
		end
		return
	elseif cmd == "config" or cmd == "options" then
		CoABuffTracker_ToggleConfig()
		return
	elseif cmd == "minimap" then
		accDB.minimapShown = not accDB.minimapShown
		if accDB.minimapShown then CoABuffTrackerMinimapButton:Show() else CoABuffTrackerMinimapButton:Hide() end
		return
	elseif cmd == "show" or cmd == "toggle" then
		CoABuffTracker_Toggle()
		return
	else
		Help()
		return
	end

	if InCombatLockdown() then
		Print("Changement applique a la fin du combat.")
		layoutDirty = true
		return
	end
	Layout()
	Refresh()
	SnapshotSelf()
	if RefreshConfig then RefreshConfig() end
end

SLASH_COABUFFTRACKER1 = "/cbt"
SLASH_COABUFFTRACKER2 = "/coabuff"
SlashCmdList["COABUFFTRACKER"] = OnSlash

---------------------------------------------------------------------------
-- Evenements
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
local tick, snapTimer = 0, 0

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PARTY_MEMBERS_CHANGED")
events:RegisterEvent("RAID_ROSTER_UPDATE")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_LOGOUT")
events:RegisterEvent("SPELLS_CHANGED")
events:RegisterEvent("LEARNED_SPELL_IN_TAB")
events:RegisterEvent("ZONE_CHANGED_NEW_AREA")

events:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 ~= ADDON then return end
		InitDB()
		CreateMainFrame()
		CreateMinimapButton()
		Print("charge. Tapez /cbt pour l'aide.")
	elseif event == "PLAYER_LOGOUT" then
		SnapshotSelf()
	elseif event == "ZONE_CHANGED_NEW_AREA" then
		AutoSwitchProfile()
	elseif event == "PLAYER_REGEN_ENABLED" then
		if layoutDirty then Layout() end
		Refresh()
	elseif frame then
		if event == "PLAYER_ENTERING_WORLD" then AutoSwitchProfile() end
		layoutDirty = true
		if not InCombatLockdown() then Layout() end
		Refresh()
	end
end)

events:SetScript("OnUpdate", function(self, elapsed)
	if not frame then return end
	tick = tick + elapsed
	snapTimer = snapTimer + elapsed
	if tick >= 0.5 then
		tick = 0
		if layoutDirty and not InCombatLockdown() then Layout() end
		Refresh()
	end
	if snapTimer >= 30 then
		snapTimer = 0
		SnapshotSelf()
	end
end)
