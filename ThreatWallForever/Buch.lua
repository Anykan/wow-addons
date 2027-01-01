-- Buch.lua — Kompendium: die Anleitung zu Threat Wall Forever als Buch (Anforderung AP).
-- Öffnen: Linksklick auf den Minimap-Button (ns.toggleBook). Texturen in Media/ (erzeugt von
-- prototyp/TWFBuchTest/texturen-bauen.py und einband-bauen.py, dort liegt auch der alte Prototyp).
--
-- Texte (Single Source of Truth): eigene Buchtexte stehen in Locales/<Sprache>.lua als
-- BOOK_<Schlüssel>. Was es in TWF schon gibt (Einstellungsnamen, Zustände, Rollen, Patchnotes),
-- kommt direkt von dort: über ALIAS (ganzer Text) oder als Platzhalter {SCHLÜSSEL} im Buchtext.
--
-- Kapitel hinzufügen/entfernen/umsortieren: nur die Liste `chapters` unten ändern
-- (+ BOOK_-Texte in allen vier Sprachdateien). Lesezeichen, römische Ziffern und
-- Seitenzahlen ergeben sich automatisch.

local ADDON, ns = ...
local C = ns.Config
local TL = ns.L
local B = C.BOOK
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

-- Maße des Buchs (Config.lua C.BOOK)
local BORDER, TOPM, BOTM = B.BORDER, B.TOPM, B.BOTM
local PW, PH = B.PAGE_W, B.PAGE_H
local BW, BH = BORDER * 2 + PW * 2, TOPM + PH + BOTM
local SPINE_X = BORDER + PW
local PAD = B.PAD
local TW = PW - 2 * PAD
local FLIP_SECONDS = B.FLIP_SECONDS
local PAGE_BOTTOM_LIMIT = PH - B.PAGE_NUMBER_SPACE   -- darunter beginnt die Seitenzahl

-- Balkenfarben wie überall in TWF, Tintenfarben aus C.BOOK
local COL = C.COLOR
local INK, HEAD, FADED, GOLD = B.INK, B.HEAD, B.FADED, B.GOLD

local function fontFrom(objectName, fallback)
    local object = _G[objectName]
    if object and object.GetFont then
        local path = object:GetFont()
        if path then return path end
    end
    return fallback
end
local HFONT = fontFrom("QuestTitleFont", "Fonts\\MORPHEUS.TTF")
local BFONT = fontFrom("GameFontNormal", "Fonts\\FRIZQT__.TTF")

-- Texte -----------------------------------------------------------------

local function E(text) return "|cff8a2c18" .. text .. "|r" end

-- Spielername im Buch ist immer der eigene Charakter
local function PlayerName() return UnitName("player") or "?" end
local function PlayerClassColor()
    local _, class = UnitClass("player")
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return { c.r, c.g, c.b } end
    return { 1, 1, 1 }
end

-- Buchschlüssel, deren Text es in TWF schon gibt (kein BOOK_-Text, nichts doppelt übersetzen)
local ALIAS = {
    CUSTOM_ALERT = "SEC_ALERT",
    CUSTOM_CALL = "SEC_CALL",
    CUSTOM_DISPLAY = "SEC_DISPLAY",
    CUSTOM_TOOLS = "SEC_TOOLS",
    O_ALERT_GROUP = "OPT_ALERT_GROUP_ONLY",
    O_ALERT_TEST = "BTN_ALERT_TEST",
    O_ALPHA_OCCLUDED = "OPT_ALPHA_OCCLUDED",
    O_ALPHA_TARGET = "OPT_ALPHA_TARGET",
    O_BAR_ALPHA = "OPT_BAR_ALPHA",
    O_BAR_STYLE = "OPT_BAR_STYLE",
    O_CLASSIC_LEAD = "OPT_CLASSIC_LEAD",
    O_CLASSIC_PETS = "OPT_CLASSIC_PETS",
    O_CLASSIC_THREAT = "OPT_CLASSIC_THREAT",
    O_DEBUFFS = "OPT_PLATE_DEBUFFS",
    O_EDGE = "OPT_EDGE_FLASH",
    O_HEALTH_PCT = "OPT_HEALTH_PCT",
    O_HIGHLIGHT = "MENU_HIGHLIGHT",
    O_LIST_CALL = "OPT_LIST_CALL",
    O_LIST_LEAD = "OPT_LIST_LEAD",
    O_LIST_THREAT = "OPT_LIST_THREAT",
    O_LOCK = "MENU_LOCK",
    O_MINIMAP = "MENU_MINIMAP",
    O_PALADIN = "OPT_PALADIN_RF",
    O_PLATE_LEAD = "OPT_PLATE_LEAD",
    O_PLATE_LEVEL = "OPT_PLATE_LEVEL",
    O_CASTBAR_ALL = "OPT_CASTBAR_ALL",
    O_PLATE_OVERLAP = "OPT_PLATE_OVERLAP",
    O_STACK_GAP = "OPT_STACK_GAP",
    O_PLATE_SHARED = "OPT_PLATE_SHARED",
    O_RESET = "MENU_RESET_ALL",
    O_RESET_COLORS = "BTN_RESET_COLORS",
    O_ROLE = "OPT_ROLE",
    O_ROLE_SYNC = "OPT_ROLE_SYNC",
    O_ROW_HEALTH = "ROW_HEALTH_COLOR",
    O_ROW_SHOW = "ROW_SHOW",
    O_SHOW_ALL = "MENU_SHOW_ALL",
    O_SHOW_LIST = "OPT_SHOW_LIST",
    O_SOUND = "MENU_SOUND",
    O_SOUND_CHANNEL = "OPT_SOUND_CHANNEL",
    O_SOUND_PICK = "OPT_SOUND_PICK",
    O_SYMBOL_MARKS = "OPT_SYMBOL_MARKS",
    O_TEST_ROWS = "MENU_TEST",
    O_TWF_PLATES = "OPT_TWF_NAMEPLATES",
    ROLE_BTN_DPS = "ROLE_DPS",
    ROLE_BTN_HEAL = "ROLE_HEAL",
    ROLE_BTN_TANK = "ROLE_TANK",
    ST_BLUE = "STATE_BLUE",
    ST_BROWN = "STATE_BROWN",
    ST_FOREIGN = "STATE_FOREIGN",
    ST_GREEN = "STATE_GREEN",
    ST_GREY = "STATE_GREY",
    ST_PULL = "STATE_PULL",
    ST_RED = "STATE_RED",
    ST_YELLOW = "STATE_YELLOW",
    WARN_PAL_HEAD = "OPT_PALADIN_RF",
    WARN_R_HEAD = "SEC_CLASS",
}

-- Rohtext: Patchnotes und ALIAS direkt aus TWF, sonst BOOK_<Schlüssel>
local function raw(key)
    if key == "NEWS_VERSIONS" then return table.concat(C.NEWS.VERSIONS, ",") end
    if ALIAS[key] then return TL[ALIAS[key]] end
    if key:match("^NEWS_") then return TL[key] end
    return TL["BOOK_" .. key]
end

-- Text holen: {SCHLÜSSEL} wird zum TWF-Text, *Sternchen* zu roter Tinte,
-- {name} zum eigenen Charakternamen. Fehlt ein Text, steht der Schlüssel da.
local function L(key)
    local text = raw(key) or key
    text = text:gsub("{([A-Z][A-Z0-9_]*)}", function(k) return TL[k] or k end)
    text = text:gsub("%*(.-)%*", E)
    text = text:gsub("{name}", function() return E(PlayerName()) end)
    return text
end

local function Has(key) return raw(key) ~= nil end

local function playSound(name)
    local id = SOUNDKIT and SOUNDKIT[name]
    if id then PlaySound(id) end
end

local function roman(n)
    local vals = { { 10, "X" }, { 9, "IX" }, { 5, "V" }, { 4, "IV" }, { 1, "I" } }
    local out = ""
    for _, v in ipairs(vals) do
        while n >= v[1] do out = out .. v[2]; n = n - v[1] end
    end
    return out
end

-- Bausteine -------------------------------------------------------------

local function Fill(parent, color, layer)
    local t = parent:CreateTexture(nil, layer or "ARTWORK")
    t:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    return t
end

local function Tex(parent, file, layer)
    local t = parent:CreateTexture(nil, layer or "ARTWORK")
    t:SetTexture(MEDIA .. file)
    return t
end

-- Gekachelt: die Textur wiederholt sich alle `unit` Punkte statt gestreckt zu werden.
local function Tiled(parent, file, layer, w, h, unit)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND")
    t:SetTexture(MEDIA .. file, "REPEAT", "REPEAT")
    t:SetTexCoord(0, w / unit, 0, h / unit)
    return t
end

local function Text(parent, font, size, color, x, y, width, flags)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(font, size, flags or "")
    fs:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    fs:SetShadowOffset(0, 0)
    fs:SetJustifyH("LEFT")
    fs:SetJustifyV("TOP")
    if x then fs:SetPoint("TOPLEFT", x, -y) end
    if width then fs:SetWidth(width) end
    fs:SetSpacing(3)
    return fs
end

local function Outline(frame, color, size)
    size = size or 1
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local e = Fill(frame, color, "BORDER")
        if side == "TOP" or side == "BOTTOM" then
            e:SetPoint(side .. "LEFT"); e:SetPoint(side .. "RIGHT"); e:SetHeight(size)
        else
            e:SetPoint("TOP" .. side); e:SetPoint("BOTTOM" .. side); e:SetWidth(size)
        end
    end
end

-- Balken im TWF-Stil
local function Bar(parent, width, color, left, right)
    local b = CreateFrame("StatusBar", nil, parent)
    b:SetSize(width, 16)
    b:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    b:SetMinMaxValues(0, 100)
    b:SetValue(100)
    b:SetStatusBarColor(color[1], color[2], color[3])
    local bg = Fill(b, { 0, 0, 0, 0.35 }, "BACKGROUND")
    bg:SetAllPoints()
    Outline(b, { 0.20, 0.13, 0.07, 0.8 })
    b.left = Text(b, BFONT, 11, { 1, 1, 1 }, nil, nil, nil, "OUTLINE")
    b.left:SetPoint("LEFT", 5, 0)
    b.left:SetText(left or "")
    b.right = Text(b, BFONT, 11, { 1, 1, 1 }, nil, nil, nil, "OUTLINE")
    b.right:SetPoint("RIGHT", -5, 0)
    b.right:SetText(right or "")
    return b
end

local function InkButton(parent, label, width, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 24)
    local bg = Fill(b, { 0.47, 0.35, 0.16, 0.15 }, "BACKGROUND")
    bg:SetAllPoints()
    b.bg = bg
    Outline(b, { 0.30, 0.20, 0.10, 0.7 })
    local hl = Fill(b, { 0.47, 0.35, 0.16, 0.20 }, "HIGHLIGHT")
    hl:SetAllPoints()
    local fs = Text(b, HFONT, 13, INK)
    fs:SetPoint("CENTER", 0, 0)
    fs:SetJustifyH("CENTER")
    fs:SetText(label)
    b.label = fs
    b:SetScript("OnClick", onClick)
    return b
end

local function RoleIcon(parent, role, size)
    local t = parent:CreateTexture(nil, "OVERLAY")
    t:SetSize(size, size)
    t:SetAtlas("ui-lfg-roleicon-" .. role)
    return t
end

-- Eine Seite, die von oben nach unten gefüllt wird
local function NewPage(frame, number)
    local p = { f = frame, y = PAD }
    function p:H(text)
        local fs = Text(self.f, HFONT, 20, HEAD, PAD, self.y, TW)
        fs:SetText(text)
        self.y = self.y + fs:GetStringHeight() + 5
        local line = Fill(self.f, { FADED[1], FADED[2], FADED[3], 0.6 })
        line:SetSize(90, 1)
        line:SetPoint("TOPLEFT", PAD, -self.y)
        local dot = Fill(self.f, { FADED[1], FADED[2], FADED[3], 0.6 })
        dot:SetSize(3, 3)
        dot:SetPoint("LEFT", line, "RIGHT", 4, 0)
        self.y = self.y + 14
    end
    -- Eine Einstellung: Name (fett) und Erklärung darunter, eingerückt
    function p:Opt(label, text)
        local mark = Fill(self.f, { HEAD[1], HEAD[2], HEAD[3], 0.8 })
        mark:SetSize(4, 4)
        mark:SetPoint("TOPLEFT", PAD - 9, -(self.y + 5))
        local l = Text(self.f, HFONT, 13, HEAD, PAD, self.y, TW)
        l:SetText(label)
        self.y = self.y + l:GetStringHeight() + 2
        local fs = Text(self.f, BFONT, 11, INK, PAD + 6, self.y, TW - 6)
        fs:SetText(text)
        self.y = self.y + fs:GetStringHeight() + 9
    end
    function p:H2(text)
        local fs = Text(self.f, HFONT, 15, HEAD, PAD, self.y, TW)
        fs:SetText(text)
        self.y = self.y + fs:GetStringHeight() + 8
    end
    function p:P(text, color, size)
        local fs = Text(self.f, BFONT, size or 12, color or INK, PAD, self.y, TW)
        fs:SetText(text)
        self.y = self.y + fs:GetStringHeight() + 10
        return fs
    end
    function p:Tip(text)
        local box = CreateFrame("Frame", nil, self.f)
        box:SetPoint("TOPLEFT", PAD, -self.y)
        box:SetWidth(TW)
        local bg = Fill(box, { 0.47, 0.35, 0.16, 0.13 }, "BACKGROUND")
        bg:SetAllPoints()
        local bar = Fill(box, { 0.42, 0.30, 0.15, 0.8 })
        bar:SetPoint("TOPLEFT"); bar:SetPoint("BOTTOMLEFT"); bar:SetWidth(3)
        local fs = Text(box, BFONT, 11, FADED, 12, 7, TW - 20)
        fs:SetText(text)
        local h = fs:GetStringHeight() + 14
        box:SetHeight(h)
        self.y = self.y + h + 10
    end
    function p:Space(n) self.y = self.y + n end
    local num = Text(frame, HFONT, 11, FADED)
    num:SetPoint("BOTTOM", 0, 10)
    num:SetJustifyH("CENTER")
    num:SetText("- " .. number .. " -")
    return p
end

-- Das Buch --------------------------------------------------------------

local book = CreateFrame("Frame", "ThreatWallForeverBook", UIParent)
book:SetSize(BW, BH)
book:SetPoint("CENTER")
book:SetFrameStrata("HIGH")
book:SetMovable(true)
book:EnableMouse(true)
book:SetClampedToScreen(true)
book:RegisterForDrag("LeftButton")
book:SetScript("OnDragStart", book.StartMoving)
book:SetScript("OnDragStop", book.StopMovingOrSizing)
book:Hide()
tinsert(UISpecialFrames, "ThreatWallForeverBook")

local subtitle
do
    local leather = Tiled(book, "Leather", "BACKGROUND", BW, BH, 160)
    leather:SetAllPoints()
    Outline(book, { 0.12, 0.07, 0.03, 1 }, 2)
    local inner = CreateFrame("Frame", nil, book)
    inner:SetPoint("TOPLEFT", 6, -6)
    inner:SetPoint("BOTTOMRIGHT", -6, 6)
    Outline(inner, { 0.80, 0.62, 0.30, 0.35 }, 1)

    local title = Text(book, HFONT, 18, GOLD, BORDER, 14)
    title:SetText("Threat Wall Forever")
    subtitle = Text(book, HFONT, 13, { 0.78, 0.64, 0.40 })
    subtitle:SetPoint("LEFT", title, "RIGHT", 10, -1)

    local close = CreateFrame("Button", nil, book, "UIPanelCloseButton")
    book.closeButton = close
    close:SetPoint("TOPRIGHT", -4, -4)

    -- Seitenstapel unter den Seiten
    local stack2 = Fill(book, { 0.55, 0.45, 0.30, 1 }, "BORDER")
    stack2:SetPoint("TOPLEFT", BORDER - 6, -(TOPM - 2))
    stack2:SetPoint("BOTTOMRIGHT", -(BORDER - 6), BOTM - 7)
    local stack1 = Fill(book, { 0.86, 0.79, 0.63, 1 }, "BORDER")
    stack1:SetDrawLayer("BORDER", 1)
    stack1:SetPoint("TOPLEFT", BORDER - 4, -(TOPM - 1))
    stack1:SetPoint("BOTTOMRIGHT", -(BORDER - 4), BOTM - 4)
end

local pages = {}
for side = 1, 2 do
    local pf = CreateFrame("Frame", nil, book)
    pf:SetSize(PW, PH)
    pf:SetPoint("TOPLEFT", side == 1 and BORDER or SPINE_X, -TOPM)
    local paper = Tiled(pf, "Paper", "BACKGROUND", PW, PH, 180)
    paper:SetAllPoints()
    local burn = Tex(pf, "PageShade", "BORDER")
    burn:SetAllPoints()
    local spine = Tex(pf, "Shade", "ARTWORK")
    spine:SetWidth(38)
    spine:SetAlpha(0.45)
    if side == 1 then
        spine:SetPoint("TOPRIGHT"); spine:SetPoint("BOTTOMRIGHT")
    else
        spine:SetPoint("TOPLEFT"); spine:SetPoint("BOTTOMLEFT")
        spine:SetTexCoord(1, 0, 0, 1)
    end
    pages[side] = pf
end
local spineLine = Fill(pages[2], { 0.25, 0.15, 0.07, 0.6 }, "OVERLAY")
spineLine:SetSize(1, PH)
spineLine:SetPoint("TOPLEFT")

-- Bildschirmrand-Warnung (für das Beispiel im Kapitel Warnungen)
local edge
local function FlashEdge()
    if not edge then
        edge = CreateFrame("Frame", nil, UIParent)
        edge:SetAllPoints()
        edge:SetFrameStrata("FULLSCREEN_DIALOG")
        edge:EnableMouse(false)
        local function side(point1, point2, w, h, coords)
            local t = Tex(edge, "Shade", "OVERLAY")
            t:SetPoint(point1); t:SetPoint(point2)
            if w then t:SetWidth(w) else t:SetHeight(h) end
            t:SetTexCoord(unpack(coords))
            t:SetVertexColor(1, 0.1, 0.05)
        end
        side("TOPLEFT", "BOTTOMLEFT", 90, nil, { 1, 0, 0, 1 })
        side("TOPRIGHT", "BOTTOMRIGHT", 90, nil, { 0, 1, 0, 1 })
        side("TOPLEFT", "TOPRIGHT", nil, 90, { 1, 0, 0, 0, 1, 1, 0, 1 })
        side("BOTTOMLEFT", "BOTTOMRIGHT", nil, 90, { 0, 0, 1, 0, 0, 1, 1, 1 })
        edge:SetScript("OnUpdate", function(self, elapsed)
            self.t = self.t + elapsed
            if self.t >= 1.8 then self:Hide() return end
            self:SetAlpha(0.15 + 0.85 * math.abs(math.sin(self.t * math.pi / 0.6)))
        end)
    end
    edge.t = 0
    edge:Show()
end

-- Kapitel ---------------------------------------------------------------
-- key: Präfix der Texte in den Sprachdateien (<key>_NAME = Name am Lesezeichen)

-- Farbbalken untereinander: { Farbname aus COL, Textschlüssel }
local function StateBars(p, rows)
    for _, r in ipairs(rows) do
        local b = Bar(p.f, TW, COL[r[1]], L(r[2]))
        b:SetPoint("TOPLEFT", PAD, -p.y)
        p.y = p.y + 22
    end
end

-- Beispiel-Nameplates nebeneinander auf dunklem Grund. Pro Eintrag: role (Symbol
-- über dem Gegner, optional), who (Name daneben, optional), mob, color, caption.
local function DemoPlates(p, plates)
    local demo = CreateFrame("Frame", nil, p.f)
    demo:SetSize(TW, 112)
    demo:SetPoint("TOPLEFT", PAD, -(p.y + 4))
    local bg = Fill(demo, { 0.10, 0.08, 0.06, 0.80 }, "BACKGROUND")
    bg:SetAllPoints()
    Outline(demo, { 0.30, 0.20, 0.10, 0.9 })
    local slot = TW / #plates
    for i, pl in ipairs(plates) do
        local x = slot * (i - 0.5)
        if pl.role then
            local icon = RoleIcon(demo, pl.role, 16)
            if pl.who then
                local who = Text(demo, BFONT, 11, pl.whoColor or { 1, 1, 1 }, nil, nil, nil, "OUTLINE")
                who:SetPoint("TOP", demo, "TOPLEFT", x + 9, -12)
                who:SetText(pl.who)
                icon:SetPoint("RIGHT", who, "LEFT", -3, 0)
            else
                icon:SetPoint("TOP", demo, "TOPLEFT", x, -10)
            end
        end
        local name = Text(demo, BFONT, 12, { 1, 0.82, 0.2 }, nil, nil, nil, "OUTLINE")
        name:SetPoint("TOP", demo, "TOPLEFT", x, -32)
        name:SetText(L(pl.mob))
        local bar = Bar(demo, slot - 20, pl.color, "", "")
        bar:SetPoint("TOP", demo, "TOPLEFT", x, -50)
        local cap = Text(demo, BFONT, 10, { 0.75, 0.68, 0.55 })
        cap:SetPoint("TOP", demo, "TOPLEFT", x, -74)
        cap:SetWidth(slot - 10)
        cap:SetJustifyH("CENTER")
        cap:SetText(L(pl.caption))
    end
    p.y = p.y + 124
end

-- vorab bekannt machen, weil das Inhaltsverzeichnis sie beim Aufbau braucht
local chapters, spreads, ShowSpread

-- Patchnotes (Kapitel IX) ---------------------------------------------------
-- Texte kommen aus TWF (patchnotes-uebernehmen.py). Erste Seite: Übersicht aller
-- Versionen wie ein Inhaltsverzeichnis (klickbar). Jede Version beginnt auf einer
-- neuen Seite; ist sie länger, wird sie gemessen und automatisch umbrochen.

local PATCH_SECTIONS = {
    { key = "NEW", color = { 0.22, 0.45, 0.12 } },      -- Neu: grüne Tinte
    { key = "CHANGED", color = { 0.13, 0.30, 0.55 } },  -- Geändert: blaue Tinte
    { key = "FIXED", color = { 0.62, 0.30, 0.06 } },    -- Behoben: braune Tinte
}


local function PatchVersions()
    local list = {}
    for v in (L("NEWS_VERSIONS") .. ","):gmatch("([^,]+),") do list[#list + 1] = v end
    return list
end

-- Bausteine einer Version: Kopf, Hinweis, Abschnitte mit ihren Punkten
local function VersionBlocks(v)
    local key = "NEWS_" .. v:gsub("%.", "_")
    local blocks = { { kind = "head", text = L("NEWS_VERSION"):format(v) } }
    if Has(key .. "_NOTE") then blocks[#blocks + 1] = { kind = "note", text = L(key .. "_NOTE") } end
    if Has(key .. "_INTRO") then blocks[#blocks + 1] = { kind = "intro", text = L(key .. "_INTRO") } end
    for _, sec in ipairs(PATCH_SECTIONS) do
        if Has(key .. "_" .. sec.key) then
            blocks[#blocks + 1] = { kind = "sec", text = L("NEWS_SEC_" .. sec.key), color = sec.color }
            for item in (L(key .. "_" .. sec.key) .. "\n"):gmatch("(.-)\n") do
                local a, b = item:match("^(.-) – (.*)$")
                blocks[#blocks + 1] = { kind = "item", text = a and (E(a) .. " – " .. b) or item }
            end
        end
    end
    return blocks
end

local INDEX_ROW_H = 26   -- Höhe einer Zeile der Versionsliste (Zeile 22 + Abstand)

-- Zeile wie im Inhaltsverzeichnis: Text, Punktlinie, Seitenzahl; Klick blättert hin
local function IndexRow(p, label, pageNo, onClick)
    local row = CreateFrame("Button", nil, p.f)
    row:SetPoint("TOPLEFT", PAD - 4, -p.y)
    row:SetSize(TW + 8, 22)
    local hl = Fill(row, { 0.47, 0.35, 0.16, 0.18 }, "HIGHLIGHT")
    hl:SetAllPoints()
    local name = Text(row, BFONT, 13, INK)
    name:SetPoint("LEFT", 4, 0)
    name:SetText(label)
    local page = Text(row, HFONT, 13, HEAD)
    page:SetPoint("RIGHT", -4, 0)
    page:SetJustifyH("RIGHT")
    page:SetText(tostring(pageNo))
    local x1 = 4 + name:GetStringWidth() + 6
    local x2 = TW + 4 - page:GetStringWidth() - 8
    for x = x1, x2, 6 do
        local dot = Fill(row, { FADED[1], FADED[2], FADED[3], 0.7 })
        dot:SetSize(2, 2)
        dot:SetPoint("LEFT", x, -4)
    end
    row:SetScript("OnClick", onClick)
    p.y = p.y + INDEX_ROW_H
end

local function RenderBlock(p, b)
    -- Versionsliste: Kopf (Überschrift, Einleitung, Hinweis auf CurseForge), dann eine Zeile je
    -- Version. Einzelne Bausteine, damit die Liste bei vielen Versionen auf der nächsten Seite
    -- weitergeht (Release-Regel 1).
    if b.kind == "indexhead" then
        p:H(L("PATCH_HEAD"))
        p:P(L("PATCH_INTRO"), FADED, 11)
        p:Tip(L("PATCH_MORE"))
    elseif b.kind == "indexrow" then
        local ch
        for _, c in ipairs(chapters) do if c.key == "PATCH" then ch = c end end
        local idx = b.pageOf[b.version]                     -- Seite innerhalb des Kapitels
        local pageNo = (ch.first - 1) * 2 + idx
        local target = ch.first + math.floor((idx - 1) / 2)
        IndexRow(p, L("NEWS_VERSION"):format(b.version), pageNo, function() ShowSpread(target, true) end)
    elseif b.kind == "head" then
        p:H(b.text)
    elseif b.kind == "note" then
        p:P(b.text, { 0.62, 0.18, 0.08 }, 11)
    elseif b.kind == "intro" then
        p:P(b.text, nil, 11)
    elseif b.kind == "sec" then
        local fs = Text(p.f, HFONT, 14, b.color, PAD, p.y, TW)
        fs:SetText(b.text)
        p.y = p.y + fs:GetStringHeight() + 4
    elseif b.kind == "item" then
        local dot = Fill(p.f, { HEAD[1], HEAD[2], HEAD[3], 0.8 })
        dot:SetSize(3, 3)
        dot:SetPoint("TOPLEFT", PAD + 2, -(p.y + 6))
        local fs = Text(p.f, BFONT, 11, INK, PAD + 10, p.y, TW - 10)
        fs:SetText(b.text)
        p.y = p.y + fs:GetStringHeight() + 5
    end
end

local function PatchSpreads()
    local versions = PatchVersions()
    local scratch = CreateFrame("Frame", nil, book)
    scratch:SetAllPoints(pages[1])
    scratch:SetAlpha(0)
    local function height(b)
        local p = NewPage(scratch, 0)
        RenderBlock(p, b)
        return p.y - PAD
    end
    -- Versionsliste auf so viele Seiten wie nötig verteilen
    local pageOf = {}
    local list, cur, y = {}, {}, PAD
    local function put(b, h)
        if y + h > PAGE_BOTTOM_LIMIT and #cur > 0 then
            list[#list + 1] = cur
            cur, y = {}, PAD
        end
        cur[#cur + 1] = b
        y = y + h
    end
    put({ kind = "indexhead" }, height({ kind = "indexhead" }))
    for _, v in ipairs(versions) do
        put({ kind = "indexrow", version = v, pageOf = pageOf }, INDEX_ROW_H)
    end
    list[#list + 1] = cur
    -- jede Version beginnt auf einer neuen Seite
    for _, v in ipairs(versions) do
        local blocks = VersionBlocks(v)
        local hs = {}
        for i, b in ipairs(blocks) do hs[i] = height(b) end
        pageOf[v] = #list + 1
        local cur, y = {}, PAD
        for i, b in ipairs(blocks) do
            local need = hs[i]
            if b.kind ~= "item" and hs[i + 1] then need = need + hs[i + 1] end
            if y + need > PAGE_BOTTOM_LIMIT and #cur > 0 then
                list[#list + 1] = cur
                cur, y = {}, PAD
            end
            cur[#cur + 1] = b
            y = y + hs[i]
        end
        list[#list + 1] = cur
    end
    scratch:Hide()
    local result = {}
    for i = 1, #list, 2 do
        local l, r = list[i], list[i + 1]
        result[#result + 1] = {
            left = function(p) for _, b in ipairs(l) do RenderBlock(p, b) end end,
            right = function(p) if r then for _, b in ipairs(r) do RenderBlock(p, b) end end end,
        }
    end
    return result
end

-- Selbstfüllende Kapitel (Nutzer 2026-11-20: „das Selbstfüllende sollte fürs ganze Buch sein“).
-- Ein Kapitel ist eine Folge von Bausteinen (Überschrift, Absatz, Hinweis, Einstellung,
-- Beispiel …). Beim Aufbau wird jeder Baustein gemessen und der Reihe nach auf die Seiten
-- verteilt; passt er nicht mehr, beginnt eine neue Seite. Jedes Kapitel beginnt auf einer
-- neuen Doppelseite. Überschriften und Sätze, die mit „:“ enden, bleiben beim nächsten
-- Baustein. B.Break() erzwingt eine neue Seite (z. B. Inhaltsverzeichnis rechts).

local function CollectBlocks(fill)
    local blocks = {}
    local function add(b) blocks[#blocks + 1] = b end
    local B = {}
    function B.H(key) add({ kind = "H", key = key }) end
    function B.H2(key) add({ kind = "H2", key = key }) end
    function B.P(key, color, size) add({ kind = "P", key = key, color = color, size = size }) end
    function B.Tip(key) add({ kind = "Tip", key = key }) end
    function B.Opts(names) for _, n in ipairs(names) do add({ kind = "Opt", key = n }) end end
    function B.States(rows) add({ kind = "States", rows = rows }) end
    function B.Space(n) add({ kind = "Space", n = n }) end
    function B.Fn(fn) add({ kind = "Fn", fn = fn }) end       -- Beispiel/Vorführung: zeichnet selbst
    function B.Break() add({ kind = "Break" }) end
    fill(B)
    return blocks
end

local function RenderFlow(p, b)
    if b.kind == "H" then
        p:H(L(b.key))
    elseif b.kind == "H2" then
        p:H2(L(b.key))
    elseif b.kind == "P" then
        p:P(L(b.key), b.color, b.size)
    elseif b.kind == "Tip" then
        p:Tip(L(b.key))
    elseif b.kind == "Opt" then
        p:Opt(L("O_" .. b.key), L("OT_" .. b.key))
    elseif b.kind == "States" then
        StateBars(p, b.rows)
    elseif b.kind == "Space" then
        p:Space(b.n)
    elseif b.kind == "Fn" then
        b.fn(p)
    end
end

-- bleibt beim nächsten Baustein: Überschriften und einleitende Sätze („… wähle eine Rolle:“)
local function keepsWithNext(b)
    if b.kind == "H" or b.kind == "H2" then return true end
    return b.kind == "P" and (raw(b.key) or ""):find(":%s*$") ~= nil
end

local function FlowSpreads(blocks)
    local scratch = CreateFrame("Frame", nil, book)
    scratch:SetAllPoints(pages[1])
    scratch:SetAlpha(0)
    local hs = {}
    for i, b in ipairs(blocks) do
        if b.kind == "Break" then
            hs[i] = 0
        else
            local p = NewPage(scratch, 0)
            RenderFlow(p, b)
            hs[i] = p.y - PAD
        end
    end
    scratch:Hide()
    local list, cur, y = {}, {}, PAD
    local function newPage()
        list[#list + 1] = cur
        cur, y = {}, PAD
    end
    for i, b in ipairs(blocks) do
        if b.kind == "Break" then
            if #cur > 0 then newPage() end
        elseif not (b.kind == "Space" and #cur == 0) then   -- Abstand oben auf einer Seite weglassen
            local need = hs[i]
            local j = i
            while blocks[j] and keepsWithNext(blocks[j]) do
                j = j + 1
                while blocks[j] and blocks[j].kind == "Space" do need = need + hs[j]; j = j + 1 end
                if blocks[j] and blocks[j].kind ~= "Break" then need = need + hs[j] else break end
            end
            if y + need > PAGE_BOTTOM_LIMIT and #cur > 0 then newPage() end
            cur[#cur + 1] = b
            y = y + hs[i]
        end
    end
    list[#list + 1] = cur
    local result = {}
    for i = 1, #list, 2 do
        local l, r = list[i], list[i + 1]
        result[#result + 1] = {
            left = function(p) for _, b in ipairs(l) do RenderFlow(p, b) end end,
            right = function(p) if r then for _, b in ipairs(r) do RenderFlow(p, b) end end end,
        }
    end
    return result
end

-- Knöpfe "III  Tank" usw., die direkt in das genannte Kapitel blättern
local function SeeAlso(p, keys)
    local w = (TW - 6 * (#keys - 1)) / #keys
    for i, key in ipairs(keys) do
        for ci, ch in ipairs(chapters) do
            if ch.key == key then
                local btn = InkButton(p.f, roman(ci) .. "  " .. L(key .. "_NAME"), w,
                    function() ShowSpread(ch.first, true) end)
                btn:SetPoint("TOPLEFT", PAD + (i - 1) * (w + 6), -p.y)
            end
        end
    end
    p.y = p.y + 32
end

chapters = {
    {
        -- Startseite: links Willkommensgruß, rechts Inhaltsverzeichnis
        key = "WELCOME", color = { 0.55, 0.16, 0.11 },
        blocks = function(B)
            B.H("WELCOME_L_HEAD")
            B.P("WELCOME_L_P1")
            B.P("WELCOME_L_P2")
            B.H2("WELCOME_R_HEAD")
            -- jede Rolle ist anklickbar und blättert in ihr Kapitel
            B.Fn(function(p)
                local roles = { { "tank", "ROLE_TANK", "TANK" }, { "healer", "ROLE_HEALER", "HEAL" }, { "dps", "ROLE_DPS", "DPS" } }
                for _, r in ipairs(roles) do
                    local icon = RoleIcon(p.f, r[1], 24)
                    icon:SetPoint("TOPLEFT", PAD - 3, -(p.y - 4))
                    local fs = Text(p.f, BFONT, 12, INK, PAD + 28, p.y, TW - 28)
                    fs:SetText(L(r[2]))
                    local h = math.max(22, fs:GetStringHeight())
                    local link = CreateFrame("Button", nil, p.f)
                    link:SetPoint("TOPLEFT", PAD - 6, -(p.y - 6))
                    link:SetSize(TW + 10, h + 8)
                    local hl = Fill(link, { 0.47, 0.35, 0.16, 0.18 }, "HIGHLIGHT")
                    hl:SetAllPoints()
                    link:SetScript("OnClick", function()
                        for _, ch in ipairs(chapters) do
                            if ch.key == r[3] then ShowSpread(ch.first, true) end
                        end
                    end)
                    p.y = p.y + h + 8
                end
            end)
            B.Space(4)
            B.P("WELCOME_R_P")
            B.P("WELCOME_MORE", FADED, 11)
            -- Inhaltsverzeichnis immer auf eigener Seite
            B.Break()
            B.H("TOC_HEAD")
            B.P("TOC_CLICK", FADED, 11)
            -- baut sich aus der Kapitel-Liste: Ziffer, Name, Punktlinie, Seitenzahl
            B.Fn(function(p)
                for ci, ch in ipairs(chapters) do
                    local row = CreateFrame("Button", nil, p.f)
                    row:SetPoint("TOPLEFT", PAD - 4, -p.y)
                    row:SetSize(TW + 8, 22)
                    local hl = Fill(row, { 0.47, 0.35, 0.16, 0.18 }, "HIGHLIGHT")
                    hl:SetAllPoints()
                    local num = Text(row, HFONT, 13, HEAD)
                    num:SetPoint("LEFT", 4, 0)
                    num:SetText(roman(ci))
                    local name = Text(row, BFONT, 13, INK)
                    name:SetPoint("LEFT", 36, 0)
                    name:SetText(L(ch.key .. "_NAME"))
                    local page = Text(row, HFONT, 13, HEAD)
                    page:SetPoint("RIGHT", -4, 0)
                    page:SetJustifyH("RIGHT")
                    page:SetText(tostring((ch.first - 1) * 2 + 1))
                    local x1 = 36 + name:GetStringWidth() + 6
                    local x2 = TW + 4 - page:GetStringWidth() - 8
                    for x = x1, x2, 6 do
                        local dot = Fill(row, { FADED[1], FADED[2], FADED[3], 0.7 })
                        dot:SetSize(2, 2)
                        dot:SetPoint("LEFT", x, -4)
                    end
                    row:SetScript("OnClick", function() ShowSpread(ch.first, true) end)
                    p.y = p.y + 26
                end
            end)
        end,
    },
    {
        key = "LIST", color = { 0.18, 0.38, 0.22 },
        blocks = function(B)
            -- Rolle wählen: von Hand (Rollensymbol im Fensterkopf) oder automatisch
            B.H("LIST_ROLE_HEAD")
            B.P("LIST_ROLE_P")
            B.H2("LIST_ROLE_MANUAL")
            -- Nachbau des TWF-Fensterkopfs; Klick aufs Symbol schaltet wie im Spiel weiter
            B.Fn(function(p)
                local head = CreateFrame("Frame", nil, p.f)
                head:SetSize(TW, 28)
                head:SetPoint("TOPLEFT", PAD, -p.y)
                local hbg = Fill(head, { 0.08, 0.08, 0.10, 0.92 }, "BACKGROUND")
                hbg:SetAllPoints()
                Outline(head, { 0.30, 0.20, 0.10, 0.9 })
                local title = Text(head, BFONT, 11, { 1, 0.82, 0 })
                title:SetPoint("LEFT", 8, 0)
                title:SetText("Threat Wall Forever " .. (ns.VERSION or ""):gsub("%-dev$", ""))
                local btn = CreateFrame("Button", nil, head)
                btn:SetSize(20, 20)
                btn:SetPoint("RIGHT", -8, 0)
                local icon = btn:CreateTexture(nil, "ARTWORK")
                icon:SetAllPoints()
                local hl = btn:CreateTexture(nil, "HIGHLIGHT")
                hl:SetAllPoints()
                hl:SetColorTexture(1, 1, 1, 0.25)
                local ring = CreateFrame("Frame", nil, btn)
                ring:SetPoint("TOPLEFT", -3, 3)
                ring:SetPoint("BOTTOMRIGHT", 3, -3)
                Outline(ring, { 1, 0.85, 0.3, 1 }, 2)
                local t = 0
                ring:SetScript("OnUpdate", function(self, elapsed)
                    t = t + elapsed
                    self:SetAlpha(0.3 + 0.7 * math.abs(math.sin(t * 2.5)))
                end)
                local cycle = { { "tank", "ROLE_BTN_TANK" }, { "dps", "ROLE_BTN_DPS" }, { "healer", "ROLE_BTN_HEAL" } }
                local idx = 1
                local current = Text(head, BFONT, 11, { 1, 1, 1 })
                current:SetPoint("RIGHT", btn, "LEFT", -8, 0)
                local function show()
                    icon:SetAtlas("ui-lfg-roleicon-" .. cycle[idx][1])
                    current:SetText(L(cycle[idx][2]))
                end
                btn:SetScript("OnClick", function()
                    idx = idx % #cycle + 1
                    show()
                    playSound("IG_MAINMENU_OPTION_CHECKBOX_ON")
                end)
                show()
                p.y = p.y + 36
            end)
            B.P("LIST_ROLE_MANUAL_P")
            B.H2("LIST_ROLE_AUTO")
            B.P("LIST_ROLE_AUTO_P")
            -- Farben je nach Rolle: Umschalter Tank / DD / Heal, die Balken
            -- erklären sich passend zur gewählten Rolle (braun gibt es nur beim Tank)
            B.H("LIST_L_HEAD")
            B.P("LIST_L_P")
            B.Fn(function(p)
                local rows = {
                    { COL.green, "MOB_WOLF", { tank = "TANK_ST_GREEN", dps = "DPS_ST_GREEN" } },
                    { COL.yellow, "MOB_BANDIT", { tank = "TANK_ST_YELLOW", dps = "DPS_ST_YELLOW" } },
                    { COL.red, "MOB_OGRE", { tank = "TANK_ST_RED", dps = "DPS_ST_RED" } },
                    { COL.brown, "MOB_GOLEM", { tank = "TANK_ST_BROWN" } },
                    { COL.blue, "MOB_SCOUT", { tank = "STATE_NOT_YOU", dps = "STATE_NOT_YOU" } },
                }
                local bars = {}
                for i, r in ipairs(rows) do bars[i] = Bar(p.f, TW, r[1], L(r[2]), "") end
                local buttons = {}
                local top = p.y + 34
                local function select(role)
                    local key = role == "tank" and "tank" or "dps"
                    local y = top
                    for i, r in ipairs(rows) do
                        local b = bars[i]
                        b:ClearAllPoints()
                        if r[3][key] then
                            b.right:SetText(L(r[3][key]))
                            b:SetPoint("TOPLEFT", PAD, -y)
                            b:Show()
                            y = y + 22
                        else
                            b:Hide()
                        end
                    end
                    for name, btn in pairs(buttons) do
                        btn.bg:SetAlpha(name == role and 1 or 0.35)
                        btn.label:SetTextColor(unpack(name == role and HEAD or FADED))
                    end
                end
                local w = (TW - 12) / 3
                for i, role in ipairs({ "tank", "dps", "heal" }) do
                    local btn = InkButton(p.f, L("ROLE_BTN_" .. role:upper()), w, function()
                        select(role)
                        playSound("IG_MAINMENU_OPTION_CHECKBOX_ON")
                    end)
                    btn:SetPoint("TOPLEFT", PAD + (i - 1) * (w + 6), -p.y)
                    buttons[role] = btn
                end
                select("tank")
                p.y = top + #rows * 22 + 6
            end)
            B.P("LIST_L_NOTE", FADED, 11)
            -- Nur Probleme oder alle Gegner: Live-Beispiel mit Schalter
            B.H("LIST_ALL_HEAD")
            B.P("LIST_ALL_P1")
            B.P("LIST_ALL_P2")
            B.Fn(function(p)
                local rows = {
                    { COL.green, "MOB_WOLF", "STATE_OK", false },
                    { COL.yellow, "MOB_BANDIT", "STATE_TIGHT", true },
                    { COL.green, "MOB_GOLEM", "STATE_OK", false },
                    { COL.red, "MOB_OGRE", "STATE_PROBLEM", true },
                }
                local bars = {}
                for i, r in ipairs(rows) do
                    bars[i] = Bar(p.f, TW - 20, r[1], L(r[2]), L(r[3]))
                    bars[i].problem = r[4]
                end
                local top = p.y + 34
                local showAll = false
                local btn
                local function layout()
                    local y = top
                    for _, b in ipairs(bars) do
                        b:ClearAllPoints()
                        if showAll or b.problem then
                            b:SetPoint("TOPLEFT", PAD + 10, -y)
                            b:Show()
                            y = y + 22
                        else
                            b:Hide()
                        end
                    end
                    btn.label:SetText(L(showAll and "LIST_ALL_BTN_ON" or "LIST_ALL_BTN_OFF"))
                end
                btn = InkButton(p.f, "", TW - 20, function()
                    showAll = not showAll
                    layout()
                    playSound("IG_MAINMENU_OPTION_CHECKBOX_ON")
                end)
                btn:SetPoint("TOPLEFT", PAD + 10, -p.y)
                layout()
                p.y = top + #rows * 22
            end)
            -- Das Rollensymbol vor dem Namen
            B.H("LIST_SYM_HEAD")
            B.P("LIST_SYM_P1")
            B.Fn(function(p)
                local rows = {
                    { "tank", COL.green, "MOB_WOLF", "SYM_ROW_TANK" },
                    { "healer", COL.yellow, "MOB_OGRE", "SYM_ROW_HEALER" },
                    { nil, COL.red, "MOB_BANDIT", "SYM_ROW_YOU" },
                }
                for _, r in ipairs(rows) do
                    if r[1] then
                        local icon = RoleIcon(p.f, r[1], 20)
                        icon:SetPoint("TOPLEFT", PAD, -(p.y - 2))
                    end
                    local b = Bar(p.f, TW - 24, r[2], L(r[3]), L(r[4]))
                    b:SetPoint("TOPLEFT", PAD + 24, -p.y)
                    p.y = p.y + 24
                end
                p:Space(6)
            end)
            B.P("LIST_SYM_P2")
            B.Tip("LIST_SYM_TIP")
            -- Gut zu wissen: Ziel-Rahmen und Farben
            B.H("LIST_R_HEAD")
            B.P("LIST_R_P1")
            B.Fn(function(p)
                local b = Bar(p.f, TW - 20, { 0.85, 0.66, 0.10 }, L("MOB_BANDIT"), L("STATE_TIGHT"))
                b:SetPoint("TOPLEFT", PAD + 10, -p.y)
                local glow = CreateFrame("Frame", nil, b)
                glow:SetPoint("TOPLEFT", -3, 3)
                glow:SetPoint("BOTTOMRIGHT", 3, -3)
                Outline(glow, { 1, 0.85, 0.3, 1 }, 2)
                local t = 0
                glow:SetScript("OnUpdate", function(self, elapsed)
                    t = t + elapsed
                    self:SetAlpha(0.35 + 0.65 * math.abs(math.sin(t * 2.5)))
                end)
                p.y = p.y + 30
            end)
            B.P("LIST_R_COLORS")
            -- Größe und Aussehen der Liste
            B.H("LIST_SIZE_HEAD")
            B.P("LIST_R_TIP")
            B.P("LIST_SIZE_LOOK")
            B.Tip("LIST_SIZE_TEST")
        end,
    },
    {
        key = "TANK", color = { 0.45, 0.45, 0.50 },
        blocks = function(B)
            B.H("TANK_L_HEAD")
            B.P("TANK_L_P")
            B.H2("ROLE_COLORS_HEAD")
            B.States({
                { "green", "TANK_ST_GREEN" }, { "yellow", "TANK_ST_YELLOW" }, { "red", "TANK_ST_RED" },
                { "brown", "TANK_ST_BROWN" }, { "yellow", "TANK_ST_PULL" },
            })
            B.Space(8)
            B.Tip("TANK_R_TIP")
            B.H("TANK_R_HEAD")
            B.P("TANK_R_P1")
            B.Fn(function(p)
                local b = Bar(p.f, TW, COL.green, "400 %", L("MOB_OGRE"))
                b:SetPoint("TOPLEFT", PAD, -p.y)
                p.y = p.y + 28
            end)
            B.P("TANK_R_SETTINGS", nil, 11)
            -- Wen greift er an? Zwei Beispiel-Nameplates im Tank-Modus
            B.H("TANK_R_H2")
            B.P("TANK_R_P2")
            B.Fn(function(p)
                local demo = CreateFrame("Frame", nil, p.f)
                demo:SetSize(TW, 112)
                demo:SetPoint("TOPLEFT", PAD, -(p.y + 4))
                local bg = Fill(demo, { 0.10, 0.08, 0.06, 0.80 }, "BACKGROUND")
                bg:SetAllPoints()
                Outline(demo, { 0.30, 0.20, 0.10, 0.9 })
                local half = TW / 2
                local plates = {
                    { x = half / 2, role = "healer", who = L("SAMPLE_PLAYER"), whoColor = { 1, 1, 1 },
                      mob = "MOB_OGRE", color = COL.red, caption = "TANK_WHO_HEALER" },
                    { x = half + half / 2, mob = "MOB_WOLF", color = COL.green, caption = "TANK_WHO_YOU" },
                }
                for _, pl in ipairs(plates) do
                    if pl.role then
                        local who = Text(demo, BFONT, 11, pl.whoColor, nil, nil, nil, "OUTLINE")
                        who:SetPoint("TOP", demo, "TOPLEFT", pl.x + 9, -12)
                        who:SetText(pl.who)
                        local icon = RoleIcon(demo, pl.role, 16)
                        icon:SetPoint("RIGHT", who, "LEFT", -3, 0)
                    end
                    local name = Text(demo, BFONT, 12, { 1, 0.82, 0.2 }, nil, nil, nil, "OUTLINE")
                    name:SetPoint("TOP", demo, "TOPLEFT", pl.x, -32)
                    name:SetText(L(pl.mob))
                    local bar = Bar(demo, half - 24, pl.color, "", "")
                    bar:SetPoint("TOP", demo, "TOPLEFT", pl.x, -50)
                    local cap = Text(demo, BFONT, 10, { 0.75, 0.68, 0.55 })
                    cap:SetPoint("TOP", demo, "TOPLEFT", pl.x, -76)
                    cap:SetWidth(half - 16)
                    cap:SetJustifyH("CENTER")
                    cap:SetText(L(pl.caption))
                end
                p.y = p.y + 124
            end)
            -- Zwei Tanks: braun und "ziehst vom Tank"
            B.H("TANK_TWO_HEAD")
            B.P("TANK_TWO_P1")
            B.Fn(function(p)
                local b1 = Bar(p.f, TW, COL.brown, L("MOB_GOLEM"), L("TANK_ST_BROWN"))
                b1:SetPoint("TOPLEFT", PAD, -p.y)
                p.y = p.y + 30
            end)
            B.P("TANK_TWO_P2")
            B.Fn(function(p)
                local b2 = Bar(p.f, TW, COL.yellow, L("MOB_BANDIT"), L("TANK_ST_PULL"))
                b2:SetPoint("TOPLEFT", PAD, -p.y)
                local glow = CreateFrame("Frame", nil, b2)
                glow:SetPoint("TOPLEFT", -3, 3)
                glow:SetPoint("BOTTOMRIGHT", 3, -3)
                Outline(glow, { 1, 0.85, 0.1, 1 }, 2)
                local t = 0
                glow:SetScript("OnUpdate", function(self, elapsed)
                    t = t + elapsed
                    self:SetAlpha(0.2 + 0.8 * math.abs(math.sin(t * 4)))
                end)
                p.y = p.y + 30
            end)
        end,
    },
    {
        key = "DPS", color = { 0.62, 0.30, 0.10 },
        blocks = function(B)
            B.H("DPS_L_HEAD")
            B.P("DPS_L_P")
            B.H2("ROLE_COLORS_HEAD")
            B.States({ { "green", "DPS_ST_GREEN" }, { "yellow", "DPS_ST_YELLOW" }, { "red", "DPS_ST_RED" } })
            B.Space(4)
            B.P("DPS_L_P2")
            B.H("DPS_R_HEAD")
            B.P("DPS_R_P")
            -- drei Beispiel-Nameplates im DD-Modus: nur das Rollensymbol, kein Name
            B.Fn(function(p)
                DemoPlates(p, {
                    { role = "tank", mob = "MOB_WOLF", color = COL.green, caption = "DPS_PL_TANK" },
                    { role = "healer", mob = "MOB_OGRE", color = COL.green, caption = "DPS_PL_HEALER" },
                    { mob = "MOB_BANDIT", color = COL.red, caption = "DPS_PL_YOU" },
                })
            end)
            B.Tip("DPS_R_TIP")
        end,
    },
    {
        key = "HEAL", color = { 0.20, 0.50, 0.40 },
        blocks = function(B)
            B.H("HEAL_L_HEAD")
            B.P("HEAL_L_P1")
            B.H2("ROLE_COLORS_HEAD")
            B.States({ { "green", "DPS_ST_GREEN" }, { "yellow", "DPS_ST_YELLOW" }, { "red", "DPS_ST_RED" } })
            B.Space(4)
            B.P("HEAL_L_P2")
            B.H("HEAL_R_HEAD")
            B.P("HEAL_R_P1")
            B.P("HEAL_R_P2")
            B.Space(4)
            B.Tip("HEAL_R_TIP")
        end,
    },
    {
        key = "PLATES", color = { 0.16, 0.30, 0.50 },
        blocks = function(B)
            -- Voraussetzungen und andere Nameplate-Addons
            B.H("PLATES_PRE_HEAD")
            B.P("PLATES_PRE_P1")
            B.P("PLATES_PRE_P2")
            B.P("PLATES_PRE_P3")
            B.Space(4)
            B.Tip("PLATES_PRE_TIP")
            B.H("PLATES_COMPAT_HEAD")
            B.P("PLATES_COMPAT_P1")
            B.P("PLATES_COMPAT_P2")
            B.Space(4)
            B.Tip("PLATES_COMPAT_TIP")
            -- Live-Nameplate: Aggro und Leben laufen
            B.H("PLATES_L_HEAD")
            B.P("PLATES_L_P")
            B.Fn(function(p)
                local demo = CreateFrame("Frame", nil, p.f)
                demo:SetSize(TW, 96)
                demo:SetPoint("TOPLEFT", PAD, -(p.y + 4))
                local bg = Fill(demo, { 0.10, 0.08, 0.06, 0.80 }, "BACKGROUND")
                bg:SetAllPoints()
                Outline(demo, { 0.30, 0.20, 0.10, 0.9 })
                local holder = Text(demo, BFONT, 11, PlayerClassColor(), nil, nil, nil, "OUTLINE")
                holder:SetPoint("TOP", 8, -12)
                holder:SetText(PlayerName())
                local icon = RoleIcon(demo, "tank", 16)
                icon:SetPoint("RIGHT", holder, "LEFT", -3, 0)
                local name = Text(demo, BFONT, 12, { 1, 0.82, 0.2 }, nil, nil, nil, "OUTLINE")
                name:SetPoint("TOP", 0, -32)
                name:SetText(L("MOB_OGRE"))
                local bar = Bar(demo, 200, { 0.25, 0.62, 0.22 })
                bar:SetPoint("TOP", 0, -52)
                local t = 0
                demo:SetScript("OnUpdate", function(_, elapsed)
                    t = t + elapsed
                    local threat = math.floor(72 + 43 * math.sin(t * 0.9))
                    local health = math.floor(100 - (t * 5) % 100)
                    bar:SetValue(health)
                    bar.left:SetFormattedText("%d %%", threat)
                    bar.right:SetFormattedText("%d %%", health)
                    if threat < 70 then
                        bar:SetStatusBarColor(0.25, 0.62, 0.22)
                    elseif threat < 100 then
                        bar:SetStatusBarColor(0.85, 0.66, 0.10)
                    else
                        bar:SetStatusBarColor(0.78, 0.18, 0.12)
                    end
                end)
                local cap = Text(demo, BFONT, 10, { 0.75, 0.68, 0.55 })
                cap:SetPoint("BOTTOM", 0, 6)
                cap:SetWidth(TW - 16)
                cap:SetJustifyH("CENTER")
                cap:SetText(L("PLATES_CAPTION"))
                p.y = p.y + 110
            end)
            B.H("PLATES_R_HEAD")
            B.P("PLATES_R_P1")
            B.P("PLATES_R_P2")
            -- Verweis auf die Kapitel, in denen das schon mit Beispielen erklärt ist
            B.P("PLATES_SEE_ALSO", FADED, 11)
            B.Fn(function(p) SeeAlso(p, { "TANK", "DPS" }) end)
            B.Space(6)
            B.Tip("PLATES_R_TIP")
            -- Weitere Farben
            B.H("PLATES2_L_HEAD")
            B.P("PLATES2_L_P")
            B.Fn(function(p)
                local rows = {
                    { { 0.26, 0.45, 0.75 }, "MOB_SCOUT", "STATE_NOT_YOU" },
                    { { 0.55, 0.55, 0.55 }, "MOB_WOLF", "STATE_OUT_OF_COMBAT" },
                    { { 0.30, 0.30, 0.30 }, "MOB_BANDIT", "STATE_TAPPED" },
                }
                for _, r in ipairs(rows) do
                    local b = Bar(p.f, TW, r[1], L(r[2]), L(r[3]))
                    b:SetPoint("TOPLEFT", PAD, -p.y)
                    p.y = p.y + 22
                end
            end)
            -- Hinter Wänden
            B.H("PLATES2_R_HEAD")
            B.P("PLATES2_R_P")
            B.Fn(function(p)
                local b1 = Bar(p.f, TW, { 0.78, 0.18, 0.12 }, L("MOB_OGRE"), L("PLATES2_TARGET"))
                b1:SetPoint("TOPLEFT", PAD, -p.y)
                p.y = p.y + 22
                local b2 = Bar(p.f, TW, { 0.85, 0.66, 0.10 }, L("MOB_GOLEM"), L("PLATES2_BEHIND_WALL"))
                b2:SetPoint("TOPLEFT", PAD, -p.y)
                b2:SetAlpha(0.4)
                p.y = p.y + 32
            end)
            B.Tip("PLATES2_R_TIP")
        end,
    },
    {
        key = "WARN", color = { 0.40, 0.22, 0.45 },
        blocks = function(B)
            B.H("WARN_L_HEAD")
            B.P("WARN_L_P1")
            B.P("WARN_L_LIST")
            B.Space(4)
            B.Fn(function(p)
                local w = (TW - 12) / 2
                local b1 = InkButton(p.f, L("BTN_SOUND"), w, function() playSound("RAID_WARNING") end)
                b1:SetPoint("TOPLEFT", PAD, -p.y)
                local b2 = InkButton(p.f, L("BTN_EDGE"), w, FlashEdge)
                b2:SetPoint("LEFT", b1, "RIGHT", 12, 0)
                p.y = p.y + 34
            end)
            -- Wo in den Einstellungen und was es alles gibt
            B.H("WARN_WHERE_HEAD")
            B.P("WARN_WHERE_P")
            B.Opts({ "ALERT_GROUP", "SOUND", "SOUND_PICK", "SOUND_CHANNEL", "EDGE", "EDGE_COLOR", "ALERT_TEST" })
            B.Space(4)
            B.Tip("WARN_R_TIP")
            -- wie im Einstellungsfenster: Abschnitt Klassenfähigkeiten > Paladin
            B.H("WARN_R_HEAD")
            B.H2("WARN_PAL_HEAD")
            B.P("WARN_R_P")
            B.P("WARN_PAL_WHERE")
            B.Tip("WARN_CLASS_IDEAS")
        end,
    },
    {
        -- Anpassung: jede Einstellung, in der Reihenfolge der Reiter
        key = "CUSTOM", color = { 0.50, 0.40, 0.12 },
        blocks = function(B)
            B.H("CUSTOM_HEAD")
            B.P("CUSTOM_P")
            B.H2("CUSTOM_GENERAL")
            B.Opts({ "ROLE", "ROLE_SYNC", "MINIMAP", "LOCK" })
            B.H2("CUSTOM_TOOLS")
            B.Opts({ "RESET" })
            -- eigener Abschnitt wie im Einstellungsfenster; weitere Klassen kommen hier dazu
            B.H2("WARN_R_HEAD")
            B.P("CUSTOM_CLASS_P", nil, 11)
            B.H2("CUSTOM_ALERT")
            B.Opts({ "ALERT_GROUP", "SOUND", "SOUND_PICK", "SOUND_CHANNEL", "EDGE", "EDGE_COLOR", "ALERT_TEST" })
            B.H2("CUSTOM_DISPLAY")
            B.Opts({ "TWF_PLATES", "SYMBOL_MARKS", "SHOW_ALL", "PLATE_OVERLAP", "STACK_GAP" })
            B.H2("CUSTOM_CALL")
            B.Opts({ "LIST_CALL", "CALL_SHIFT" })
            B.H2("CUSTOM_PLATES")
            -- alles im Reiter Nameplates braucht die TWF-Nameplates
            B.Tip("CUSTOM_NEEDS_PLATES")
            B.Opts({ "HEALTH_PCT", "PLATE_LEAD", "PLATE_LEVEL", "CASTBAR_ALL", "PLATE_SHARED", "DEBUFFS", "ALPHA_TARGET", "ALPHA_OCCLUDED" })
            B.H2("CUSTOM_TABLE")
            B.P("CUSTOM_TABLE_P")
            B.Opts({ "ROW_COLOR", "ROW_BLINK", "ROW_THREAT", "ROW_HEALTH", "ROW_SHOW", "RESET_COLORS" })
            B.H2("CUSTOM_STATES")
            B.States({
                { "green", "ST_GREEN" }, { "yellow", "ST_YELLOW" }, { "red", "ST_RED" }, { "brown", "ST_BROWN" },
                { "yellow", "ST_PULL" }, { "blue", "ST_BLUE" }, { "grey", "ST_GREY" }, { "foreign", "ST_FOREIGN" },
            })
            B.Space(4)
            B.P("CUSTOM_STATES_P")
            B.H2("CUSTOM_LIST")
            B.Opts({ "SHOW_LIST", "LIST_WHEN", "LIST_THREAT", "LIST_LEAD", "HIGHLIGHT", "ROWS", "LIST_LOOK", "TEST_ROWS" })
            B.H2("CUSTOM_BARS")
            B.Opts({ "BAR_ON", "BAR_STYLE", "BAR_WHEN", "BAR_ALPHA" })
            B.H2("CUSTOM_WALL")
            B.P("CUSTOM_WALL_P", nil, 11)
            B.H2("CUSTOM_CLASSIC")
            B.Opts({ "CLASSIC_THREAT", "CLASSIC_LEAD", "CLASSIC_PETS" })
            B.P("CLASSIC_REST", FADED, 11)
        end,
    },
    {
        -- Patchnotes: Seiten werden beim Aufbau erzeugt (PatchSpreads)
        key = "PATCH", color = { 0.30, 0.30, 0.34 },
        dynamic = PatchSpreads,
        spreads = { { left = function() end, right = function() end } },
    },
}

-- Alle Doppelseiten des Buchs in einer Reihe (Kapitel 1 Teil 1, Teil 2, Kapitel 2 ...)
local function FlattenSpreads()
    spreads = {}
    for ci, ch in ipairs(chapters) do
        ch.first = #spreads + 1
        -- selbstfüllende Kapitel haben vor dem ersten Aufbau noch keine Seiten
        ch.spreads = ch.spreads or { { left = function() end, right = function() end } }
        for si, sp in ipairs(ch.spreads) do
            spreads[#spreads + 1] = { chapter = ci, part = si, parts = #ch.spreads, left = sp.left, right = sp.right }
        end
    end
end
FlattenSpreads()

-- Lesezeichen -----------------------------------------------------------

-- Register am rechten Buchrand: kommen unter der rechten Seite hervor und
-- ragen seitlich aus dem Leder. Das offene Kapitel ragt am weitesten heraus.
local RIB_W = 26                                   -- Höhe eines Registers
local RIB_SHORT, RIB_LONG = BORDER + 22, BORDER + 36   -- Länge ab Seitenrand
local current = 1   -- Index der offenen Doppelseite

local function easeRibbon(self, elapsed)
    self.e = math.min(1, self.e + elapsed / 0.18)
    self:SetWidth(self.from + (self.target - self.from) * self.e * (2 - self.e))
    if self.e >= 1 then self:SetScript("OnUpdate", nil) end
end

local function SetRibbonLength(r, w)
    r.from, r.target, r.e = r:GetWidth(), w, 0
    r:SetScript("OnUpdate", easeRibbon)
    -- offenes Kapitel kräftig, die anderen etwas gedämpft
    local dim = (w >= RIB_LONG) and 1 or 0.8
    local c = r.color
    r.body:SetVertexColor(c[1] * dim, c[2] * dim, c[3] * dim)
end

-- Lesezeichen-Textur (senkrecht) um 90° gedreht: Schwalbenschwanz zeigt nach rechts
local TURN = { 0, 0, 1, 0, 0, 1, 1, 1 }

local ribbons = {}
do
    local n = #chapters
    local slot = math.min(RIB_W + 8, (PH - 16) / n)
    for i, ch in ipairs(chapters) do
        local r = CreateFrame("Button", nil, book)
        r:SetFrameLevel(book:GetFrameLevel() + 12)
        r:SetSize(RIB_SHORT, RIB_W)
        r:SetPoint("TOPLEFT", book, "TOPLEFT", SPINE_X + PW, -(TOPM + 8 + (i - 1) * slot))
        r.color = ch.color
        local shadow = Tex(r, "Ribbon", "BACKGROUND")
        shadow:SetTexCoord(unpack(TURN))
        shadow:SetVertexColor(0, 0, 0, 0.45)
        shadow:SetPoint("TOPLEFT", 2, -3)
        shadow:SetPoint("BOTTOMRIGHT", 2, -3)
        local body = Tex(r, "Ribbon", "ARTWORK")
        body:SetTexCoord(unpack(TURN))
        body:SetAllPoints()
        body:SetVertexColor(ch.color[1] * 0.8, ch.color[2] * 0.8, ch.color[3] * 0.8)
        r.body = body
        local mark = Text(r, HFONT, 12, GOLD)
        mark:SetPoint("RIGHT", -16, 0)
        mark:SetJustifyH("RIGHT")
        mark:SetText(roman(i))
        r.mark = mark
        -- Seitenstand im Kapitel ("2/3"), linksbündig; nur am aktiven Register sichtbar
        local part = Text(r, HFONT, 12, GOLD)
        part:SetPoint("LEFT", 8, 0)
        part:Hide()
        r.part = part
        r:SetScript("OnClick", function() ShowSpread(ch.first, true) end)
        r:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(L(ch.key .. "_NAME"))
            GameTooltip:Show()
            if i ~= spreads[current].chapter then SetRibbonLength(self, RIB_SHORT + 8) end
        end)
        r:SetScript("OnLeave", function(self)
            GameTooltip:Hide()
            if i ~= spreads[current].chapter then SetRibbonLength(self, RIB_SHORT) end
        end)
        ribbons[i] = r
    end
end

-- Umblättern ------------------------------------------------------------
-- Ein leeres Blatt liegt über der alten Seite, wird zum Bund hin schmal
-- (Breite = |cos|), kippt auf die andere Seite und legt sich dort ab.

local flip = CreateFrame("Frame", nil, book)
flip:SetAllPoints()
flip:SetFrameLevel(book:GetFrameLevel() + 8)
flip:Hide()
flip.cast = Tex(flip, "Shade", "BACKGROUND")
flip.leaf = flip:CreateTexture(nil, "ARTWORK")
flip.leaf:SetTexture(MEDIA .. "Paper", "REPEAT", "REPEAT")
flip.leaf:SetVertexColor(0.97, 0.94, 0.87)
flip.shade = Tex(flip, "Shade", "OVERLAY")
flip.shade:SetAllPoints(flip.leaf)
flip.edge = Fill(flip, { 1, 0.97, 0.88, 1 }, "OVERLAY")
flip.edge:SetWidth(2)

local fader = CreateFrame("Frame")
fader:Hide()
fader:SetScript("OnUpdate", function(self, elapsed)
    self.t = self.t + elapsed
    local a = math.min(1, self.t / 0.25)
    self.target:SetAlpha(a)
    if a >= 1 then self:Hide() end
end)

local function placeChapters()
    for i, sp in ipairs(spreads) do
        local on = i == current
        sp.L:SetShown(on); sp.R:SetShown(on)
        sp.L:SetAlpha(1); sp.R:SetAlpha(1)
    end
end

local function FinishFlip()
    flip:Hide()
    local landed = flip.forward and spreads[current].L or spreads[current].R
    placeChapters()
    landed:SetAlpha(0)
    fader.t, fader.target = 0, landed
    fader:Show()
end

flip:SetScript("OnUpdate", function(self, elapsed)
    self.t = self.t + elapsed
    local t = math.min(1, self.t / FLIP_SECONDS)
    local e = t * t * (3 - 2 * t)
    local angle = e * math.pi
    local lift = math.sin(angle)
    local width = math.max(1, math.abs(math.cos(angle)) * PW)
    local onRight = (e < 0.5) == self.forward
    local leaf, shade, edgeTex, cast = self.leaf, self.shade, self.edge, self.cast
    local cy = -(TOPM + PH / 2)
    leaf:ClearAllPoints(); edgeTex:ClearAllPoints(); cast:ClearAllPoints()
    leaf:SetSize(width, PH * (1 + 0.03 * lift))
    leaf:SetTexCoord(0, width / 180, 0, PH / 180)
    cast:SetSize(60 * lift + 1, PH)
    if onRight then
        leaf:SetPoint("LEFT", book, "TOPLEFT", SPINE_X, cy)
        shade:SetTexCoord(1, 0, 0, 1)
        edgeTex:SetPoint("TOPRIGHT", leaf); edgeTex:SetPoint("BOTTOMRIGHT", leaf)
        cast:SetPoint("LEFT", leaf, "RIGHT")
        cast:SetTexCoord(1, 0, 0, 1)
    else
        leaf:SetPoint("RIGHT", book, "TOPLEFT", SPINE_X, cy)
        shade:SetTexCoord(0, 1, 0, 1)
        edgeTex:SetPoint("TOPLEFT", leaf); edgeTex:SetPoint("BOTTOMLEFT", leaf)
        cast:SetPoint("RIGHT", leaf, "LEFT")
        cast:SetTexCoord(0, 1, 0, 1)
    end
    shade:SetAlpha(0.12 + 0.45 * lift)
    edgeTex:SetAlpha(0.8 * lift)
    cast:SetAlpha(0.40 * lift)
    if t >= 1 then FinishFlip() end
end)

-- Eselsohren: unten rechts weiter, unten links zurück (+ Mausrad)
local EAR_SMALL, EAR_BIG = 26, 36
local ears = {}

local function easeEar(self, elapsed)
    self.e = math.min(1, self.e + elapsed / 0.15)
    local v = self.from + (self.target - self.from) * self.e * (2 - self.e)
    self:SetSize(v, v)
    if self.e >= 1 then self:SetScript("OnUpdate", nil) end
end

local function SetEarSize(ear, size)
    ear.from, ear.target, ear.e = ear:GetWidth(), size, 0
    ear:SetScript("OnUpdate", easeEar)
end

local function Step(direction)
    local target = current + direction
    if spreads[target] then ShowSpread(target, true) end
end

for side = 1, 2 do
    local ear = CreateFrame("Button", nil, pages[side])
    ear:SetFrameLevel(book:GetFrameLevel() + 7)
    ear:SetSize(EAR_SMALL, EAR_SMALL)
    ear:SetPoint(side == 2 and "BOTTOMRIGHT" or "BOTTOMLEFT")
    local tex = Tex(ear, "DogEar", "ARTWORK")
    tex:SetAllPoints()
    if side == 1 then tex:SetTexCoord(1, 0, 0, 1) end
    ear:SetScript("OnEnter", function(self) SetEarSize(self, EAR_BIG) end)
    ear:SetScript("OnLeave", function(self) SetEarSize(self, EAR_SMALL) end)
    ear:SetScript("OnClick", function() Step(side == 2 and 1 or -1) end)
    ears[side] = ear
end

book:EnableMouseWheel(true)
book:SetScript("OnMouseWheel", function(_, delta) Step(delta < 0 and 1 or -1) end)

ShowSpread = function(index, animate)
    if index == current and animate then return end
    if flip:IsShown() then FinishFlip() end
    local old = current
    current = index
    local chapter = spreads[current].chapter
    -- Register: das offene Kapitel ragt heraus; hat es mehrere Doppelseiten,
    -- steht links zusätzlich "2/3" (nur am aktiven Register)
    local sp = spreads[current]
    for i, r in ipairs(ribbons) do
        if i == chapter and sp.parts > 1 then
            r.part:SetText(sp.part .. "/" .. sp.parts)
            r.part:Show()
            SetRibbonLength(r, RIB_LONG + 24)
        else
            r.part:Hide()
            SetRibbonLength(r, i == chapter and RIB_LONG or RIB_SHORT)
        end
    end
    ears[1]:SetShown(current > 1)
    ears[2]:SetShown(current < #spreads)
    if not animate or old == index then
        flip:Hide(); placeChapters(); return
    end
    local forward = index > old
    local o, n = spreads[old], spreads[index]
    for i, sp in ipairs(spreads) do
        if i ~= old and i ~= index then sp.L:Hide(); sp.R:Hide() end
    end
    -- Vorwärts: rechts liegt schon die neue Seite, links bleibt die alte, bis das Blatt dort landet.
    o.L:SetShown(forward); o.R:SetShown(not forward)
    n.L:SetShown(not forward); n.R:SetShown(forward)
    n.L:SetAlpha(1); n.R:SetAlpha(1)
    flip.forward, flip.t = forward, 0
    flip:Show()
    playSound("IG_ABILITY_PAGE_TURN")
end

-- Aufbau beim ersten Öffnen (Texthöhen lassen sich nur messen, wenn das Buch sichtbar ist)
local built
local function Build()
    for _, sp in ipairs(spreads) do
        if sp.L then sp.L:Hide(); sp.R:Hide() end
    end
    subtitle:SetText(L("SUBTITLE"))
    -- Kapitel mit variabler Seitenzahl (Patchnotes) neu umbrechen, z. B. nach Sprachwechsel
    for _, ch in ipairs(chapters) do
        if ch.dynamic then ch.spreads = ch.dynamic() end
        if ch.blocks then ch.spreads = FlowSpreads(CollectBlocks(ch.blocks)) end
    end
    FlattenSpreads()
    if current > #spreads then current = 1 end
    for i, sp in ipairs(spreads) do
        for side = 1, 2 do
            local cf = CreateFrame("Frame", nil, book)
            cf:SetAllPoints(pages[side])
            cf:SetFrameLevel(book:GetFrameLevel() + 5)
            local number = (i - 1) * 2 + side
            local p = NewPage(cf, number)
            if side == 1 then sp.left(p); sp.L = cf else sp.right(p); sp.R = cf end
            -- leere Seite (nichts gezeichnet): blasses Wasserzeichen mit dem Emblem vom Einband
            if p.y == PAD then
                local wm = Tex(cf, "Watermark", "ARTWORK")
                wm:SetSize(B.WATERMARK_SIZE, B.WATERMARK_SIZE)
                wm:SetPoint("CENTER", 0, B.WATERMARK_Y)
                wm:SetAlpha(B.WATERMARK_ALPHA)
            end
            -- Prüfhilfe (Debug): Text zu lang für die Seite (v. a. ES/FR)
            if p.y > PAGE_BOTTOM_LIMIT then
                ns.dbg('BOOK', ('Seite %d läuft über (%s, %d von %d Punkten)'):format(
                    number, GetLocale(), math.floor(p.y), PAGE_BOTTOM_LIMIT))
            end
        end
    end
    built = true
end

book:SetScript("OnShow", function()
    if not built then Build() end
    ShowSpread(current, false)
    playSound("IG_SPELLBOOK_OPEN")
end)
book:SetScript("OnHide", function() playSound("IG_SPELLBOOK_CLOSE") end)


-- Geschlossenes Buch (Einband) ---------------------------------------------
-- Öffnen zeigt zuerst den Einband (rechte Buchhälfte). Klick: die Schließe springt
-- auf, der Deckel klappt über den Bund nach links, das Buch blendet ein.
-- Schließen (X) klappt den Deckel wieder zu und blendet den Einband aus.

local CW, CH = BW - SPINE_X, BH          -- Einband = rechte Buchhälfte
local COVER_SECONDS = 0.7
local GEM_X, GEM_Y = 206, 271            -- Mitte des Steins (aus einband-bauen.py)
local STRAP_X, STRAP_Y = 326, -251       -- Band: Biegung endet knapp hinter der rechten Kante

local cover = CreateFrame("Button", "ThreatWallForeverBookCover", UIParent)
cover:SetSize(CW, CH)
cover:SetPoint("CENTER", UIParent, "CENTER", (BW - CW) / 2, 0)
cover:SetFrameStrata("HIGH")
cover:SetMovable(true)
cover:SetClampedToScreen(true)
cover:RegisterForDrag("LeftButton")
cover:Hide()
tinsert(UISpecialFrames, "ThreatWallForeverBookCover")

do
    local shadow = Fill(cover, { 0, 0, 0, 0.45 }, "BACKGROUND")
    shadow:SetPoint("TOPLEFT", 6, -6)
    shadow:SetPoint("BOTTOMRIGHT", 6, -6)
    local art = Tex(cover, "Cover", "ARTWORK")
    art:SetAllPoints()
    art:SetTexCoord(0, CW / 512, 0, CH / 512)
    local hl = Fill(cover, { 1, 0.9, 0.6, 0.06 }, "HIGHLIGHT")
    hl:SetAllPoints()

    local title = Text(cover, HFONT, 22, GOLD)
    title:SetPoint("TOP", 13, -58)
    title:SetJustifyH("CENTER")
    title:SetShadowColor(0.1, 0.05, 0.02, 1)
    title:SetShadowOffset(1, -1)
    title:SetText("Threat Wall Forever")
    cover.subtitle = Text(cover, HFONT, 15, { 0.80, 0.64, 0.36 })
    cover.subtitle:SetPoint("TOP", title, "BOTTOM", 0, -6)
    cover.subtitle:SetJustifyH("CENTER")
    cover.subtitle:SetShadowColor(0.1, 0.05, 0.02, 1)
    cover.subtitle:SetShadowOffset(1, -1)

    -- Versionsnummer unten mittig in Gold, ohne das Wort „Version“ (Nutzer 2026-11-20)
    cover.version = Text(cover, HFONT, B.COVER_VERSION_SIZE, GOLD)
    cover.version:SetPoint("BOTTOM", B.COVER_VERSION_X, B.COVER_VERSION_Y)
    cover.version:SetJustifyH("CENTER")
    cover.version:SetShadowColor(0.1, 0.05, 0.02, 1)
    cover.version:SetShadowOffset(1, -1)

    local gem = Tex(cover, "Gem", "OVERLAY")
    gem:SetSize(34, 34)
    gem:SetPoint("CENTER", cover, "TOPLEFT", GEM_X, -GEM_Y)
    local glow = Tex(cover, "Gem", "OVERLAY")
    glow:SetSize(64, 64)
    glow:SetPoint("CENTER", gem)
    glow:SetBlendMode("ADD")
    local t = 0
    cover:SetScript("OnUpdate", function(_, elapsed)
        t = t + elapsed
        glow:SetAlpha(0.15 + 0.35 * (0.5 + 0.5 * math.sin(t * 2.6)))
    end)

    -- Band mit Goldschließe: kommt von hinten um die rechte Buchkante
    cover.strap = Tex(cover, "Strap", "OVERLAY")
    cover.strap:SetSize(66, 40)
    cover.strap:SetTexCoord(0, 264 / 512, 0, 160 / 256)
end

local function ResetStrap()
    cover.strap:ClearAllPoints()
    cover.strap:SetPoint("TOPLEFT", cover, "TOPLEFT", STRAP_X, STRAP_Y)
    cover.strap:SetAlpha(1)
end

-- Deckel als Blatt über dem offenen Buch (eigene Deckkraft, das Buch blendet ein/aus)
local leaf = CreateFrame("Frame", nil, book)
leaf:SetAllPoints()
leaf:SetFrameLevel(book:GetFrameLevel() + 30)
if leaf.SetIgnoreParentAlpha then leaf:SetIgnoreParentAlpha(true) end
leaf:Hide()
leaf.front = Tex(leaf, "Cover", "ARTWORK")
leaf.front:SetTexCoord(0, CW / 512, 0, CH / 512)
leaf.inner = Tex(leaf, "CoverInner", "ARTWORK")
leaf.inner:SetTexCoord(0, CW / 512, 0, CH / 512)
leaf.shade = Tex(leaf, "Shade", "OVERLAY")

local function placeLeaf(e)
    -- e = 0: Deckel liegt zu (rechts), e = 1: Deckel ist links offen und ausgeblendet
    local angle = e * math.pi
    local width = math.max(1, math.abs(math.cos(angle)) * CW)
    local f, i, sh = leaf.front, leaf.inner, leaf.shade
    f:ClearAllPoints(); i:ClearAllPoints(); sh:ClearAllPoints()
    if e < 0.5 then
        f:Show(); i:Hide()
        f:SetSize(width, CH)
        f:SetPoint("TOPLEFT", book, "TOPLEFT", SPINE_X, 0)
        sh:SetAllPoints(f)
        sh:SetTexCoord(1, 0, 0, 1)
    else
        f:Hide(); i:Show()
        i:SetSize(width, CH)
        i:SetPoint("TOPRIGHT", book, "TOPLEFT", SPINE_X, 0)
        sh:SetAllPoints(i)
        sh:SetTexCoord(0, 1, 0, 1)
        i:SetAlpha(1 - (e - 0.5) * 2)
    end
    sh:SetAlpha(0.6 * math.sin(angle))
    book:SetAlpha(math.min(1, e * 1.6))
end

local function animateLeaf(opening, done)
    leaf.t = 0
    leaf:Show()
    placeLeaf(opening and 0 or 1)
    leaf:SetScript("OnUpdate", function(self, elapsed)
        self.t = self.t + elapsed
        local t = math.min(1, self.t / COVER_SECONDS)
        local s = t * t * (3 - 2 * t)
        placeLeaf(opening and s or (1 - s))
        if t >= 1 then
            self:SetScript("OnUpdate", nil)
            self:Hide()
            done()
        end
    end)
end

local anim = CreateFrame("Frame")   -- kleine Zeitsteuerung für Schließe und Ausblenden

local function OpenBook()
    if cover.busy then return end
    cover.busy = true
    playSound("IG_BACKPACK_OPEN")
    -- Schließe springt auf: Band rutscht nach rechts und verblasst
    local st = 0
    anim:SetScript("OnUpdate", function(self, elapsed)
        st = st + elapsed
        local u = math.min(1, st / 0.25)
        cover.strap:SetPoint("TOPLEFT", cover, "TOPLEFT", STRAP_X + 12 * u, STRAP_Y)
        cover.strap:SetAlpha(1 - u)
        if u >= 1 then
            self:SetScript("OnUpdate", nil)
            book:ClearAllPoints()
            book:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", cover:GetRight(), cover:GetTop())
            book:SetAlpha(0)
            book:Show()
            cover:Hide()
            animateLeaf(true, function()
                book:SetAlpha(1)
                cover.busy = false
            end)
        end
    end)
end

local function ShowCover()
    ResetStrap()
    cover.subtitle:SetText(L("SUBTITLE"))
    cover.version:SetText(((ns.VERSION or ""):gsub("%-dev$", "")))
    cover:SetAlpha(1)
    cover.busy = false
    cover:Show()
    playSound("IG_SPELLBOOK_OPEN")
end

local function CloseBook()
    if cover.busy or not book:IsShown() then return end
    cover.busy = true
    animateLeaf(false, function()
        local right, top = book:GetRight(), book:GetTop()
        book:Hide()
        book:SetAlpha(1)
        cover:ClearAllPoints()
        cover:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", right, top)
        ResetStrap()
        cover.subtitle:SetText(L("SUBTITLE"))
        cover.version:SetText(((ns.VERSION or ""):gsub("%-dev$", "")))
        cover:SetAlpha(1)
        cover:Show()
        -- kurz geschlossen zeigen, dann ausblenden
        local ft = 0
        anim:SetScript("OnUpdate", function(self, elapsed)
            ft = ft + elapsed
            if ft > 0.35 then cover:SetAlpha(math.max(0, 1 - (ft - 0.35) / 0.3)) end
            if ft >= 0.65 then
                self:SetScript("OnUpdate", nil)
                cover:Hide()
                cover:SetAlpha(1)
                cover.busy = false
            end
        end)
    end)
end

cover:SetScript("OnDragStart", function(self) self.dragged = true; self:StartMoving() end)
cover:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
cover:SetScript("OnClick", function(self)
    if self.dragged then self.dragged = nil return end
    OpenBook()
end)
cover:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(L("COVER_OPEN"))
    GameTooltip:Show()
end)
cover:SetScript("OnLeave", function() GameTooltip:Hide() end)
book.closeButton:SetScript("OnClick", CloseBook)

-- Öffnen/Schließen: Einband zeigen, Buch zuklappen oder Einband wegnehmen
local function ToggleBook()
    if book:IsShown() then
        CloseBook()
    elseif cover:IsShown() then
        cover:Hide()
    else
        ShowCover()
    end
end

-- Öffnen von außen: Linksklick auf den Minimap-Button (Minimap.lua)
ns.toggleBook = ToggleBook
