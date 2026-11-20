-- TWFBuchTest: Prototyp einer Buch-Anleitung für Threat Wall Forever.
-- Eigener Code und eigene Texturen (Media/, erzeugt von texturen-bauen.py).
-- Texte in Locales/<Sprache>.lua. Öffnen: /twfbuch oder Minimap-Knopf.
--
-- Kapitel hinzufügen/entfernen/umsortieren: nur die Liste `chapters` unten
-- ändern (+ Texte in allen vier Sprachdateien). Lesezeichen, römische Ziffern
-- und Seitenzahlen ergeben sich automatisch.

local ADDON, ns = ...
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

-- Maße des Buchs
local BORDER, TOPM, BOTM = 26, 44, 24
local PW, PH = 360, 400
local BW, BH = BORDER * 2 + PW * 2, TOPM + PH + BOTM
local SPINE_X = BORDER + PW
local PAD = 28
local TW = PW - 2 * PAD
local FLIP_SECONDS = 0.6
local PAGE_BOTTOM_LIMIT = PH - 30   -- darunter beginnt die Seitenzahl

-- Balkenfarben wie in TWF (Config.lua C.COLOR)
local COL = {
    green = { 0.25, 0.75, 0.25 }, yellow = { 0.92, 0.72, 0.12 }, red = { 0.82, 0.14, 0.14 },
    brown = { 0.6, 0.38, 0.15 }, blue = { 0.35, 0.55, 1 }, grey = { 0.6, 0.6, 0.6 },
    foreign = { 0.22, 0.22, 0.22 },
}

-- Tintenfarben
local INK = { 0.23, 0.16, 0.10 }
local HEAD = { 0.36, 0.22, 0.07 }
local FADED = { 0.42, 0.34, 0.25 }
local GOLD = { 0.93, 0.78, 0.42 }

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

-- Sprachen --------------------------------------------------------------

local LANGS = { "deDE", "enUS", "esES", "frFR" }
local LOCALE_MAP = { deDE = "deDE", enUS = "enUS", enGB = "enUS", esES = "esES", esMX = "esES", frFR = "frFR" }
local lang = LOCALE_MAP[GetLocale()] or "enUS"

local function E(text) return "|cff8a2c18" .. text .. "|r" end

-- Spielername im Buch ist immer der eigene Charakter
local function PlayerName() return UnitName("player") or "?" end
local function PlayerClassColor()
    local _, class = UnitClass("player")
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return { c.r, c.g, c.b } end
    return { 1, 1, 1 }
end

-- Text holen: gewählte Sprache, sonst Englisch, sonst der Schlüssel selbst.
-- *Sternchen* werden zu roter Tinte, {name} zum eigenen Charakternamen.
local function L(key)
    -- VORÜBERGEHEND: Deutsch als letzter Rückfall, solange neue Kapitel nur deutsch sind
    local text = (ns.Locales[lang] or {})[key] or ns.Locales.enUS[key] or ns.Locales.deDE[key] or key
    text = text:gsub("%*(.-)%*", E)
    text = text:gsub("{name}", function() return E(PlayerName()) end)
    return text
end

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

local book = CreateFrame("Frame", "TWFBuchTestFrame", UIParent)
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
tinsert(UISpecialFrames, "TWFBuchTestFrame")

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

-- Mehrere Einstellungen nacheinander (Texte: O_<NAME> = Name, OT_<NAME> = Erklärung)
local function Opts(p, names)
    for _, n in ipairs(names) do p:Opt(L("O_" .. n), L("OT_" .. n)) end
end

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

local function Has(key)
    return ((ns.Locales[lang] or {})[key] or ns.Locales.enUS[key] or ns.Locales.deDE[key]) ~= nil
end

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
    p.y = p.y + 26
end

local function RenderBlock(p, b)
    if b.kind == "index" then
        p:H(L("PATCH_HEAD"))
        p:P(L("PATCH_INTRO"), FADED, 11)
        local ch
        for _, c in ipairs(chapters) do if c.key == "PATCH" then ch = c end end
        for _, v in ipairs(b.versions) do
            local idx = b.pageOf[v]                         -- Seite innerhalb des Kapitels
            local pageNo = (ch.first - 1) * 2 + idx
            local target = ch.first + math.floor((idx - 1) / 2)
            IndexRow(p, L("NEWS_VERSION"):format(v), pageNo, function() ShowSpread(target, true) end)
        end
        p:Space(10)
        p:Tip(L("PATCH_MORE"))
    elseif b.kind == "head" then
        p:H(b.text)
    elseif b.kind == "note" then
        p:P(b.text, { 0.62, 0.18, 0.08 }, 11)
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
    local index = { kind = "index", versions = versions, pageOf = {} }
    local list = { { index } }
    for _, v in ipairs(versions) do
        local blocks = VersionBlocks(v)
        local hs = {}
        for i, b in ipairs(blocks) do hs[i] = height(b) end
        index.pageOf[v] = #list + 1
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
        spreads = { {
        left = function(p)
            p:H(L("WELCOME_L_HEAD"))
            p:P(L("WELCOME_L_P1"))
            p:P(L("WELCOME_L_P2"))
            p:H2(L("WELCOME_R_HEAD"))
            -- jede Rolle ist anklickbar und blättert in ihr Kapitel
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
            p:Space(4)
            p:P(L("WELCOME_R_P"))
            p:P(L("WELCOME_MORE"), FADED, 11)
        end,
        right = function(p)
            p:H(L("TOC_HEAD"))
            p:P(L("TOC_CLICK"), FADED, 11)
            -- baut sich aus der Kapitel-Liste: Ziffer, Name, Punktlinie, Seitenzahl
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
        end,
        } },
    },
    {
        key = "LIST", color = { 0.18, 0.38, 0.22 },
        spreads = { {
        left = function(p)
            -- Rolle wählen: von Hand (Rollensymbol im Fensterkopf) oder automatisch
            p:H(L("LIST_ROLE_HEAD"))
            p:P(L("LIST_ROLE_P"))
            p:H2(L("LIST_ROLE_MANUAL"))
            -- Nachbau des TWF-Fensterkopfs; Klick aufs Symbol schaltet wie im Spiel weiter
            local head = CreateFrame("Frame", nil, p.f)
            head:SetSize(TW, 28)
            head:SetPoint("TOPLEFT", PAD, -p.y)
            local hbg = Fill(head, { 0.08, 0.08, 0.10, 0.92 }, "BACKGROUND")
            hbg:SetAllPoints()
            Outline(head, { 0.30, 0.20, 0.10, 0.9 })
            local title = Text(head, BFONT, 11, { 1, 0.82, 0 })
            title:SetPoint("LEFT", 8, 0)
            title:SetText("Threat Wall Forever 0.7")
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
            p:P(L("LIST_ROLE_MANUAL_P"))
            p:H2(L("LIST_ROLE_AUTO"))
            p:P(L("LIST_ROLE_AUTO_P"))
        end,
        right = function(p)
            -- Farben je nach Rolle: Umschalter Tank / DD / Heal, die Balken
            -- erklären sich passend zur gewählten Rolle (braun gibt es nur beim Tank)
            p:H(L("LIST_L_HEAD"))
            p:P(L("LIST_L_P"))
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
            p:P(L("LIST_L_NOTE"), FADED, 11)
        end,
        }, {
        left = function(p)
            -- Nur Probleme oder alle Gegner: Live-Beispiel mit Schalter
            p:H(L("LIST_ALL_HEAD"))
            p:P(L("LIST_ALL_P1"))
            p:P(L("LIST_ALL_P2"))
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
        end,
        right = function(p)
            -- Das Rollensymbol vor dem Namen
            p:H(L("LIST_SYM_HEAD"))
            p:P(L("LIST_SYM_P1"))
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
            p:P(L("LIST_SYM_P2"))
            p:Tip(L("LIST_SYM_TIP"))
        end,
        }, {
        left = function(p)
            p:H(L("LIST_R_HEAD"))
            p:P(L("LIST_R_P1"))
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
            p:P(L("LIST_R_COLORS"))
        end,
        right = function(p)
            -- Größe und Aussehen der Liste
            p:H(L("LIST_SIZE_HEAD"))
            p:P(L("LIST_R_TIP"))
            p:P(L("LIST_SIZE_LOOK"))
            p:Tip(L("LIST_SIZE_TEST"))
        end,
        } },
    },
    {
        key = "TANK", color = { 0.45, 0.45, 0.50 },
        spreads = { {
        left = function(p)
            p:H(L("TANK_L_HEAD"))
            p:P(L("TANK_L_P"))
            p:H2(L("ROLE_COLORS_HEAD"))
            StateBars(p, {
                { "green", "TANK_ST_GREEN" }, { "yellow", "TANK_ST_YELLOW" }, { "red", "TANK_ST_RED" },
                { "brown", "TANK_ST_BROWN" }, { "yellow", "TANK_ST_PULL" },
            })
            p:Space(8)
            p:Tip(L("TANK_R_TIP"))
        end,
        right = function(p)
            p:H(L("TANK_R_HEAD"))
            p:P(L("TANK_R_P1"))
            local b = Bar(p.f, TW, COL.green, "400 %", L("MOB_OGRE"))
            b:SetPoint("TOPLEFT", PAD, -p.y)
            p.y = p.y + 28
            p:P(L("TANK_R_SETTINGS"), nil, 11)
        end,
        }, {
        left = function(p)
            -- Wen greift er an? Zwei Beispiel-Nameplates im Tank-Modus
            p:H(L("TANK_R_H2"))
            p:P(L("TANK_R_P2"))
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
        end,
        right = function(p)
            -- Zwei Tanks: braun und "ziehst vom Tank"
            p:H(L("TANK_TWO_HEAD"))
            p:P(L("TANK_TWO_P1"))
            local b1 = Bar(p.f, TW, COL.brown, L("MOB_GOLEM"), L("TANK_ST_BROWN"))
            b1:SetPoint("TOPLEFT", PAD, -p.y)
            p.y = p.y + 30
            p:P(L("TANK_TWO_P2"))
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
        end,
        } },
    },
    {
        key = "DPS", color = { 0.62, 0.30, 0.10 },
        spreads = { {
        left = function(p)
            p:H(L("DPS_L_HEAD"))
            p:P(L("DPS_L_P"))
            p:H2(L("ROLE_COLORS_HEAD"))
            StateBars(p, { { "green", "DPS_ST_GREEN" }, { "yellow", "DPS_ST_YELLOW" }, { "red", "DPS_ST_RED" } })
            p:Space(4)
            p:P(L("DPS_L_P2"))
        end,
        right = function(p)
            p:H(L("DPS_R_HEAD"))
            p:P(L("DPS_R_P"))
            -- drei Beispiel-Nameplates im DD-Modus: nur das Rollensymbol, kein Name
            DemoPlates(p, {
                { role = "tank", mob = "MOB_WOLF", color = COL.green, caption = "DPS_PL_TANK" },
                { role = "healer", mob = "MOB_OGRE", color = COL.green, caption = "DPS_PL_HEALER" },
                { mob = "MOB_BANDIT", color = COL.red, caption = "DPS_PL_YOU" },
            })
            p:Tip(L("DPS_R_TIP"))
        end,
        } },
    },
    {
        key = "HEAL", color = { 0.20, 0.50, 0.40 },
        spreads = { {
        left = function(p)
            p:H(L("HEAL_L_HEAD"))
            p:P(L("HEAL_L_P1"))
            p:H2(L("ROLE_COLORS_HEAD"))
            StateBars(p, { { "green", "DPS_ST_GREEN" }, { "yellow", "DPS_ST_YELLOW" }, { "red", "DPS_ST_RED" } })
            p:Space(4)
            p:P(L("HEAL_L_P2"))
        end,
        right = function(p)
            p:H(L("HEAL_R_HEAD"))
            p:P(L("HEAL_R_P1"))
            p:P(L("HEAL_R_P2"))
            p:Space(4)
            p:Tip(L("HEAL_R_TIP"))
        end,
        } },
    },
    {
        key = "PLATES", color = { 0.16, 0.30, 0.50 },
        spreads = { {
        -- erste Doppelseite: Voraussetzungen und andere Nameplate-Addons
        left = function(p)
            p:H(L("PLATES_PRE_HEAD"))
            p:P(L("PLATES_PRE_P1"))
            p:P(L("PLATES_PRE_P2"))
            p:P(L("PLATES_PRE_P3"))
            p:Space(4)
            p:Tip(L("PLATES_PRE_TIP"))
        end,
        right = function(p)
            p:H(L("PLATES_COMPAT_HEAD"))
            p:P(L("PLATES_COMPAT_P1"))
            p:P(L("PLATES_COMPAT_P2"))
            p:Space(4)
            p:Tip(L("PLATES_COMPAT_TIP"))
        end,
        }, {
        left = function(p)
            p:H(L("PLATES_L_HEAD"))
            p:P(L("PLATES_L_P"))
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
        end,
        right = function(p)
            p:H(L("PLATES_R_HEAD"))
            p:P(L("PLATES_R_P1"))
            p:P(L("PLATES_R_P2"))
            -- Verweis auf die Kapitel, in denen das schon mit Beispielen erklärt ist
            p:P(L("PLATES_SEE_ALSO"), FADED, 11)
            SeeAlso(p, { "TANK", "DPS" })
            p:Space(6)
            p:Tip(L("PLATES_R_TIP"))
        end,
        }, {
        -- zweite Doppelseite (Demo fürs Blättern innerhalb eines Kapitels)
        left = function(p)
            p:H(L("PLATES2_L_HEAD"))
            p:P(L("PLATES2_L_P"))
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
        end,
        right = function(p)
            p:H(L("PLATES2_R_HEAD"))
            p:P(L("PLATES2_R_P"))
            local b1 = Bar(p.f, TW, { 0.78, 0.18, 0.12 }, L("MOB_OGRE"), L("PLATES2_TARGET"))
            b1:SetPoint("TOPLEFT", PAD, -p.y)
            p.y = p.y + 22
            local b2 = Bar(p.f, TW, { 0.85, 0.66, 0.10 }, L("MOB_GOLEM"), L("PLATES2_BEHIND_WALL"))
            b2:SetPoint("TOPLEFT", PAD, -p.y)
            b2:SetAlpha(0.4)
            p.y = p.y + 32
            p:Tip(L("PLATES2_R_TIP"))
        end,
        } },
    },
    {
        key = "WARN", color = { 0.40, 0.22, 0.45 },
        spreads = { {
        left = function(p)
            p:H(L("WARN_L_HEAD"))
            p:P(L("WARN_L_P1"))
            p:P(L("WARN_L_LIST"))
            p:Space(4)
            local w = (TW - 12) / 2
            local b1 = InkButton(p.f, L("BTN_SOUND"), w, function() playSound("RAID_WARNING") end)
            b1:SetPoint("TOPLEFT", PAD, -p.y)
            local b2 = InkButton(p.f, L("BTN_EDGE"), w, FlashEdge)
            b2:SetPoint("LEFT", b1, "RIGHT", 12, 0)
            p.y = p.y + 34
        end,
        right = function(p)
            -- Wo in den Einstellungen und was es alles gibt
            p:H(L("WARN_WHERE_HEAD"))
            p:P(L("WARN_WHERE_P"))
            Opts(p, { "ALERT_GROUP", "SOUND", "SOUND_PICK", "SOUND_CHANNEL" })
        end,
        }, {
        left = function(p)
            Opts(p, { "EDGE", "EDGE_COLOR", "ALERT_TEST" })
            p:Space(4)
            p:Tip(L("WARN_R_TIP"))
        end,
        right = function(p)
            -- wie im Einstellungsfenster: Abschnitt Klassenfähigkeiten > Paladin
            p:H(L("WARN_R_HEAD"))
            p:H2(L("WARN_PAL_HEAD"))
            p:P(L("WARN_R_P"))
            p:P(L("WARN_PAL_WHERE"))
            p:Tip(L("WARN_CLASS_IDEAS"))
        end,
        } },
    },
    {
        -- Anpassung: jede Einstellung, in der Reihenfolge der Reiter
        key = "CUSTOM", color = { 0.50, 0.40, 0.12 },
        spreads = { {
        left = function(p)
            p:H(L("CUSTOM_HEAD"))
            p:P(L("CUSTOM_P"))
            p:H2(L("CUSTOM_GENERAL"))
            Opts(p, { "ROLE", "ROLE_SYNC" })
        end,
        right = function(p)
            Opts(p, { "MINIMAP", "LOCK" })
            p:H2(L("CUSTOM_TOOLS"))
            Opts(p, { "RESET" })
            -- eigener Abschnitt wie im Einstellungsfenster; weitere Klassen kommen hier dazu
            p:H2(L("WARN_R_HEAD"))
            p:P(L("CUSTOM_CLASS_P"), nil, 11)
        end,
        }, {
        left = function(p)
            p:H2(L("CUSTOM_ALERT"))
            Opts(p, { "ALERT_GROUP", "SOUND", "SOUND_PICK", "SOUND_CHANNEL" })
        end,
        right = function(p)
            Opts(p, { "EDGE", "EDGE_COLOR", "ALERT_TEST" })
        end,
        }, {
        left = function(p)
            p:H2(L("CUSTOM_DISPLAY"))
            Opts(p, { "TWF_PLATES", "SYMBOL_MARKS", "SHOW_ALL" })
        end,
        right = function(p)
            p:H2(L("CUSTOM_PLATES"))
            Opts(p, { "HEALTH_PCT", "PLATE_LEAD", "PLATE_SHARED" })
        end,
        }, {
        left = function(p)
            -- alles im Reiter Nameplates braucht die TWF-Nameplates
            p:Tip(L("CUSTOM_NEEDS_PLATES"))
            Opts(p, { "DEBUFFS", "ALPHA_TARGET", "ALPHA_OCCLUDED" })
        end,
        right = function(p)
            p:H2(L("CUSTOM_TABLE"))
            p:P(L("CUSTOM_TABLE_P"))
            Opts(p, { "ROW_COLOR", "ROW_BLINK", "ROW_THREAT" })
        end,
        }, {
        left = function(p)
            Opts(p, { "ROW_HEALTH", "ROW_SHOW", "RESET_COLORS" })
        end,
        right = function(p)
            p:H2(L("CUSTOM_STATES"))
            StateBars(p, {
                { "green", "ST_GREEN" }, { "yellow", "ST_YELLOW" }, { "red", "ST_RED" }, { "brown", "ST_BROWN" },
                { "yellow", "ST_PULL" }, { "blue", "ST_BLUE" }, { "grey", "ST_GREY" }, { "foreign", "ST_FOREIGN" },
            })
            p:Space(4)
            p:P(L("CUSTOM_STATES_P"))
        end,
        }, {
        left = function(p)
            p:H2(L("CUSTOM_LIST"))
            Opts(p, { "SHOW_LIST", "LIST_WHEN", "LIST_THREAT", "LIST_LEAD" })
        end,
        right = function(p)
            Opts(p, { "HIGHLIGHT", "ROWS", "LIST_LOOK", "TEST_ROWS" })
        end,
        }, {
        left = function(p)
            p:H2(L("CUSTOM_BARS"))
            Opts(p, { "BAR_ON", "BAR_STYLE", "BAR_WHEN", "BAR_ALPHA" })
        end,
        right = function(p)
            p:H2(L("CUSTOM_WALL"))
            p:P(L("CUSTOM_WALL_P"), nil, 11)
            p:H2(L("CUSTOM_CLASSIC"))
            Opts(p, { "CLASSIC_THREAT", "CLASSIC_LEAD", "CLASSIC_PETS" })
            p:P(L("CLASSIC_REST"), FADED, 11)
        end,
        } },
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

-- Aufbau (beim Öffnen und nach Sprachwechsel; Texthöhen lassen sich nur
-- messen, wenn das Buch sichtbar ist)
local builtLang
local function Build()
    for _, sp in ipairs(spreads) do
        if sp.L then sp.L:Hide(); sp.R:Hide() end
    end
    subtitle:SetText(L("SUBTITLE"))
    -- Kapitel mit variabler Seitenzahl (Patchnotes) neu umbrechen, z. B. nach Sprachwechsel
    for _, ch in ipairs(chapters) do
        if ch.dynamic then ch.spreads = ch.dynamic() end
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
            -- Prüfhilfe: Text zu lang für die Seite (v. a. ES/FR)
            if p.y > PAGE_BOTTOM_LIMIT then
                print(("|cffff6060TWF Buch-Test:|r Seite %d läuft über (%s, %d von %d Punkten)."):format(
                    number, lang, math.floor(p.y), PAGE_BOTTOM_LIMIT))
            end
        end
    end
    builtLang = lang
end

book:SetScript("OnShow", function()
    if builtLang ~= lang then Build() end
    ShowSpread(current, false)
    playSound("IG_SPELLBOOK_OPEN")
end)
book:SetScript("OnHide", function() playSound("IG_SPELLBOOK_CLOSE") end)

local function SetLanguage(code)
    lang = code
    if book:IsShown() then
        Build()
        ShowSpread(current, false)
    end
end

-- Geschlossenes Buch (Einband) ---------------------------------------------
-- Öffnen zeigt zuerst den Einband (rechte Buchhälfte). Klick: die Schließe springt
-- auf, der Deckel klappt über den Bund nach links, das Buch blendet ein.
-- Schließen (X) klappt den Deckel wieder zu und blendet den Einband aus.

local CW, CH = BW - SPINE_X, BH          -- Einband = rechte Buchhälfte
local COVER_SECONDS = 0.7
local GEM_X, GEM_Y = 206, 271            -- Mitte des Steins (aus einband-bauen.py)
local STRAP_X, STRAP_Y = 326, -251       -- Band: Biegung endet knapp hinter der rechten Kante

local cover = CreateFrame("Button", "TWFBuchTestCover", UIParent)
cover:SetSize(CW, CH)
cover:SetPoint("CENTER", UIParent, "CENTER", (BW - CW) / 2, 0)
cover:SetFrameStrata("HIGH")
cover:SetMovable(true)
cover:SetClampedToScreen(true)
cover:RegisterForDrag("LeftButton")
cover:Hide()
tinsert(UISpecialFrames, "TWFBuchTestCover")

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

-- Öffnen/Schließen von außen (Befehl, Minimap-Knopf)
local function ToggleBook()
    if book:IsShown() then
        CloseBook()
    elseif cover:IsShown() then
        cover:Hide()
    else
        ShowCover()
    end
end

SLASH_TWFBUCH1 = "/twfbuch"
SlashCmdList.TWFBUCH = function() ToggleBook() end

-- VORÜBERGEHEND: Minimap-Knopf + Sprachmenü nur für den Prototyp. Beim
-- Einbau in TWF entfallen beide: dort öffnet TWF das Buch, und die Sprache
-- kommt aus dem Spiel. Position wird nicht gespeichert (/reload reicht).
local mm = CreateFrame("Button", "TWFBuchTestMinimapButton", Minimap)

local menu = CreateFrame("Frame", "TWFBuchTestLangMenu", UIParent)
do
    local ROW_H = 20
    menu:SetSize(150, 30 + #LANGS * ROW_H)
    menu:SetFrameStrata("DIALOG")
    menu:SetClampedToScreen(true)
    menu:EnableMouse(true)
    menu:Hide()
    tinsert(UISpecialFrames, "TWFBuchTestLangMenu")
    local bg = Tiled(menu, "Paper", "BACKGROUND", 150, menu:GetHeight(), 180)
    bg:SetAllPoints()
    Outline(menu, { 0.30, 0.18, 0.08, 1 }, 2)
    local head = Text(menu, HFONT, 14, HEAD, 12, 8)
    menu.rows = {}
    for i, code in ipairs(LANGS) do
        local b = CreateFrame("Button", nil, menu)
        b:SetSize(150 - 16, ROW_H)
        b:SetPoint("TOPLEFT", 8, -(28 + (i - 1) * ROW_H))
        local hl = Fill(b, { 0.47, 0.35, 0.16, 0.20 }, "HIGHLIGHT")
        hl:SetAllPoints()
        b.check = b:CreateTexture(nil, "OVERLAY")
        b.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        b.check:SetSize(18, 18)
        b.check:SetPoint("LEFT", 2, 0)
        local fs = Text(b, BFONT, 12, INK)
        fs:SetPoint("LEFT", 24, 0)
        fs:SetText(ns.Locales[code].LANG_NAME)
        b:SetScript("OnClick", function()
            SetLanguage(code)
            menu:Hide()
        end)
        menu.rows[i] = b
    end
    menu:SetScript("OnShow", function(self)
        head:SetText(L("LANG_MENU"))
        for i, code in ipairs(LANGS) do self.rows[i].check:SetShown(code == lang) end
    end)
    -- Klick irgendwo anders schließt das Menü (falls das Spiel das Ereignis kennt)
    pcall(menu.RegisterEvent, menu, "GLOBAL_MOUSE_DOWN")
    menu:SetScript("OnEvent", function(self)
        if self:IsShown() and not self:IsMouseOver() and not mm:IsMouseOver() then self:Hide() end
    end)
end

do
    local angle = 200
    mm:SetSize(31, 31)
    mm:SetFrameStrata("MEDIUM")
    mm:SetFrameLevel(8)
    mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    mm:RegisterForDrag("LeftButton")
    mm:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local back = mm:CreateTexture(nil, "BACKGROUND")
    back:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    back:SetSize(20, 20)
    back:SetPoint("TOPLEFT", 7, -5)
    local icon = mm:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
    icon:SetSize(18, 18)
    icon:SetPoint("TOPLEFT", 7, -6)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if mm.CreateMaskTexture then
        local mask = mm:CreateMaskTexture()
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end
    local ring = mm:CreateTexture(nil, "OVERLAY")
    ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    ring:SetSize(53, 53)
    ring:SetPoint("TOPLEFT")

    local function place()
        local a = math.rad(angle)
        local r = Minimap:GetWidth() / 2 + 8
        mm:ClearAllPoints()
        mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
    end
    place()

    mm:SetScript("OnDragStart", function(self)
        menu:Hide()
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local s = Minimap:GetEffectiveScale()
            angle = math.deg(math.atan2(cy / s - my, cx / s - mx))
            place()
        end)
    end)
    mm:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    mm:SetScript("OnClick", function(self, button)
        if button == "RightButton" then
            if menu:IsShown() then menu:Hide() return end
            GameTooltip:Hide()
            menu:ClearAllPoints()
            menu:SetPoint("TOPRIGHT", self, "BOTTOMLEFT", 4, 4)
            menu:Show()
        else
            menu:Hide()
            ToggleBook()
        end
    end)
    mm:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("TWF Buch-Test")
        GameTooltip:AddLine(L("MM_LEFT"), 1, 1, 1)
        GameTooltip:AddLine(L("MM_RIGHT"), 1, 1, 1)
        GameTooltip:AddLine(L("MM_DRAG"), 1, 1, 1)
        GameTooltip:Show()
    end)
    mm:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local login = CreateFrame("Frame")
login:RegisterEvent("PLAYER_LOGIN")
login:SetScript("OnEvent", function()
    print("|cffe0b060TWF Buch-Test|r " .. L("LOADED"))
end)
