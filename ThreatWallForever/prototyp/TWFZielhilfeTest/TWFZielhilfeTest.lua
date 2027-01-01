--[[
  TWF Zielhilfe-Test — Prototyp zu Idee I59 (Gegner aus der Liste anvisieren).

  Zeile überfahren: Nummer der Zeile am Gegner, Balken größer, übrige blass.
  Zeile klicken:    Markierung bleibt stehen (HOLD Sekunden oder bis zum Anvisieren), der
                    Balken rückt samt Klickfläche nach oben aus dem Haufen heraus.
  Balken klicken:   visiert an (macht das Spiel selbst).
  Fokus-Knopf:      sicherer Knopf auf "focus", hängt bewusst nicht an der Liste, sonst
                    dürfte sich die Liste im Kampf nicht mehr verändern.
  Positionen der Nameplates sind nicht lesbar: nur ankern, nie messen.
  Befehle: /twfz (Liste an/aus), /twfz hoch 90, /twfz seite -40, /twfz standard,
           /twfz log, /twfz leeren
]]

local ADDON = ...
local MAX_ROWS, ROW_H, WIDTH = 12, 22, 210
local HOLD = 5              -- Sekunden, die ein Zeilenklick hält
local GROW_X, GROW_Y = 28, 7 -- so weit wächst der Balken je Seite
local GROW_TEXT = 0.35      -- Schrift wächst um diesen Anteil
local GROW_SPEED = 8        -- 1/8 Sekunde bis zur vollen Größe
local DEFAULT_UP, DEFAULT_SIDE = 90, 0   -- so weit rückt der angeklickte Balken (einstellbar)
local STEP = 10             -- Schritt der Knöpfe
local HEAD = 42             -- Höhe von Titel und Einstellzeile über der Liste
local MAX_W, MAX_H = 512, 256   -- größte Nameplate, die das Spiel erlaubt
local DIM = 0.25            -- Deckkraft der übrigen Balken
local TICK = 0.2
local LOG_MAX = 200

local db
local rows, order = {}, {}
local hoverUnit, pinUnit, pinUntil, markedUnit
local growth = setmetatable({}, { __mode = 'k' })   -- TWF-Balken -> 0..1
local shift = setmetatable({}, { __mode = 'k' })    -- TWF-Balken -> 0..1 (nach oben gerückt)
local hits = setmetatable({}, { __mode = 'k' })     -- Nameplate -> eigene Klickfläche
local hooked = setmetatable({}, { __mode = 'k' })
local busy = false          -- eigene Änderungen lösen die Hooks nicht erneut aus

-- Hilfen -------------------------------------------------------------------------------------

local function isSecret(v) return issecretvalue ~= nil and issecretvalue(v) end

-- Aufruf mit Schutz; geheime oder fehlende Werte werden nil
local function read(fn, ...)
  if not fn then return nil end
  local ok, v = pcall(fn, ...)
  if not ok or isSecret(v) then return nil end
  return v
end

local function where()
  return (IsInInstance() and 'Instanz' or 'draussen') .. (InCombatLockdown() and ', Kampf' or '')
end

local function log(text)
  if not db then return end
  local l = db.log
  l[#l + 1] = date('%H:%M:%S') .. ' [' .. where() .. '] ' .. text
  while #l > LOG_MAX do table.remove(l, 1) end
end

local said = {}
local function once(key, text)
  if said[key] then return end
  said[key] = true
  log(text)
  print('|cffffcc00TWF-Test:|r ' .. text)
end

-- Geschützte Ausführung mit einmaliger Meldung im Chat
local function try(key, fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then once(key, key .. ' geht nicht: ' .. tostring(err)) end
  return ok
end

local function plateOf(unit)
  if not unit then return nil end
  local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
  return ok and plate or nil
end

local function healthBar(plate)
  local uf = plate.UnitFrame
  return uf and (uf.healthBar or uf.HealthBar) or plate
end

-- TWF-Balken, nur wenn er wirklich gezeigt wird (außerhalb des Kampfs zeigt TWF nur den Namen)
local function twfBar(plate)
  local p = plate.twfPlate
  if p and p:IsShown() and p.bar and p.bar:IsShown() then return p end
end

-- Ersatzrahmen und Nummer --------------------------------------------------------------------

-- Eine Linie von der Liste zum Gegner lässt das Spiel nicht zu (Tests 2026-12-31): Von außen
-- darf sich nichts an eine Nameplate hängen ("Not allowed to depend on Frame"), und ein Kind
-- der Nameplate darf sich nicht an die Liste hängen ("... on Button"). Deshalb die Nummer.
local host = CreateFrame('Frame', nil, UIParent)   -- nur für den Takt
local marks = setmetatable({}, { __mode = 'k' })   -- Nameplate -> Markierung
local current                                      -- gerade gezeigte Markierung

local EDGE = 4   -- Breite eines Randstreifens

-- Nicht auf ganze Bildpunkte einrasten, sonst ruckeln dünne Teile bei Bewegung
local function smooth(region)
  pcall(region.SetSnapToPixelGrid, region, false)
  pcall(region.SetTexelSnappingBias, region, 0)
end

local function markOf(plate)
  local m = marks[plate]
  if m then return m end
  local f = CreateFrame('Frame', nil, plate)
  f:Hide()
  f:SetIgnoreParentAlpha(true)
  f:SetFrameStrata('HIGH')
  m = { frame = f, edges = {} }
  -- Rahmen für Gegner ohne TWF-Balken. Harte dünne Striche flackern, wenn sich die Nameplate
  -- bewegt (Bob 2026-12-31): je Kante zwei Streifen, die nach außen und innen auslaufen.
  for _, side in ipairs({ 'TOP', 'BOTTOM', 'LEFT', 'RIGHT' }) do
    local flat = side == 'TOP' or side == 'BOTTOM'
    for _, inner in ipairs({ true, false }) do
      local x = f:CreateTexture(nil, 'OVERLAY')
      x:SetColorTexture(1, 1, 1, 1)
      smooth(x)
      -- Streifen liegt mit seiner kräftigen Seite auf der Kante des Rahmens
      local low = (side == 'TOP' or side == 'RIGHT') ~= inner   -- kräftig unten bzw. links
      local own = flat and (low and 'BOTTOM' or 'TOP') or (low and 'LEFT' or 'RIGHT')
      if flat then
        x:SetPoint(own .. 'LEFT', f, side .. 'LEFT')
        x:SetPoint(own .. 'RIGHT', f, side .. 'RIGHT')
        x:SetHeight(EDGE)
      else
        x:SetPoint('TOP' .. own, f, 'TOP' .. side)
        x:SetPoint('BOTTOM' .. own, f, 'BOTTOM' .. side)
        x:SetWidth(EDGE)
      end
      local full, none = CreateColor(1, 0.82, 0, 1), CreateColor(1, 0.82, 0, 0)
      x:SetGradient(flat and 'VERTICAL' or 'HORIZONTAL', low and full or none, low and none or full)
      m.edges[#m.edges + 1] = x
    end
  end
  -- Gleiche Nummer wie in der Listenzeile, neben dem Balken
  m.number = f:CreateFontString(nil, 'OVERLAY', 'GameFontNormalHuge')
  m.number:SetPoint('RIGHT', f, 'LEFT', -GROW_X, 0)
  m.number:SetTextColor(1, 0.82, 0)
  marks[plate] = m
  return m
end

local function placeMark(m, plate, x, y)
  local hb = healthBar(plate)
  m.frame:ClearAllPoints()
  m.frame:SetPoint('TOPLEFT', hb, 'TOPLEFT', -8 + x, 8 + y)
  m.frame:SetPoint('BOTTOMRIGHT', hb, 'BOTTOMRIGHT', 8 + x, -8 + y)
end

-- Klickfläche --------------------------------------------------------------------------------

-- Blizzard erlaubt eine eigene Klickfläche, wenn sie zur Nameplate gehört und in der Nähe des
-- Gegners bleibt. Setzen darf man sie im Kampf nur in dem Moment, in dem die Nameplate einem
-- Gegner zugeteilt wird oder Blizzard sie selbst neu setzt. Danach wird nur noch unser Rahmen
-- verschoben, an dem sie hängt.
local hitBusy = false

local function placeHit(h, plate, x, y)
  local hb = healthBar(plate)
  local gx, gy = 10, 5
  if x ~= 0 or y ~= 0 then gx, gy = GROW_X + 6, GROW_Y + 4 end
  h:ClearAllPoints()
  h:SetPoint('TOPLEFT', hb, 'TOPLEFT', -gx + x, gy + 14 + y)
  h:SetPoint('BOTTOMRIGHT', hb, 'BOTTOMRIGHT', gx + x, -gy + y)
end

local function installHit(plate)
  local unit = plate.unitToken
  if not unit or not plate.SetAllHitTestPoints then return end
  local h = hits[plate]
  if not h then
    h = CreateFrame('Frame', nil, plate)
    hits[plate] = h
    local function again()
      if hitBusy then return end
      h.ok = false
      installHit(plate)
    end
    for _, name in ipairs({ 'SetHitTestPoints', 'SetAllHitTestPoints', 'ClearAllHitTestPoints' }) do
      hooksecurefunc(plate, name, again)
    end
  end
  -- Freundliche behalten Blizzards Klickfläche
  if h.ok or read(UnitCanAttack, 'player', unit) == false then return end
  if not read(plate.CanChangeHitTestPoints, plate) then return end
  hitBusy = true
  if try('Klickflaeche', function()
      placeHit(h, plate, 0, 0)
      plate:SetAllHitTestPoints(h)
    end) then h.ok = true end
  hitBusy = false
end

-- Darf diese Nameplate gerade verrückt werden? Ohne Klickfläche ginge der Klick ins Leere.
local function canShift(plate)
  local h = hits[plate]
  if not (h and h.ok) then return false, 'keine eigene Klickflaeche' end
  if InCombatLockdown() and h:IsProtected() then return false, 'Klickflaeche im Kampf gesperrt' end
  return true
end

-- Klicks zählen nur innerhalb der Nameplate. Blizzard baut sie von unten auf, zusätzliche Höhe
-- ist also freier Platz nach oben. Nur außerhalb des Kampfs erlaubt, höchstens 256.
local baseW, baseH
local widened = false

-- Größte Verschiebung, bei der die Klickfläche noch in die Nameplate passt
local function limits()
  if not baseH then return 120, 120 end
  local up = math.floor((MAX_H - 30 - baseH) / STEP) * STEP
  local side = math.floor((MAX_W - baseW) / 2 / STEP) * STEP
  return math.max(0, up), math.max(0, side)
end

-- Eine breitere Nameplate zöge Blizzards Balken mit in die Breite: Inhalt auf altem Maß halten
local function fitContent(plate)
  local uf = plate.UnitFrame
  if not uf or not baseH or (not widened and not uf.twfzFit) then return end
  try('Inhalt halten', function()
    uf:ClearAllPoints()
    if widened then
      uf:SetSize(baseW, baseH)
      uf:SetPoint('BOTTOM', plate, 'BOTTOM')
    else
      uf:SetAllPoints(plate)
    end
    uf.twfzFit = widened or nil
  end)
end

local function makeRoom()
  if InCombatLockdown() or not db then return end
  try('Platz schaffen', function()
    if not baseH then baseW, baseH = C_NamePlate.GetNamePlateSize() end
    local maxUp, maxSide = limits()
    db.up, db.side = math.min(db.up, maxUp), math.max(-maxSide, math.min(maxSide, db.side))
    local wantW = math.min(MAX_W, baseW + 2 * math.abs(db.side))
    local wantH = math.min(MAX_H, baseH + db.up + 30)
    local w, h = C_NamePlate.GetNamePlateSize()
    widened = db.side ~= 0
    if math.abs(h - wantH) > 1 or math.abs(w - wantW) > 1 then
      C_NamePlate.SetNamePlateSize(wantW, wantH)
      log(('Nameplate-Platz %d x %d statt %d x %d'):format(wantW, wantH, baseW, baseH))
    end
    for _, plate in ipairs(C_NamePlate.GetNamePlates() or {}) do fitContent(plate) end
  end)
end

-- Balken vergrößern und abdunkeln ------------------------------------------------------------

-- TWF legt den Balken mit allen Ecken auf Blizzards Lebensleiste. Größer wird er deshalb nur
-- über versetzte Ecken; SetScale vergrößert allein die Schrift.
local function applySize(p)
  local g, a = growth[p] or 0, p.twfzAnchor
  local x, y = db.side * (shift[p] or 0), db.up * (shift[p] or 0)
  if not a then return end
  busy = true
  try('Balken vergroessern', function()
    local s = 1 + GROW_TEXT * g
    p:SetScale(s)
    p:ClearAllPoints()
    if g == 0 and x == 0 and y == 0 then
      p:SetAllPoints(a)
    else
      p:SetPoint('TOPLEFT', a, 'TOPLEFT', (-GROW_X * g + x) / s, (GROW_Y * g + y) / s)
      p:SetPoint('BOTTOMRIGHT', a, 'BOTTOMRIGHT', (GROW_X * g + x) / s, (-GROW_Y * g + y) / s)
    end
  end)
  busy = false
end

-- Balken, Markierung und Klickfläche gemeinsam verrücken
local function applyShift(p)
  local plate = p.twfzPlate
  if not plate then return end
  local x, y = db.side * (shift[p] or 0), db.up * (shift[p] or 0)
  applySize(p)
  if marks[plate] then try('Markierung verschieben', placeMark, marks[plate], plate, x, y) end
  local h = hits[plate]
  if h and h.ok and not (InCombatLockdown() and h:IsProtected()) then
    try('Klickflaeche verschieben', placeHit, h, plate, x, y)
  end
end

local function applyAlpha(p)
  if not markedUnit then return end
  busy = true
  pcall(p.SetAlpha, p, p.twfzUnit == markedUnit and 1 or DIM)
  busy = false
end

-- Markierten TWF-Balken vor alle anderen Nameplates holen (Bob 2026-12-31). Nur der eigene
-- Balken: Blizzards Nameplates umzusortieren ist im Kampf gesperrt. Der Klick trifft deshalb
-- weiter die Nameplate, die bei Blizzard oben liegt.
local FRONT = 'HIGH'        -- MEDIUM reichte im Spiel nicht (Bob 2026-12-31)
local function applyFront(p, front)
  if (p.twfzFront or false) == front then return end
  if front then p.twfzStrata = read(p.GetFrameStrata, p) or 'BACKGROUND' end
  if try('Balken nach vorn', p.SetFrameStrata, p, front and FRONT or p.twfzStrata) then
    p.twfzFront = front
  end
end

-- TWF setzt Lage und Deckkraft in jedem Takt neu: direkt danach wieder anwenden
local function hook(p)
  if hooked[p] then return end
  hooked[p] = true
  hooksecurefunc(p, 'SetAllPoints', function(self)
    if not busy and ((growth[self] or 0) > 0 or (shift[self] or 0) > 0) then applySize(self) end
  end)
  hooksecurefunc(p, 'SetAlpha', function(self, a)
    if busy then return end
    self.twfzAlpha = a      -- Wert von TWF merken, zum Zurückstellen
    applyAlpha(self)
  end)
end

-- Gegner sammeln -----------------------------------------------------------------------------

local function wanted(unit)
  -- geheim = unbekannt: lieber zeigen als verschweigen
  if read(UnitCanAttack, 'player', unit) == false then return false end
  if read(UnitIsDead, unit) then return false end
  -- im Kampf nur Gegner im Kampf, sonst alle in der Nähe (zum Ausprobieren)
  if InCombatLockdown() and read(UnitAffectingCombat, unit) == false then return false end
  return true
end

-- Feste Reihenfolge: Neue unten dran, damit die Zeilen beim Zielen nicht springen
local seen = 0   -- gefundene Nameplates, auch die nicht gezeigten

local function collect()
  local now = {}
  seen = 0
  for _, plate in ipairs(C_NamePlate.GetNamePlates() or {}) do
    -- Feldname laut Blizzard_NamePlateBase.lua (Build 71619); ältere Namen als Rückfall
    local unit = plate.unitToken or plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
    seen = seen + 1
    if not unit then once('kennung', 'Nameplate ohne Kennung gefunden') end
    if unit and wanted(unit) then now[unit] = plate end
    if not (hits[plate] and hits[plate].ok) then installHit(plate) end
    local p = plate.twfPlate
    if p then
      p.twfzUnit, p.twfzAnchor, p.twfzPlate = unit, healthBar(plate), plate
      hook(p)
    end
  end
  for i = #order, 1, -1 do
    if now[order[i]] then now[order[i]] = nil else table.remove(order, i) end
  end
  local new = {}
  for unit in pairs(now) do new[#new + 1] = unit end
  table.sort(new)
  for _, unit in ipairs(new) do order[#order + 1] = unit end
end

-- Markierung ---------------------------------------------------------------------------------

local function behind(unit)
  local fn = C_NamePlateManager and C_NamePlateManager.IsNamePlateUnitBehindCamera
  if not fn then return nil end
  local ok, v = pcall(fn, unit)
  if ok and isSecret(v) then once('kamera', 'Hinter-dir-Abfrage ist GEHEIM') return nil end
  if ok and v then once('hinten-' .. where(), 'Gegner hinter dir erkannt (' .. where() .. ')') end
  return ok and v or nil
end

local list   -- Fenster, siehe unten

local function hideMark()
  if not current then return end
  current.frame:Hide()
  current = nil
end

local function setMark(unit)
  if unit == markedUnit then return end
  markedUnit = unit
  hideMark()
  -- Deckkraft wieder so, wie TWF sie zuletzt gesetzt hat
  if not unit then
    busy = true
    for p in pairs(hooked) do pcall(p.SetAlpha, p, p.twfzAlpha or 1) end
    busy = false
  end
end

local function drawMark()
  local unit = markedUnit
  local plate = plateOf(unit)
  if not plate then return end
  local ok, m = pcall(markOf, plate)
  if not ok then once('markierung', 'Markierung geht nicht: ' .. tostring(m)) return end
  if current ~= m then
    hideMark()
    current = m
    local p = plate.twfPlate
    local s = p and shift[p] or 0
    placeMark(m, plate, db.side * s, db.up * s)
    m.frame:Show()
  end
  for i, r in ipairs(rows) do
    if r:IsShown() and r.unit == unit then m.number:SetText(i) break end
  end
  once('marke-' .. where(), 'Markierung gezeigt (' .. where() .. ')')
  local bar = twfBar(plate)
  for _, x in ipairs(m.edges) do x:SetShown(not bar) end
end

local function unpin(why)
  if not pinUnit then return end
  log('Markierung ' .. pinUnit .. ' beendet: ' .. why)
  pinUnit, pinUntil = nil, nil
end

local function chooseMark()
  if pinUnit and GetTime() > pinUntil then unpin('Zeit abgelaufen') end
  hoverUnit = nil
  if not pinUnit then
    for _, r in ipairs(rows) do
      if r:IsShown() and r:IsMouseOver() then hoverUnit = r.unit break end
    end
  end
  setMark(pinUnit or hoverUnit)
end

-- Liste --------------------------------------------------------------------------------------

list = CreateFrame('Frame', 'TWFZielhilfeListe', UIParent)
list:SetSize(WIDTH, 40)
list:SetPoint('LEFT', UIParent, 'LEFT', 260, 120)
list:SetMovable(true)
list:SetClampedToScreen(true)
list:EnableMouse(true)
list:RegisterForDrag('LeftButton')
local bg = list:CreateTexture(nil, 'BACKGROUND')
bg:SetAllPoints()
bg:SetColorTexture(0, 0, 0, 0.6)
local title = list:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
title:SetPoint('TOPLEFT', 6, -5)

local function buildRow(i)
  local r = CreateFrame('Button', nil, list)
  r:SetHeight(ROW_H)
  r:SetPoint('TOPLEFT', 4, -HEAD - (i - 1) * (ROW_H + 2))
  r:SetPoint('RIGHT', -4, 0)
  r.bg = r:CreateTexture(nil, 'BACKGROUND')
  r.bg:SetAllPoints()
  r.frame = r:CreateTexture(nil, 'BORDER')
  r.frame:SetPoint('TOPLEFT')
  r.frame:SetPoint('BOTTOMLEFT')
  r.frame:SetWidth(4)
  r.frame:SetColorTexture(1, 0.82, 0, 1)
  r.info = r:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  r.info:SetPoint('RIGHT', -5, 0)
  r.name = r:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  r.number = r:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
  r.number:SetPoint('LEFT', 8, 0)
  r.name:SetPoint('LEFT', r.number, 'RIGHT', 4, 0)
  r.name:SetPoint('RIGHT', r.info, 'LEFT', -4, 0)
  r.name:SetJustifyH('LEFT')
  r.name:SetWordWrap(false)
  r:SetScript('OnClick', function(self)
    if not self.unit then return end
    if pinUnit then unpin('andere Zeile') end
    pinUnit, pinUntil = self.unit, GetTime() + HOLD
    local plate = plateOf(pinUnit)
    local ok, why = plate and canShift(plate)
    log('Zeile geklickt: ' .. pinUnit .. (ok and ', rueckt nach oben' or ', bleibt stehen: ' .. tostring(why)))
    chooseMark()
  end)
  rows[i] = r
  return r
end

-- Farbe nach eigener Bedrohungsstufe (über Nameplates lesbar)
local function rowColor(unit)
  local s = read(UnitThreatSituation, 'player', unit)
  if s == nil then return 0.3, 0.3, 0.3 end
  if s >= 3 then return 0.1, 0.5, 0.1 end
  if s >= 1 then return 0.6, 0.5, 0 end
  return 0.6, 0.1, 0.1
end

local function draw()
  local n = math.min(#order, MAX_ROWS)
  title:SetText('TWF Zielhilfe-Test (' .. #order .. ' von ' .. seen .. ')')
  for i = 1, n do
    local r, unit = rows[i] or buildRow(i), order[i]
    r.unit = unit
    -- Name kann geheim sein: nur weiterreichen
    if not pcall(function() r.name:SetText((UnitName(unit))) end) then r.name:SetText('?') end
    local red, green, blue = rowColor(unit)
    r.bg:SetColorTexture(red, green, blue, 0.85)
    r.info:SetText(read(UnitIsUnit, unit, 'target') and 'Ziel' or behind(unit) and 'hinter dir' or '')
    r.frame:SetShown(unit == markedUnit)
    r.number:SetText(i)
    r:Show()
  end
  for i = n + 1, #rows do
    rows[i].unit = nil
    rows[i]:Hide()
  end
  list:SetHeight(HEAD + 4 + n * (ROW_H + 2))
end

-- Fokus-Knopf --------------------------------------------------------------------------------

local focus
local function placeFocus()
  if not focus or InCombatLockdown() then return end
  local x, y = list:GetLeft(), list:GetTop()
  if not (x and y) then return end
  focus:ClearAllPoints()
  focus:SetPoint('BOTTOMLEFT', UIParent, 'BOTTOMLEFT', x, y + 4)
end

local function buildFocus()
  if focus or InCombatLockdown() then return end
  focus = CreateFrame('Button', 'TWFZielhilfeFokus', UIParent, 'SecureActionButtonTemplate')
  focus:SetSize(WIDTH, ROW_H)
  focus:SetAttribute('type', 'target')
  focus:SetAttribute('unit', 'focus')
  focus:RegisterForClicks('AnyUp', 'AnyDown')
  local t = focus:CreateTexture(nil, 'BACKGROUND')
  t:SetAllPoints()
  t:SetColorTexture(0.15, 0.3, 0.6, 0.9)
  focus.text = focus:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  focus.text:SetPoint('CENTER')
  focus:HookScript('OnClick', function(_, _, down)
    if down then return end
    C_Timer.After(0.1, function()
      local hit = read(UnitIsUnit, 'focus', 'target')
      log('Fokus-Knopf: ' .. (hit and 'Ziel = Fokus' or 'Ziel ist nicht der Fokus oder nicht lesbar'))
    end)
  end)
  placeFocus()
  RegisterUnitWatch(focus)   -- Spiel blendet ihn selbst ein und aus, auch im Kampf
end

local function drawFocus()
  if not focus then return end
  if not pcall(function() focus.text:SetFormattedText('Fokus: %s', (UnitName('focus'))) end) then
    focus.text:SetText('Fokus')
  end
end

list:SetScript('OnDragStart', function(self) self:StartMoving() end)
list:SetScript('OnDragStop', function(self)
  self:StopMovingOrSizing()
  placeFocus()
end)

-- Verschiebung einstellen --------------------------------------------------------------------

local upText, sideText

local function showOffsets()
  upText:SetText('Hoch ' .. db.up)
  sideText:SetText(db.side == 0 and 'Seite 0' or db.side < 0 and 'Links ' .. -db.side or 'Rechts ' .. db.side)
end

local function setOffsets(up, side)
  local maxUp, maxSide = limits()
  up = math.max(0, math.min(maxUp, up))
  side = math.max(-maxSide, math.min(maxSide, side))
  if InCombatLockdown() and (up > db.up or math.abs(side) > math.abs(db.side)) then
    print('|cffffcc00TWF-Test:|r Weiter weg geht erst nach dem Kampf.')
    return
  end
  db.up, db.side = up, side
  makeRoom()
  showOffsets()
  log(('Verschiebung: hoch %d, seite %d'):format(db.up, db.side))
  -- Vorschau: den markierten oder ersten Gegner zeigen
  local unit = pinUnit or order[1]
  if unit then
    pinUnit, pinUntil = unit, GetTime() + HOLD
    chooseMark()
    local plate = plateOf(unit)
    local p = plate and plate.twfPlate
    if p and hooked[p] then applyShift(p) end
  end
end

local function stepButton(text, x, dUp, dSide)
  local b = CreateFrame('Button', nil, list)
  b:SetSize(18, 16)
  b:SetPoint('TOPLEFT', x, -21)
  local t = b:CreateTexture(nil, 'BACKGROUND')
  t:SetAllPoints()
  t:SetColorTexture(0.25, 0.25, 0.3, 1)
  local s = b:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
  s:SetPoint('CENTER')
  s:SetText(text)
  b:SetScript('OnClick', function() setOffsets(db.up + dUp, db.side + dSide) end)
end

local function buildOffsets()
  stepButton('-', 5, -STEP, 0)
  upText = list:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  upText:SetPoint('TOP', list, 'TOPLEFT', 52, -24)
  stepButton('+', 81, STEP, 0)
  stepButton('<', 107, 0, -STEP)
  sideText = list:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  sideText:SetPoint('TOP', list, 'TOPLEFT', 156, -24)
  stepButton('>', 187, 0, STEP)
  showOffsets()
end

-- Takt und Ereignisse ------------------------------------------------------------------------

local wait = 0
host:SetScript('OnUpdate', function(_, dt)
  wait = wait + dt
  if wait >= TICK then
    wait = 0
    collect()
    if list:IsShown() then draw() drawFocus() end
  end
  if list:IsShown() then chooseMark() else setMark(nil) end
  if markedUnit then drawMark() end
  for p in pairs(hooked) do
    local g = growth[p] or 0
    local goal = (markedUnit and p.twfzUnit == markedUnit) and 1 or 0
    if g ~= goal then
      g = goal > g and math.min(1, g + dt * GROW_SPEED) or math.max(0, g - dt * GROW_SPEED)
      growth[p] = g
      applySize(p)
    end
    local s = shift[p] or 0
    local up = (pinUnit and goal == 1 and p.twfzPlate and canShift(p.twfzPlate)) and 1 or 0
    if s ~= up then
      s = up > s and math.min(1, s + dt * GROW_SPEED) or math.max(0, s - dt * GROW_SPEED)
      shift[p] = s
      applyShift(p)
    end
    applyFront(p, goal == 1)
    applyAlpha(p)
  end
end)

local events = CreateFrame('Frame')
for _, e in ipairs({ 'ADDON_LOADED', 'PLAYER_LOGIN', 'PLAYER_REGEN_ENABLED', 'PLAYER_TARGET_CHANGED',
    'NAME_PLATE_UNIT_ADDED', 'NAME_PLATE_UNIT_REMOVED', 'PLAYER_ENTERING_WORLD', 'ADDON_ACTION_BLOCKED', 'ADDON_ACTION_FORBIDDEN' }) do
  events:RegisterEvent(e)
end
events:SetScript('OnEvent', function(_, event, arg, arg2)
  if event == 'ADDON_LOADED' then
    if arg == ADDON then
      TWFZielhilfeTestDB = TWFZielhilfeTestDB or {}
      db = TWFZielhilfeTestDB
      db.log = db.log or {}
      db.up, db.side = db.up or DEFAULT_UP, db.side or DEFAULT_SIDE
    end
  elseif event == 'PLAYER_LOGIN' then
    buildFocus()
    buildOffsets()
    print('|cffffcc00TWF Zielhilfe-Test|r geladen. /twfz = Liste an/aus')
    local ok, off = pcall(C_CVar.GetCVar, 'nameplateShowOffscreen')
    log('geladen, Build ' .. tostring((select(2, GetBuildInfo()))) .. ', Nameplates ausserhalb des Bilds: ' .. tostring(ok and off))
  elseif event == 'PLAYER_REGEN_ENABLED' then
    makeRoom()
    buildFocus()
    placeFocus()
  elseif event == 'PLAYER_TARGET_CHANGED' then
    if pinUnit then
      local hit = read(UnitIsUnit, pinUnit, 'target')
      if hit then
        unpin('ANVISIERT, richtiger Gegner')
      elseif read(UnitExists, 'target') then
        local got = '?'
        for _, unit in ipairs(order) do
          if read(UnitIsUnit, unit, 'target') then got = unit end
        end
        log('Ziel gewechselt: ' .. got .. ' statt ' .. pinUnit .. ', ' .. #order .. ' Gegner in der Liste')
      end
    end
  elseif event == 'NAME_PLATE_UNIT_ADDED' then
    local plate = plateOf(arg)
    if plate then fitContent(plate) installHit(plate) end   -- sofort: nur jetzt auch im Kampf erlaubt
  elseif event == 'PLAYER_ENTERING_WORLD' then
    C_Timer.After(2, makeRoom)            -- nach Blizzards eigener Einrichtung
  elseif event == 'NAME_PLATE_UNIT_REMOVED' then
    -- Nummern werden neu vergeben: nichts Altes stehen lassen
    if arg == pinUnit then unpin('Balken verschwunden') end
    if arg == markedUnit then setMark(nil) end
    for i = #order, 1, -1 do
      if order[i] == arg then table.remove(order, i) end
    end
    for _, r in ipairs(rows) do
      if r.unit == arg then r.unit = nil r:Hide() end
    end
    local plate = plateOf(arg)
    local p = plate and plate.twfPlate
    if p and hooked[p] then
      growth[p], shift[p] = 0, 0
      applyShift(p)
      applyFront(p, false)
      p.twfzUnit = nil
    end
  elseif arg == ADDON then
    once(event .. tostring(arg2), 'Vom Spiel blockiert: ' .. tostring(arg2))
  end
end)

SLASH_TWFZ1 = '/twfz'
SlashCmdList.TWFZ = function(msg)
  if msg == 'log' then
    for i = math.max(1, #db.log - 14), #db.log do print(db.log[i]) end
  elseif msg == 'leeren' then
    wipe(db.log)
    print('TWF-Test: Protokoll geleert')
  elseif msg == 'standard' then
    setOffsets(DEFAULT_UP, DEFAULT_SIDE)
  elseif msg:match('^hoch%s+%-?%d+$') then
    setOffsets(tonumber(msg:match('%-?%d+')), db.side)
  elseif msg:match('^seite%s+%-?%d+$') then
    setOffsets(db.up, tonumber(msg:match('%-?%d+')))
  else
    list:SetShown(not list:IsShown())
  end
end
