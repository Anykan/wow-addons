--[[
  Nameplates.lua — TWF-Nameplates (Anforderungen J + K).

  Checkbox "TWF-Nameplates" (db.twfNameplates):
    an  – Blizzards Nameplates (Gegner und Spieler) werden unsichtbar (SetAlpha 0).
          Sie bleiben im Spiel aktiv (Daten, Klickfläche). Gegner im Kampf bekommen
          eine TWF-Nameplate: Lebensbalken in Ampelfarbe im Zauberbalken-Stil,
          Name darüber, Leben in % rechts im Balken, eigene Aggro in % links
          (Anforderung P; ein/aus und Textfarbe pro Zustand). Dein Ziel bekommt zusätzlich Blizzards
          eigene Zauberleiste.
          Farbe, Deckkraft, blinkender Rahmen und "Balken zeigen" kommen pro Zustand
          aus der Tabelle im Reiter Nameplates (PlateStates.lua, Anforderung V).
          Zustände mit "Balken zeigen" aus (Standard: außerhalb des Kampfs) zeigen nur
          den Namen in der Farbe des Spiels (rot feindlich, gelb passiv; Anforderung N).
          Blizzards eigener Namenstext der Nameplate ist grau und wird nicht verwendet.
          Schlachtzugsymbole bleiben sichtbar (Bug B1).
    aus – alles im Blizzard-Original, TWF-Nameplates ausgeblendet.

  Erkenntnisse aus TESTS-MACHBARKEIT.md:
  - Blizzard setzt die Deckkraft beim Kampfbeginn zurück → Hook auf SetAlpha (T5i).
  - Leben ist geheim, lässt sich aber direkt an Balken/Text geben (T4, T4b).
  - Eigene Zauberleiste unmöglich (Zauberdaten geheim) → Blizzards CastBarsContainer
    mit SetIgnoreParentAlpha(true) sichtbar lassen (T5i).
  - Klicks gehen an Blizzards Klickfläche; unsere Elemente nehmen keine Maus an
    und liegen genau auf Blizzards Lebensleiste (T2).
  - Gegnernamen sind in Instanzen geheim → nur anzeigen, nie vergleichen.
]]

local _, ns = ...
local C = ns.Config
local N = C.NAMEPLATES
local LV = N.LVL
local CALL = C.CALL

local fallbackWarned = false   -- Debug-Hinweis "Lebensleiste nicht gefunden" nur einmal
local threatSecretSeen = false -- Debug-Hinweis "Aggro-% geheim" nur einmal
local threatFailWarned = false -- Debug-Hinweis "Aggro-% nicht anzeigbar" nur einmal
local foreignSeen = false      -- Debug-Hinweis "fremder Mob" nur einmal
local leadSeen = false         -- Debug-Hinweis "Vorsprung angezeigt" nur einmal

local function active()
  return ns.db and ns.db.twfNameplates
end

local function unitOf(nameplate)
  return nameplate.namePlateUnitToken or (nameplate.UnitFrame and nameplate.UnitFrame.unit)
end

-- Blizzard-Teil ------------------------------------------------------------------------------

-- Blizzards Nameplate unsichtbar machen (nur bei Gegnern). Der Hook hält sie unsichtbar,
-- wenn Blizzard die Deckkraft später zurücksetzt – aber nur, solange der Frame gerade
-- einen Gegner zeigt (twfEnemy): Blizzard benutzt dieselben Frames wieder, auch für
-- freundliche Einheiten, und die sollen im Original sichtbar bleiben (Bug B10).
local function hideBlizzard(uf)
  if uf.IsForbidden and uf:IsForbidden() then return end
  if not uf.twfHooked then
    uf.twfHooked = true
    hooksecurefunc(uf, 'SetAlpha', function(self, a)
      if active() and self.twfEnemy and a ~= 0 then self:SetAlpha(0) end
    end)
  end
  uf.twfEnemy = true
  uf:SetAlpha(0)
end

local function showBlizzard(uf)
  if uf.IsForbidden and uf:IsForbidden() then return end
  uf.twfEnemy = false
  uf:SetAlpha(1)
end

-- Blizzards Zauberleiste sichtbar lassen, obwohl ihre Nameplate unsichtbar ist
local function setCastbar(uf, on)
  local cb = uf and uf.CastBarsContainer
  if cb and cb.SetIgnoreParentAlpha then pcall(cb.SetIgnoreParentAlpha, cb, on) end
end

-- Gleicher Trick für weitere Blizzard-Teile der Nameplate (Feldnamen getestet 2026-10-13):
-- Sie bleiben sichtbar, obwohl ihre Nameplate unsichtbar ist. Blizzard zeichnet sie selbst,
-- also stimmen Aussehen und Farben mit dem Original, und TWF liest nichts Geheimes.
local function keepVisible(region, on)
  if region and region.SetIgnoreParentAlpha then pcall(region.SetIgnoreParentAlpha, region, on) end
end

-- Debuffleiste (I23): Blizzards AurasFrame (Listen für Buffs, Debuffs, Kontrolleffekte;
-- getestet 2026-11-06) bleibt an TWF-Balken sichtbar. Blizzard zeigt darin nur die eigenen
-- Effekte (allein, Gruppe und Instanz getestet 2026-11-06), daher nur Aus/An.
local auraModeSeen               -- Debug-Hinweis pro Modus nur einmal
local DB = C.DEBUFF_BAR

-- Debuffleiste linksbündig am Balken (Nutzer 2026-11-08): unter dem Balken oder über dem Namen.
-- Abstände in der Skalierung der Leiste (Versatz wird mit ihrer Größe multipliziert).
local function anchorDebuffs(region, p, below, scale)
  if below then
    region:SetPoint('TOPLEFT', p, 'BOTTOMLEFT', 0, -(DB.GAP + DB.BELOW_Y) / scale)
  else
    local nameH = (p.name:GetStringHeight() or 0) + N.NAME_Y
    region:SetPoint('BOTTOMLEFT', p, 'TOPLEFT', 0, (nameH + DB.GAP) / scale)
  end
end

-- Position und Größe der Debuffleiste (I25). Blizzard setzt beides nach dem Kampf zurück
-- (Test 2026-11-08), deshalb in jedem Takt neu. Bei "Über" und 100 % bleibt Blizzards Leiste
-- unberührt; hat TWF sie einmal angefasst (twfTouched), setzt es sie selbst über den Namen
-- (linksbündig, anchorDebuffs).
local function placeDebuffs(uf, p, on)
  local d = uf and uf.AurasFrame and uf.AurasFrame.DebuffListFrame
  if not d then return end
  local db = ns.db
  local scale = on and db.plateDebuffScale or 1
  local below = on and db.plateDebuffPos == 'below'
  if not (below or scale ~= 1 or d.twfTouched) then return end
  local ok, err = pcall(function()
    d:SetScale(scale)
    d:ClearAllPoints()
    anchorDebuffs(d, p, below, scale)
  end)
  if not ok and not d.twfWarned then
    d.twfWarned = true
    ns.dbg('NAMEPLATES', 'Debuffleiste lässt sich nicht verschieben: ' .. tostring(err))
  end
  -- wieder Standard (aus bzw. "Über" + 100 %): ab jetzt Blizzard überlassen
  d.twfTouched = (below or scale ~= 1) or nil
end

local function setAuras(uf, on, p)
  if on and auraModeSeen ~= ns.db.plateDebuffs then
    auraModeSeen = ns.db.plateDebuffs
    ns.dbg('NAMEPLATES', 'Debuffleiste ' .. auraModeSeen .. (uf.AurasFrame and '' or ': AurasFrame fehlt'))
  end
  keepVisible(uf and uf.AurasFrame, on)
  if p then placeDebuffs(uf, p, on) end
end

local function aurasWanted()
  return ns.db.plateDebuffs ~= 'off'
end

-- Schlachtzugsymbol (Totenkopf, Stern …): im TWF-Modus immer sichtbar lassen (Bug B1)
local function setRaidIcon(uf, on)
  keepVisible(uf and uf.RaidTargetFrame, on)
end

-- Blizzards Schlachtzugsymbol an die TWF-Anzeige setzen: über dem Namen, solange nur der
-- Name zu sehen ist, sonst links vor dem Balken. Die ursprünglichen Anker werden einmal
-- gemerkt, damit das Symbol im Blizzard-Modus wieder an seine alte Stelle kommt.
-- Alles in pcall: Es ist Blizzards Element, und gelesene Anker können geheim sein.
local function placeRaidIcon(uf, p, nameOnly)
  local r = uf and uf.RaidTargetFrame
  if not r then return end
  if not r.twfOrig then
    r.twfOrig = {}
    pcall(function()
      for i = 1, r:GetNumPoints() do r.twfOrig[i] = { r:GetPoint(i) } end
    end)
  end
  pcall(function()
    r:ClearAllPoints()
    if nameOnly then
      r:SetPoint('BOTTOM', p.name, 'TOP', 0, N.RAID_ICON_Y)
    else
      r:SetPoint('RIGHT', p, 'LEFT', -N.RAID_ICON_GAP, 0)
    end
  end)
end

local function restoreRaidIcon(uf)
  local r = uf and uf.RaidTargetFrame
  if not (r and r.twfOrig and #r.twfOrig > 0) then return end
  pcall(function()
    r:ClearAllPoints()
    for _, point in ipairs(r.twfOrig) do r:SetPoint(unpack(point)) end
  end)
end


-- TWF-Nameplate ------------------------------------------------------------------------------

-- Pro Blizzard-Nameplate einmal anlegen; das Spiel verwendet Nameplates wieder.
-- Aufbau eines TWF-Balkens (auch für die Vorschau im Einstellungsfenster, Anforderung AE)
local function createPlate(parent)
  local p = CreateFrame('Frame', nil, parent)   -- nimmt keine Maus an → Klick geht an Blizzard

  -- Balken im Stil von Blizzards Zauberbalken (gemeinsam mit der Liste, Utils.lua)
  local bar = ns.makeCastBar(p)
  bar:SetAllPoints()
  p.bar = bar

  -- Prozent im Balken, über dem Rahmen (eigene Unterebene, Lehre aus dem Threat-Balken)
  p.pct = bar:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  p.pct:SetDrawLayer('OVERLAY', N.PCT_LAYER)
  p.pct:SetPoint('RIGHT', bar, 'RIGHT', N.PCT_X, 0)

  -- Eigene Aggro in Prozent, links im Balken (Anforderung P)
  p.threat = bar:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  p.threat:SetDrawLayer('OVERLAY', N.PCT_LAYER)
  p.threat:SetPoint('LEFT', bar, 'LEFT', N.THREAT_PCT_X, 0)

  -- Blinkender Rahmen; ob und in welcher Farbe, steht pro Zustand in der Tabelle (Anforderung V)
  p.alarm = ns.createGlow(bar, N.BLINK)

  -- Name über dem Balken
  p.name = p:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  p.name:SetPoint('BOTTOM', p, 'TOP', 0, N.NAME_Y)

  -- Mob-Stufe im Kästchen rechts am Balken (I56). Kind des Balkens: verschwindet mit ihm
  -- (Nur-Name-Zustand) und übernimmt seine Deckkraft.
  local lv = CreateFrame('Frame', nil, bar)
  lv:SetPoint('TOPLEFT', bar, 'TOPRIGHT', LV.GAP, LV.PAD_Y)
  lv:SetPoint('BOTTOMLEFT', bar, 'BOTTOMRIGHT', LV.GAP, -LV.PAD_Y)
  lv:SetWidth(LV.W)
  lv.border = lv:CreateTexture(nil, 'BACKGROUND')
  lv.border:SetAllPoints()
  lv.bg = lv:CreateTexture(nil, 'BORDER')
  lv.bg:SetPoint('TOPLEFT', LV.EDGE, -LV.EDGE)
  lv.bg:SetPoint('BOTTOMRIGHT', -LV.EDGE, LV.EDGE)
  lv.bg:SetColorTexture(unpack(LV.BG))
  lv.text = lv:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  lv.text:SetPoint('CENTER', 0, 0)
  lv:Hide()
  p.lvl = lv
  return p
end

-- Stufenfarbe wie in Blizzards Zielrahmen (B14): das Spiel nennt die Schwierigkeit des Gegners.
-- Nicht lesbar oder ohne Einheit (Vorschau): aus der Stufe berechnen.
local function levelColor(level, unit)
  local byDifficulty = GetDifficultyColor or (DifficultyUtil and DifficultyUtil.GetDifficultyColor)
  if unit and byDifficulty and C_PlayerInfo and C_PlayerInfo.GetContentDifficultyCreatureForPlayer then
    local ok, difficulty = pcall(C_PlayerInfo.GetContentDifficultyCreatureForPlayer, unit)
    if ok and ns.num(difficulty) then
      local c = byDifficulty(difficulty)
      if c then return c end
    end
  end
  return GetCreatureDifficultyColor and GetCreatureDifficultyColor(level)
end

-- Kästchen füllen: Text, Textfarbe, Rahmenfarbe (Spiel und Vorschau, dort ohne unit)
local function paintLevel(p, level, class, unit)
  local lv = p.lvl
  if level == nil or level < 0 or class == 'worldboss' then
    lv.text:SetText(LV.BOSS_TEXT)
    lv.text:SetTextColor(unpack(LV.BOSS_COLOR))
  else
    lv.text:SetFormattedText(LV.FORMAT, level)
    local c = levelColor(level, unit)
    if c then lv.text:SetTextColor(c.r, c.g, c.b) else lv.text:SetTextColor(unpack(C.WHITE)) end
  end
  local b = LV.BORDER
  if class == 'elite' or class == 'worldboss' then b = LV.ELITE
  elseif class == 'rare' or class == 'rareelite' then b = LV.RARE end
  lv.border:SetColorTexture(b[1], b[2], b[3], 1)
  lv:Show()
end

-- Stufe und Einstufung lesen (auch im Dungeon lesbar, getestet 2026-12-04). Sollten sie
-- doch einmal geheim sein: Zahl nur weiterreichen, weiß, normaler Rahmen.
local function fillLevel(p, unit)
  if not ns.db.plateLevel then p.lvl:Hide() return end
  local okL, level = pcall(UnitLevel, unit)
  if not okL then p.lvl:Hide() return end
  local okC, class = pcall(UnitClassification, unit)
  local plainLevel = okL and ns.plain(level) or nil
  local plainClass = okC and ns.plain(class) or nil
  if level ~= nil and plainLevel == nil then
    if pcall(p.lvl.text.SetFormattedText, p.lvl.text, LV.FORMAT, level) then
      p.lvl.text:SetTextColor(unpack(C.WHITE))
      p.lvl.border:SetColorTexture(LV.BORDER[1], LV.BORDER[2], LV.BORDER[3], 1)
      p.lvl:Show()
    else
      p.lvl:Hide()
    end
    return
  end
  paintLevel(p, plainLevel, plainClass, unit)
end

local function getPlate(nameplate)
  local p = nameplate.twfPlate
  if p then return p end
  p = createPlate(nameplate)
  p:SetFrameLevel(nameplate:GetFrameLevel() + N.LEVEL)
  nameplate.twfPlate = p
  return p
end

-- Auf Blizzards Lebensleiste legen (Klickfläche + Zauberleiste sitzt darunter)
-- Der gerufene Gegner (Zielruf.lua) ist größer, verschoben und liegt vorn. Größer wird der Balken
-- über versetzte Ecken; SetScale vergrößert nur Schrift und Rahmen.
local function place(p, nameplate, uf)
  p:ClearAllPoints()
  local hb = uf and (uf.healthBar or uf.HealthBar)
  local grow, x, y = ns.callShape(nameplate)
  local called = grow > 0 or x ~= 0 or y ~= 0
  if called or p.twfCalled then
    p.twfCalled = called
    p:SetScale(1 + CALL.GROW_TEXT * grow)
    -- Nur der eigene Balken: Blizzards Nameplates umzusortieren ist im Kampf gesperrt
    if called and not p.twfStrata then
      local ok, strata = pcall(p.GetFrameStrata, p)
      p.twfStrata = ok and ns.plain(strata) or CALL.STRATA_NORMAL
    end
    p:SetFrameStrata(called and CALL.STRATA or p.twfStrata)
  end
  if hb and called then
    local s = 1 + CALL.GROW_TEXT * grow
    p:SetPoint('TOPLEFT', hb, 'TOPLEFT', (x - CALL.GROW_X * grow) / s, (y + CALL.GROW_Y * grow) / s)
    p:SetPoint('BOTTOMRIGHT', hb, 'BOTTOMRIGHT', (x + CALL.GROW_X * grow) / s, (y - CALL.GROW_Y * grow) / s)
  elseif hb then
    p:SetAllPoints(hb)
  else
    p:SetPoint('CENTER', nameplate, 'CENTER')
    p:SetSize(N.WIDTH, N.HEIGHT)
    if not fallbackWarned then
      fallbackWarned = true
      ns.dbg('NAMEPLATES', 'Blizzards Lebensleiste nicht gefunden, nutze Rückfallgröße')
    end
  end
end

-- Balkenfarbe (Anforderung V): Zauberbalken-Füllung entsättigt und in der Farbe des
-- Zustands getönt, damit jede Farbe frei wählbar ist.
local function setColor(p, color)
  ns.tintCastBar(p.bar, color)
end

-- Werte setzen. Leben und Name können geheim sein: nur weiterreichen, nie auswerten.
local function fill(p, unit, cfg)
  pcall(function()
    p.bar:SetMinMaxValues(0, UnitHealthMax(unit))
    p.bar:SetValue(UnitHealth(unit))
  end)
  local okP
  if ns.db.healthPct then
    okP = UnitHealthPercent and CurveConstants and CurveConstants.ScaleTo100
      and pcall(function()
        p.pct:SetFormattedText(N.PCT_FORMAT, UnitHealthPercent(unit, true, CurveConstants.ScaleTo100))
      end)
  else
    -- Restleben als Zahl (Anforderung AA): geheim, aber anzeigbar (Test 2026-10-17)
    okP = pcall(function() p.pct:SetFormattedText(N.HEALTH_NUM_FORMAT, UnitHealth(unit)) end)
  end
  local hc = cfg.healthColor or C.WHITE
  p.pct:SetTextColor(hc[1], hc[2], hc[3])
  p.pct:SetShown(okP and true or false)
end

-- Eigene Aggro in % (Anforderung P), ein/aus und Textfarbe pro Zustand (V). Über nameplateN
-- ist der Wert geheim, aber live (auch bei nicht anvisierten Mobs, getestet 2026-10-17): nur an
-- den Text weiterreichen, nie vergleichen. nil = nicht auf der Bedrohungsliste.
local function fillThreat(p, unit, cfg)
  if not cfg.threat then p.threat:Hide() return end
  p.threat:SetTextColor(cfg.threatColor[1], cfg.threatColor[2], cfg.threatColor[3])
  local ok, _, _, pct = pcall(UnitDetailedThreatSituation, 'player', unit)
  local secret = ok and ns.IsSecret(pct)
  if not ok or (not secret and pct == nil) then p.threat:Hide() return end
  if secret and not threatSecretSeen then
    threatSecretSeen = true
    ns.dbg('NAMEPLATES', 'Aggro-% ist geheim, wird nur an den Text weitergereicht')
  end
  -- Tank-Modus mit "Vorsprung statt Aggro-%": Vorsprung vor Platz 2 (Anforderung Z)
  local lead = ns.db.plateLead and ns.leadValue(unit)
  if lead and not leadSeen then
    leadSeen = true
    ns.dbg('NAMEPLATES', 'Vorsprung statt Aggro-% angezeigt')
  end
  local okF, err = pcall(p.threat.SetFormattedText, p.threat, N.THREAT_PCT_FORMAT, lead or pct)
  if not okF and not threatFailWarned then
    threatFailWarned = true
    ns.dbg('NAMEPLATES', 'Aggro-% lässt sich nicht anzeigen: ' .. tostring(err))
  end
  p.threat:SetShown(okF)
end

-- Position des Namens: über dem Balken, oder (wenn nur der Name zu sehen ist) an der
-- Stelle des Balkens, damit er nicht höher schwebt als der Name aus der Ferne.
local function placeName(p, nameOnly)
  p.name:ClearAllPoints()
  if nameOnly then
    p.name:SetPoint('CENTER', p, 'CENTER', 0, N.NAME_ONLY_Y)
  else
    p.name:SetPoint('BOTTOM', p, 'TOP', 0, N.NAME_Y)
  end
end

-- Name setzen (kann geheim sein: nur weiterreichen). reactionColor = true färbt ihn so,
-- wie das Spiel den Gegner einfärbt (rot feindlich, gelb passiv), sonst weiß.
local function fillName(p, unit, reactionColor)
  if not pcall(function() p.name:SetText(UnitName(unit)) end) then p.name:SetText('') end
  local colored = reactionColor and pcall(function()
    p.name:SetTextColor(UnitSelectionColor(unit))
  end)
  if not colored then p.name:SetTextColor(unpack(C.WHITE)) end
end

-- Vorschau im Einstellungsfenster (Anforderung AE) --------------------------------------------
-- Gleicher Balken, gleiche Zeichenschritte wie im Spiel, nur mit Beispielwerten statt Einheit.
function ns.createPreviewPlate(parent)
  local p = createPlate(parent)
  p:SetSize(N.WIDTH, N.HEIGHT)
  -- Beispiel-Debuffs (I25): zeigen Position und Größe der Debuffleiste live
  local n = #DB.PREVIEW_ICONS
  p.debuffs = CreateFrame('Frame', nil, p)
  p.debuffs:SetSize(n * DB.PREVIEW_SIZE + (n - 1) * DB.PREVIEW_SPACING, DB.PREVIEW_SIZE)
  for i, file in ipairs(DB.PREVIEW_ICONS) do
    local t = p.debuffs:CreateTexture(nil, 'ARTWORK')
    t:SetSize(DB.PREVIEW_SIZE, DB.PREVIEW_SIZE)
    t:SetPoint('LEFT', (i - 1) * (DB.PREVIEW_SIZE + DB.PREVIEW_SPACING), 0)
    t:SetTexture(file)
    t:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  end
  return p
end

-- Vorschau-Debuffs: an, wenn die Debuffleiste an ist und der Balken gezeigt wird
local function paintPreviewDebuffs(p, barShown)
  local db = ns.db
  local on = barShown and db.plateDebuffs == 'on'
  p.debuffs:SetShown(on)
  if not on then return end
  local scale = db.plateDebuffScale or 1
  p.debuffs:SetScale(scale)
  p.debuffs:ClearAllPoints()
  anchorDebuffs(p.debuffs, p, db.plateDebuffPos == 'below', scale)
end

-- Platz, den die Vorschau-Debuffs über bzw. unter dem Balken brauchen (Settings.lua)
function ns.previewDebuffRoom()
  local db = ns.db
  if db.plateDebuffs ~= 'on' then return 0, 0 end
  local h = (DB.PREVIEW_SIZE + DB.GAP) * (db.plateDebuffScale or 1)
  if db.plateDebuffPos == 'below' then return 0, h + DB.BELOW_Y end
  return h, 0
end

function ns.paintPreviewPlate(p, cfg, stateKey)
  local PV = C.PLATE_TABLE.PREVIEW
  p.name:SetText(ns.L.PREVIEW_NAME)
  if not cfg.show then
    p.bar:Hide()
    p:SetAlpha(1)
    placeName(p, true)
    p.name:SetTextColor(unpack(PV.NAME_COLOR))
    paintPreviewDebuffs(p, false)
    return
  end
  p.bar:Show()
  p:SetAlpha(cfg.alpha)
  ns.setGlowColor(p.alarm, cfg.frame)
  ns.setGlow(p.alarm, cfg.blink)
  setColor(p, cfg.color)
  p.bar:SetMinMaxValues(0, 100)
  p.bar:SetValue(PV.HEALTH)
  if ns.db.healthPct then
    p.pct:SetFormattedText(N.PCT_FORMAT, PV.HEALTH)
  else
    p.pct:SetFormattedText(N.HEALTH_NUM_FORMAT, PV.HEALTH_NUM)
  end
  local hc = cfg.healthColor or C.WHITE
  p.pct:SetTextColor(hc[1], hc[2], hc[3])
  p.pct:Show()
  if ns.db.plateLevel then paintLevel(p, PV.LEVEL, PV.LEVEL_CLASS) else p.lvl:Hide() end
  if cfg.threat then
    local v = PV.THREAT[stateKey] or 0
    if ns.db.plateLead and ns.db.role == 'tank' and stateKey == 'green' then v = PV.LEAD end
    p.threat:SetFormattedText(N.THREAT_PCT_FORMAT, v)
    p.threat:SetTextColor(cfg.threatColor[1], cfg.threatColor[2], cfg.threatColor[3])
    p.threat:Show()
  else
    p.threat:Hide()
  end
  placeName(p, false)
  p.name:SetTextColor(unpack(PV.NAME_COLOR))
  p.name:Show()
  paintPreviewDebuffs(p, true)
end

local function hidePlate(nameplate)
  if nameplate.twfPlate then nameplate.twfPlate:Hide() end
  setCastbar(nameplate.UnitFrame, false)
  setAuras(nameplate.UnitFrame, false, nameplate.twfPlate)
end

-- Liegt die Nameplate hinter einer Wand? Blizzard dunkelt verdeckte Nameplates ab; die
-- Deckkraft ist lesbar (getestet 2026-10-13). Ist sie einmal geheim, gilt "nicht verdeckt".
function ns.isOccluded(nameplate)
  local ok, alpha = pcall(nameplate.GetAlpha, nameplate)
  alpha = ok and ns.plain(alpha) or nil
  return alpha ~= nil and alpha < N.OCCLUDED_ALPHA
end

-- Deckkraft eines TWF-Balkens: Ziel immer mit dem Ziel-Wert (auch hinter Wänden), hinter
-- Wänden der Wand-Wert (beide Regler unter "Allgemein"), sonst die Deckkraft des Zustands (V).
local function barAlpha(nameplate, isTarget, cfg)
  local db = ns.db
  if isTarget then return db.alphaTarget end
  if ns.isOccluded(nameplate) then return db.alphaOccluded end
  return cfg.alpha
end

-- Zustand der Nameplate (Schlüssel in C.PLATE_STATES)
local function stateOf(unit)
  if ns.engaged(unit) and ns.isForeign(unit) then
    if not foreignSeen then
      foreignSeen = true
      ns.dbg('NAMEPLATES', 'Fremder Mob erkannt (andere Gruppe)')
    end
    return 'foreign'       -- gehört einer anderen Gruppe (Anforderung U)
  end
  if ns.engaged(unit) then
    local c, pullFromTank = ns.unitColor(unit)
    if c == 'yellow' and pullFromTank then return 'pull' end  -- du ziehst dem anderen Tank ab (T)
    return c or 'blue'     -- blau: kämpft, aber nicht mit dir
  end
  return 'grey'            -- außerhalb des Kampfs
end

-- Eine Nameplate aktualisieren
local function update(nameplate, targetPlate)
  local unit = unitOf(nameplate)
  local uf = nameplate.UnitFrame
  if not unit or not uf then return end
  if not active() then return end

  local okH, hostile = pcall(UnitCanAttack, 'player', unit)
  if not (okH and hostile) then
    -- Spieler und freundliche Einheiten: Blizzards Original bleibt sichtbar, keine
    -- TWF-Nameplate (Bug B10, Nutzer 2026-11-20). Nur beim Wechsel einmal zurückstellen,
    -- sonst bliebe Blizzards eigenes Abblenden wirkungslos.
    if uf.twfEnemy ~= false then
      showBlizzard(uf)
      setCastbar(uf, false)
      setAuras(uf, false)
    end
    hidePlate(nameplate)
    setRaidIcon(uf, false)
    restoreRaidIcon(uf)
    return
  end
  hideBlizzard(uf)
  setRaidIcon(uf, true)

  -- Ziel per Frame-Vergleich erkennen: liest keinen geheimen Wert
  local isTarget = (nameplate == targetPlate)
  local cfg = ns.plateState(stateOf(unit))

  local p = getPlate(nameplate)
  place(p, nameplate, uf)
  -- "Balken zeigen" aus (Standard bei "Außer Kampf", Anforderung N/V): nur der Name.
  -- Dein Ziel und der gerufene Gegner (Zielruf) bekommen immer einen Balken.
  if not (cfg.show or isTarget or ns.isCalled(nameplate)) then
    -- Gleiche Schrift und Stelle wie bei der vollen TWF-Nameplate, Farbe wie im Spiel.
    p.bar:Hide()
    p:SetAlpha(ns.callAlpha(nameplate, 1))
    p:SetIgnoreParentAlpha(N.NAME_ONLY_FULL_ALPHA)
    placeName(p, true)
    fillName(p, unit, true)
    -- Hinter Wänden wird nur dieser Name ausgeblendet (Anforderung O). Das
    -- Schlachtzugsymbol bleibt sichtbar und behält seinen Platz über dem Namen.
    p.name:SetShown(not ns.isOccluded(nameplate))
    p:Show()
    setCastbar(uf, false)
    setAuras(uf, false, p)
    placeRaidIcon(uf, p, true)
    return
  end
  p.bar:Show()
  -- Deckkraft setzt TWF selbst, Blizzards Abdunkeln zählt nicht
  p:SetIgnoreParentAlpha(true)
  p:SetAlpha(ns.callAlpha(nameplate, barAlpha(nameplate, isTarget, cfg)))
  ns.setGlowColor(p.alarm, cfg.frame)
  ns.setGlow(p.alarm, cfg.blink)
  setColor(p, cfg.color)
  fill(p, unit, cfg)
  fillThreat(p, unit, cfg)
  fillLevel(p, unit)
  placeName(p, false)
  -- Auch mit Balken (z. B. nach dem Anvisieren) behält der Name die Farbe des Spiels (B13)
  fillName(p, unit, true)
  p.name:Show()
  p:Show()
  -- Zauberleiste am Ziel immer, an allen anderen Gegnern mit Balken nur auf Wunsch (I57)
  setCastbar(uf, isTarget or ns.db.castbarAll)
  setAuras(uf, aurasWanted(), p)
  placeRaidIcon(uf, p, false)
end

local function currentTargetPlate()
  local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, 'target')
  return ok and plate or nil
end

local lastForbidden = 0         -- für die Debug-Meldung zu gesperrten Nameplates

local function updateAll()
  if not active() then return end
  local targetPlate = currentTargetPlate()
  local plates = C_NamePlate.GetNamePlates(false) or {}
  for _, nameplate in ipairs(plates) do
    update(nameplate, targetPlate)
  end
  -- Gesperrte ("forbidden") Nameplates kann TWF nicht ausblenden. Nur bei Änderung melden.
  local ok, all = pcall(C_NamePlate.GetNamePlates, true)
  local forbidden = (ok and all) and (#all - #plates) or 0
  if forbidden ~= lastForbidden then
    lastForbidden = forbidden
    ns.dbg('NAMEPLATES', 'Gesperrte Nameplates (nicht ausblendbar): ' .. forbidden)
  end
end

ns.updatePlates = updateAll

-- Nur Lage und Größe neu setzen (Bewegung beim Zielruf, jedes Bild)
function ns.replacePlate(nameplate)
  if nameplate.twfPlate then place(nameplate.twfPlate, nameplate, nameplate.UnitFrame) end
end

-- Modus aus: alles zurück auf Blizzard-Original
local function restoreAll()
  for _, nameplate in ipairs(C_NamePlate.GetNamePlates(false) or {}) do
    hidePlate(nameplate)
    local uf = nameplate.UnitFrame
    if uf then
      setRaidIcon(uf, false)
      restoreRaidIcon(uf)
      showBlizzard(uf)
    end
  end
end

-- Ereignisse --------------------------------------------------------------------------------

local events = CreateFrame('Frame')
events:SetScript('OnEvent', function(_, event, unit)
  if not active() then return end
  if event == 'NAME_PLATE_UNIT_ADDED' then
    -- Einen Moment warten: Blizzard richtet die Nameplate erst nach diesem Ereignis
    -- fertig ein (gleiches Vorgehen wie MiniMarkers). Sonst greift TWF zu früh zu.
    C_Timer.After(N.ADD_DELAY, function()
      if not active() then return end
      local ok, nameplate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
      if ok and nameplate then update(nameplate, currentTargetPlate()) end
    end)
  elseif event == 'NAME_PLATE_UNIT_REMOVED' then
    local ok, nameplate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
    if ok and nameplate then
      -- Nameplates werden wiederverwendet: sauber zurücklassen
      hidePlate(nameplate)
      setRaidIcon(nameplate.UnitFrame, false)
      restoreRaidIcon(nameplate.UnitFrame)
    end
  elseif event == 'PLAYER_ENTERING_WORLD' then
    -- Nach Login/Ladebildschirm alles noch einmal prüfen, wenn Blizzard fertig ist
    C_Timer.After(N.WORLD_DELAY, function()
      ns.dbg('NAMEPLATES', 'Neuprüfung nach Betreten der Welt')
      updateAll()
    end)
  elseif event == 'PLAYER_TARGET_CHANGED' then
    ns.dbg('NAMEPLATES', 'Zielwechsel: ' .. (currentTargetPlate() and 'Ziel hat eine Nameplate' or 'Ziel ohne Nameplate'))
    updateAll()
  end
end)

local function onLogin()
  if not (C_NamePlate and C_NamePlate.GetNamePlates and C_NamePlate.GetNamePlateForUnit) then
    ns.dbg('NAMEPLATES', 'Nameplate-API fehlt, TWF-Nameplates nicht verfügbar')
    return
  end
  events:RegisterEvent('NAME_PLATE_UNIT_ADDED')
  events:RegisterEvent('NAME_PLATE_UNIT_REMOVED')
  events:RegisterEvent('PLAYER_TARGET_CHANGED')
  events:RegisterEvent('PLAYER_ENTERING_WORLD')
  ns.dbg('NAMEPLATES', 'TWF-Nameplates ' .. (active() and 'an' or 'aus'))
  updateAll()
end

local function onSettingChanged(key)
  if key == 'plateLead' or key == 'healthPct' or key == 'plateLevel' or key == 'castbarAll' then
    ns.dbg('NAMEPLATES', key .. ' ' .. (ns.db[key] and 'an' or 'aus'))
    if active() then updateAll() end
    return
  end
  if key == 'plateDebuffs' or key == 'plateDebuffPos' or key == 'plateDebuffScale' then
    if active() then updateAll() end
    return
  end
  if key == 'alphaTarget' or key == 'alphaOccluded' then
    ns.dbg('NAMEPLATES', 'Deckkraft ' .. key .. ' = ' .. ns.db[key])
    if active() then updateAll() end
    return
  end
  -- Tabelle im Reiter Nameplates oder Rolle geändert (Anforderung V)
  if key == 'plates' or key == 'plateShared' or key == 'role' then
    if active() then updateAll() end
    return
  end
  if key ~= 'twfNameplates' then return end
  ns.dbg('NAMEPLATES', 'Modus gewechselt: ' .. (active() and 'TWF-Nameplates' or 'Blizzard-Original'))
  if active() then updateAll() else restoreAll() end
end

ns.RegisterModule('Nameplates', {
  OnLogin = onLogin,
  OnTick = updateAll,
  OnSettingChanged = onSettingChanged,
})
