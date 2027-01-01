--[[
  Zielruf.lua — einen Gegner aus der Liste nach vorn rufen (Anforderung AS, Nutzer 2026-12-31).

  Zeile überfahren: Der Balken des Gegners wird größer und liegt vorn, die übrigen werden blass.
  Zeile klicken:    Der Balken rückt zusätzlich aus dem Haufen heraus und bleibt dort, bis du
                    ihn anvisierst, die Zeile noch einmal klickst oder die Zeit abläuft.
  Balken klicken:   visiert an. Das macht das Spiel, TWF verschiebt nur die Klickfläche mit.

  Warum nicht direkt aus der Liste anvisieren? nameplateN ist kein erlaubtes Ziel (Test
  2026-10-03), und Klickflächen an festen Bildschirmstellen hat Blizzard am 03.11.2026 gesperrt.
  Erlaubt ist eine eigene Klickfläche, die zur Nameplate gehört und beim Gegner bleibt. Setzen
  darf man sie im Kampf nur in dem Moment, in dem die Nameplate einem Gegner zugeteilt wird oder
  Blizzard sie selbst neu setzt. Danach bewegt TWF nur noch den eigenen Rahmen, an dem sie hängt.

  Größe und Lage des Balkens setzt Nameplates.lua (place); dieses Modul liefert nur die Werte.
]]

local _, ns = ...
local C = ns.Config
local L = ns.L
local CALL = C.CALL

local pinned, hovered        -- gerufene bzw. überfahrene Nameplate (Frame)
local pinnedUntil = 0
local hoverRow               -- Listenzeile unter der Maus
local shapes = {}            -- Nameplate -> { grow = 0..1, shift = 0..1 }
local hits = setmetatable({}, { __mode = 'k' })   -- Nameplate -> eigener Rahmen der Klickfläche
local origs = setmetatable({}, { __mode = 'k' })  -- Nameplate -> Rahmen in Blizzards Originalmaß
local watched = setmetatable({}, { __mode = 'k' }) -- Elemente anderer Addons, deren Lage TWF hält
local base, room, wanted     -- Größe der Nameplates: Blizzards Wert, zuletzt gesetzt, gewünscht
local ready = false          -- erst nach Blizzards eigener Einrichtung (CALL.LOGIN_DELAY)
local failSeen = {}          -- Debug-Hinweise nur einmal

local driver = CreateFrame('Frame')
driver:Hide()

local function enabled()
  return ns.db and ns.db.listCall and ns.db.twfNameplates or false
end

-- Bei "Gestapelt" liegen die Balken schon auseinander, und höhere Nameplates würden Blizzards
-- Abstände auseinanderziehen: dort nur größer und nach vorn, nicht verschieben.
function ns.callShiftable()
  return enabled() and not ns.cvarOn(C.PLATE_STACK_CVAR)
end

local function try(what, fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok and not failSeen[what] then
    failSeen[what] = true
    ns.dbg('CALL', what .. ' fehlgeschlagen: ' .. tostring(err))
  end
  return ok
end

local function plateOf(unit)
  local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
  return ok and plate or nil
end

local function healthBar(plate)
  local uf = plate.UnitFrame
  return uf and (uf.healthBar or uf.HealthBar) or plate
end

local function current() return pinned or hovered end

-- Klickfläche ----------------------------------------------------------------------------------

local function placeHit(plate, x, y)
  local H = (x ~= 0 or y ~= 0) and CALL.HIT_CALLED or CALL.HIT
  local h, hb = hits[plate], healthBar(plate)
  h:ClearAllPoints()
  h:SetPoint('TOPLEFT', hb, 'TOPLEFT', -H.SIDE + x, H.TOP + y)
  h:SetPoint('BOTTOMRIGHT', hb, 'BOTTOMRIGHT', H.SIDE + x, -H.BOTTOM + y)
end

local settingHit = false     -- eigener Aufruf, kein Zurücksetzen durch Blizzard

local function installHit(plate)
  if not (ns.callShiftable() and plate.SetAllHitTestPoints) then return end
  local unit = plate.unitToken
  if not unit then return end
  local h = hits[plate]
  if not h then
    h = CreateFrame('Frame', nil, plate)
    hits[plate] = h
    -- Blizzard setzt die Fläche bei jeder Neuverwendung neu: im selben Moment wieder unsere
    for _, name in ipairs({ 'SetHitTestPoints', 'SetAllHitTestPoints', 'ClearAllHitTestPoints' }) do
      hooksecurefunc(plate, name, function()
        if settingHit then return end
        h.ready = false
        installHit(plate)
      end)
    end
  end
  if h.ready then return end
  -- Freundliche Einheiten behalten Blizzards Klickfläche
  local okA, hostile = pcall(UnitCanAttack, 'player', unit)
  if not okA or ns.plain(hostile) == false then return end
  local okC, allowed = pcall(plate.CanChangeHitTestPoints, plate)
  if not (okC and ns.plain(allowed)) then return end
  settingHit = true
  h.ready = try('Klickfläche setzen', function()
    placeHit(plate, 0, 0)
    plate:SetAllHitTestPoints(h)
  end)
  settingHit = false
end

-- Ohne bewegliche Klickfläche bleibt der Balken stehen, sonst ginge der Klick ins Leere
local function movable(plate)
  local h = hits[plate]
  return h and h.ready and not (InCombatLockdown() and h:IsProtected()) or false
end

-- Platz zum Verschieben ------------------------------------------------------------------------

-- Klicks zählen nur innerhalb der Nameplate. Blizzard baut sie von unten auf, zusätzliche Höhe
-- ist also freier Platz nach oben; zusätzliche Breite verteilt sich auf beide Seiten.

-- Breitere Nameplates zögen Blizzards Balken mit in die Breite: Inhalt auf altem Maß halten
local function fitContent(plate)
  local uf = plate.UnitFrame
  if not (uf and base and room) then return end
  local wide = room.w > base.w + CALL.SIZE_TOLERANCE
  if not wide and not uf.twfFit then return end
  try('Inhalt halten', function()
    uf:ClearAllPoints()
    if wide then
      uf:SetSize(base.w, base.h)
      uf:SetPoint('BOTTOM', plate, 'BOTTOM')
    else
      uf:SetAllPoints(plate)
    end
    uf.twfFit = wide or nil
  end)
end

local function same(a, b)
  return a and b and math.abs(a.w - b.w) <= CALL.SIZE_TOLERANCE and math.abs(a.h - b.h) <= CALL.SIZE_TOLERANCE
end

-- Andere Addons hängen ihre Symbole an die Nameplate (z. B. Questie an die halbe Höhe). Auf der
-- höheren Nameplate säßen sie zu weit oben (B16): auf einen Rahmen im Originalmaß umhängen.
-- Ohne Zusatzplatz ist er genau so groß wie die Nameplate, ein Zurückhängen ist also unnötig.
-- GetPoint ist an Nameplates gesperrt, deshalb merkt sich TWF die Anker beim Setzen. Den ersten
-- Anker eines neuen Symbols sieht es nicht; bei Questie kennt es ihn aus dessen Einstellungen.
local settingForeign = false -- eigener Aufruf

local function moveForeign(child, plate)
  local orig, points = origs[plate], watched[child]
  if not orig or (InCombatLockdown() and child:IsProtected()) then return end
  settingForeign = true
  try('Fremdes Symbol halten', function()
    for point, a in pairs(points) do
      if a.plate == plate and not a.done then
        child:SetPoint(point, orig, a.relPoint, a.x, a.y)
        a.done = true
      end
    end
  end)
  settingForeign = false
end

-- SetPoint(point [, relativeTo [, relativePoint]] [, x, y]) des anderen Addons merken
local function noteAnchor(child, point, rel, relPoint, x, y)
  if type(rel) == 'number' then rel, relPoint, x, y = nil, nil, rel, relPoint
  elseif type(relPoint) == 'number' then relPoint, x, y = nil, relPoint, x end
  local plate = child:GetParent()
  if rel == nil then rel = plate end
  if rel ~= plate then watched[child][point] = nil return end
  watched[child][point] = { plate = plate, relPoint = relPoint or point, x = x or 0, y = y or 0 }
  moveForeign(child, plate)
end

local function questieAnchor(child)
  local profile = child.Icon and child.lastIcon and Questie and Questie.db and Questie.db.profile
  if profile and ns.num(profile.nameplateX) and ns.num(profile.nameplateY) then
    noteAnchor(child, 'LEFT', profile.nameplateX, profile.nameplateY)
  end
end

local function isForeign(plate, child)
  if child == plate.UnitFrame or child == plate.twfPlate or child == hits[plate] or child == origs[plate] then return false end
  if child.IsForbidden and child:IsForbidden() then return false end
  local name = child:GetName()
  return not (name and issecurevariable(_G, name))   -- Blizzards eigene Rahmen nicht anfassen
end

local function watchForeign(plate, ...)
  for i = 1, select('#', ...) do
    local child = select(i, ...)
    if watched[child] then
      moveForeign(child, plate)   -- Addons verwenden ihre Symbole an anderen Nameplates wieder
    elseif isForeign(plate, child) then
      watched[child] = {}
      -- Setzt das Addon sein Symbol neu, im selben Moment nachziehen (sonst flackert es)
      hooksecurefunc(child, 'SetPoint', function(self, ...)
        if not settingForeign then try('Fremden Anker merken', noteAnchor, self, ...) end
      end)
      hooksecurefunc(child, 'ClearAllPoints', function(self) wipe(watched[self]) end)
      questieAnchor(child)
    end
  end
end

local function keepForeign(plate)
  if not (base and room) then return end
  local orig = origs[plate]
  if not orig then
    if same(base, room) then return end
    orig = CreateFrame('Frame', nil, plate)
    orig:SetPoint('BOTTOM', plate, 'BOTTOM')
    origs[plate] = orig
  end
  if orig.w ~= base.w or orig.h ~= base.h then
    orig.w, orig.h = base.w, base.h
    orig:SetSize(base.w, base.h)
  end
  try('Fremde Symbole suchen', function() watchForeign(plate, plate:GetChildren()) end)
end

local function readSize()
  local ok, w, h = pcall(C_NamePlate.GetNamePlateSize)
  if ok and ns.num(w) and ns.num(h) then return { w = w, h = h } end
end

-- Nur außerhalb des Kampfs erlaubt; läuft im TWF-Takt mit und fängt so auch auf, wenn Blizzard
-- die Größe neu setzt (z. B. Größe oder Stil in den Spiel-Optionen geändert).
local function updateRoom()
  if not ready or InCombatLockdown() then return end
  local now = readSize()
  if not now then return end
  if not same(now, room) then base, wanted = now, nil end   -- nicht von uns: neuer Ausgangswert
  local want = { w = base.w, h = base.h }
  if ns.callShiftable() then
    want.w = math.max(base.w, math.min(CALL.MAX_W, base.w + 2 * math.abs(ns.db.callSide)))
    want.h = math.max(base.h, math.min(CALL.MAX_H, base.h + ns.db.callUp + CALL.HEADROOM))
  end
  if same(want, wanted) then return end
  wanted = want
  if not same(want, now) then
    try('Nameplate-Größe setzen', C_NamePlate.SetNamePlateSize, want.w, want.h)
    ns.dbg('CALL', ('Nameplate-Größe %d x %d (Blizzard %d x %d)'):format(want.w, want.h, base.w, base.h))
  end
  room = readSize() or now
  for _, plate in ipairs(C_NamePlate.GetNamePlates(false) or {}) do
    fitContent(plate)
    keepForeign(plate)
  end
end

-- Verschiebung, soweit der Platz gerade reicht
local function offsets()
  if not (base and room and ns.callShiftable()) then return 0, 0 end
  local side = math.max(0, (room.w - base.w) / 2)
  local up = math.max(0, room.h - base.h - CALL.HEADROOM)
  return math.max(-side, math.min(side, ns.db.callSide)), math.min(up, ns.db.callUp)
end

-- Schnittstelle für Nameplates.lua und List.lua ------------------------------------------------

-- Größe (0..1) und Verschiebung einer Nameplate
function ns.callShape(plate)
  local s = shapes[plate]
  if not s then return 0, 0, 0 end
  local x, y = offsets()
  return s.grow, x * s.shift, y * s.shift
end

function ns.isCalled(plate) return enabled() and plate == current() end

-- Deckkraft: der gerufene Gegner voll, die übrigen blass
function ns.callAlpha(plate, normal)
  if not (enabled() and current()) then return normal end
  if plate == current() then return 1 end
  return math.min(normal, CALL.DIM)
end

-- Ist diese Listenzeile gerade gerufen? (goldener Rahmen in der Liste)
function ns.isCalledUnit(unit)
  return enabled() and pinned ~= nil and unit ~= nil and plateOf(unit) == pinned
end

function ns.callEnabled() return enabled() end

local function changed()
  driver:Show()
  ns.updatePlates()          -- Deckkraft sofort, nicht erst im nächsten Takt
end

local function release(why)
  if not pinned then return end
  pinned = nil
  ns.dbg('CALL', 'Zielruf beendet: ' .. why)
  changed()
  ns.refresh()
end

local function pin(plate)
  pinned, pinnedUntil = plate, GetTime() + CALL.HOLD
  shapes[plate] = shapes[plate] or { grow = 0, shift = 0 }
  ns.dbg('CALL', 'Gegner gerufen' .. (movable(plate) and '' or ', Balken bleibt stehen (keine eigene Klickfläche)'))
  changed()
  ns.refresh()
end

-- Klick auf eine Listenzeile; noch einmal dieselbe Zeile = zurück
function ns.callUnit(unit)
  if not enabled() then return end
  local plate = unit and plateOf(unit)
  if not plate then ns.dbg('CALL', 'Gegner hat gerade keine Nameplate') return end
  if plate == pinned then release('Zeile noch einmal geklickt') else pin(plate) end
end

function ns.callHover(row) hoverRow = row end

local function updateHover()
  local e = hoverRow and hoverRow:IsShown() and hoverRow.entry
  local plate = enabled() and e and e.plateUnit and plateOf(e.plateUnit) or nil
  if plate == hovered then return end
  hovered = plate
  if plate then shapes[plate] = shapes[plate] or { grow = 0, shift = 0 } end
  changed()
end

-- Vorschau aus den Einstellungen: das anvisierte Ziel rücken lassen
local saidAt = 0
local function preview()
  if not ns.callShiftable() then return end
  local plate = plateOf('target')
  local ok, hostile = pcall(UnitCanAttack, 'player', 'target')
  if plate and ok and ns.plain(hostile) ~= false then
    pin(plate)
  elseif GetTime() - saidAt > CALL.SAY_GAP then
    saidAt = GetTime()
    ns.say(L.CALL_NO_TARGET, 'CALL')
  end
end

-- Bewegung -------------------------------------------------------------------------------------

local function step(value, goal, amount)
  if value < goal then return math.min(goal, value + amount) end
  return math.max(goal, value - amount)
end

driver:SetScript('OnUpdate', function(self, elapsed)
  local amount = elapsed * CALL.SPEED
  local cur, busy = current(), false
  for plate, s in pairs(shapes) do
    local grow = (enabled() and plate == cur) and 1 or 0
    local shift = (enabled() and plate == pinned and movable(plate)) and 1 or 0
    if s.grow ~= grow or s.shift ~= shift or s.redo then
      s.grow, s.shift, s.redo = step(s.grow, grow, amount), step(s.shift, shift, amount), nil
      ns.replacePlate(plate)
      if hits[plate] and movable(plate) then
        local _, x, y = ns.callShape(plate)
        try('Klickfläche verschieben', placeHit, plate, x, y)
      end
      busy = true
    end
    if s.grow == 0 and s.shift == 0 and plate ~= cur then shapes[plate] = nil end
  end
  if not busy then self:Hide() end
end)

-- Ereignisse -----------------------------------------------------------------------------------

local events = CreateFrame('Frame')
events:SetScript('OnEvent', function(_, event, unit)
  if event == 'NAME_PLATE_UNIT_ADDED' then
    local plate = plateOf(unit)
    if plate then
      fitContent(plate)
      installHit(plate)      -- sofort: im Kampf nur jetzt erlaubt
      C_Timer.After(0, function() keepForeign(plate) end)   -- wenn die anderen Addons fertig sind
    end
  elseif event == 'NAME_PLATE_UNIT_REMOVED' then
    -- Nameplates werden wiederverwendet: sauber zurücklassen
    local plate = plateOf(unit)
    if not plate then return end
    if shapes[plate] then
      shapes[plate] = nil
      ns.replacePlate(plate)
      if hits[plate] and movable(plate) then try('Klickfläche zurücksetzen', placeHit, plate, 0, 0) end
    end
    if plate == hovered then hovered = nil changed() end
    if plate == pinned then release('Nameplate verschwunden') end
  elseif event == 'PLAYER_TARGET_CHANGED' then
    -- Frame-Vergleich, liest nichts Geheimes
    if pinned and plateOf('target') == pinned then release('anvisiert') end
  end
end)

local function onTick()
  updateRoom()
  updateHover()
  if pinned and GetTime() > pinnedUntil then release('Zeit abgelaufen') end
  if not enabled() then release('ausgeschaltet') return end
  -- außerhalb des Kampfs nachholen, was beim Erscheinen nicht ging
  for _, plate in ipairs(C_NamePlate.GetNamePlates(false) or {}) do
    installHit(plate)
    keepForeign(plate)
  end
end

ns.RegisterModule('Zielruf', {
  OnLogin = function()
    if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit and C_NamePlate.GetNamePlateSize) then
      ns.dbg('CALL', 'Nameplate-API fehlt, Zielruf nicht verfügbar')
      return
    end
    events:RegisterEvent('NAME_PLATE_UNIT_ADDED')
    events:RegisterEvent('NAME_PLATE_UNIT_REMOVED')
    events:RegisterEvent('PLAYER_TARGET_CHANGED')
    C_Timer.After(CALL.LOGIN_DELAY, function() ready = true end)
  end,
  OnTick = onTick,
  OnSettingChanged = function(key)
    if key == 'listCall' or key == 'twfNameplates' or key == 'plateOverlap' then
      updateRoom()
      ns.updatePlates()
    elseif key == 'callUp' or key == 'callSide' then
      updateRoom()
      preview()
      if pinned and shapes[pinned] then shapes[pinned].redo = true end
      driver:Show()
    end
  end,
})
