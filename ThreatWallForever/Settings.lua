--[[
  Settings.lua — das Einstellungsfenster (Anforderung F) und die Seite unter
  Optionen → AddOns.

  Das Fenster baut sich automatisch aus Config.OPTIONS auf (je Reiter eine Liste:
  general, nameplates, view). Eine neue Option ist also nur eine neue Zeile dort
  (plus Texte in Locales). Jede Änderung wirkt sofort.
]]

local _, ns = ...
local C = ns.Config
local L = ns.L
local S = C.SETTINGS
local D = C.DIALOG
local T = C.TEXTURE
local W = C.WINDOW

local win
local updaters = {}     -- pro Option eine Funktion, die die Anzeige an den aktuellen Wert anpasst

local function updateAll()
  for _, fn in ipairs(updaters) do fn() end
end

-- Werte lesen/schreiben: gespeicherte Einstellung (key) oder Laufzeit-Zustand (state)
local function getValue(opt)
  if opt.state then return ns.state[opt.state] end
  -- cvarChoice: ein Auswahlwert ist eine Spiel-Variable (z. B. Gestapelt = Namensplaketten stapeln);
  -- ist sie im Spiel an, zeigt die Auswahl diesen Wert, egal was gespeichert ist
  local cc = opt.cvarChoice
  if cc then
    if ns.cvarOn(cc.cvar) then return cc.value end
    local v = ns.db[opt.key]
    for _, c in ipairs(opt.choices) do
      if c == v and c ~= cc.value then return v end
    end
    return opt.choices[1]
  end
  return ns.db[opt.key]
end

local function setValue(opt, v)
  local cc = opt.cvarChoice
  if cc then
    local want = (v == cc.value)
    if ns.cvarOn(cc.cvar) ~= want then
      -- Spiel-Variable: im Kampf nicht umstellen
      if InCombatLockdown() then ns.say(L.HINT_IN_COMBAT, 'GAME_OPTIONS') return end
      ns.setCvarOn(cc.cvar, want)
    end
    -- weitere Spiel-Variablen mitsetzen (cc.extra); vorherige Werte merken und beim Abwählen zurück
    if cc.extra and not InCombatLockdown() then
      local db = ns.db
      if want then
        if not db[cc.saveKey] then
          db[cc.saveKey] = {}
          for name in pairs(cc.extra) do db[cc.saveKey][name] = GetCVar(name) end
        end
        for name, value in pairs(cc.extra) do
          if type(value) == 'string' then value = db[value] end   -- Wert aus den Einstellungen
          SetCVar(name, value)
        end
      elseif db[cc.saveKey] then
        for name, value in pairs(db[cc.saveKey]) do SetCVar(name, value) end
        db[cc.saveKey] = nil
      end
    end
  end
  if opt.state then ns.state[opt.state] = v else ns.db[opt.key] = v end
end

-- Nach jeder Änderung: alles neu anwenden
local function afterChange(opt, v)
  ns.dbg('SETTING', 'Einstellung ' .. tostring(opt.key or opt.state or opt.action) .. ' = ' .. tostring(v))
  -- Testzeilen sollen auch sichtbar sein, wenn das Fenster ausgeblendet war
  if opt.state == 'testMode' then ns.db.shown = true end
  -- Zwei Regler, die zusammengehören (Min./Max. Zeilen): den anderen mitziehen, damit min ≤ max bleibt
  local db = ns.db
  if opt.keepBelow and v > db[opt.keepBelow] then db[opt.keepBelow] = v end
  if opt.keepAbove and v < db[opt.keepAbove] then db[opt.keepAbove] = v end
  ns.applyLook()
  ns.updateMinimap()
  ns.refresh()
  ns.notifyModules('OnSettingChanged', opt.key or opt.state)
  -- Warnung live vorführen (Nutzer 2026-11-08): Kanal oder Ton an → Ton einmal,
  -- Randfarbe/Deckkraft oder Rand an → Rand zeigen
  local k = opt.key
  -- Abstand gestapelter Nameplates: gleich anwenden, wenn gestapelt wird (nicht im Kampf)
  if k == 'plateStackGap' and ns.cvarOn(C.PLATE_STACK_CVAR) then
    if InCombatLockdown() then ns.say(L.HINT_IN_COMBAT, 'GAME_OPTIONS') else SetCVar('nameplateOverlapV', v) end
  end
  if k == 'soundChannel' or (k == 'sound' and v) then
    ns.playAlert(true)
  elseif k == 'edgeColor' or k == 'edgeAlpha' or (k == 'edgeFlash' and v) then
    ns.previewEdge()
  end
end

local function showTip(owner, opt)
  if not opt.tip then return end
  -- tipTitle: eigene Überschrift (Klassenfähigkeiten: Name des Buffs statt der Klasse, Nutzer 2026-11-08)
  ns.showTooltip(owner, L[opt.tipTitle or opt.label], L[opt.tip])
end

local function hideTip() GameTooltip:Hide() end

-- Zeilen-Bausteine (jeder gibt die neue Y-Position zurück) ---------------------------------

local function buildSection(parent, opt, y)
  y = y - S.SECTION_GAP
  local fs = parent:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
  fs:SetPoint('TOPLEFT', D.PADDING, y)
  fs:SetText(L[opt.label])
  fs:SetTextColor(unpack(C.TITLE_COLOR))
  local line = parent:CreateTexture(nil, 'ARTWORK')
  line:SetTexture(T.FLAT)
  line:SetVertexColor(1, 1, 1, S.LINE_ALPHA)
  line:SetHeight(1)
  line:SetPoint('TOPLEFT', fs, 'BOTTOMLEFT', 0, -1)
  line:SetPoint('RIGHT', parent, 'RIGHT', -D.PADDING, 0)
  return y - S.SECTION_H
end

local function newRow(parent, y, height)
  local row = CreateFrame('Button', nil, parent)
  row:SetPoint('TOPLEFT', D.PADDING, y)
  row:SetPoint('RIGHT', parent, 'RIGHT', -D.PADDING, 0)
  row:SetHeight(height)
  return row
end

-- Kästchen: heller Rahmen, dunkle Innenfläche, Haken darüber. Nimmt keine Maus an
-- (der Klick gehört der Zeile bzw. Zelle). box.setChecked(v) zeigt/versteckt den Haken.
local function makeCheckBox(parent)
  local box = CreateFrame('Frame', nil, parent)
  box:SetSize(S.CHECK_SIZE, S.CHECK_SIZE)
  local border = box:CreateTexture(nil, 'ARTWORK', nil, 1)
  border:SetAllPoints()
  border:SetTexture(T.FLAT)
  border:SetVertexColor(unpack(C.BACKDROP.BORDER_COLOR))
  local inner = box:CreateTexture(nil, 'ARTWORK', nil, 2)
  -- Rand mindestens 1 echter Bildpunkt: bei UI-Skalierung < 1 ist 1 Einheit weniger als ein
  -- Bildpunkt, und je nach Position verschluckte das Runden sonst eine Kante (Nutzer 2026-11-06)
  local B = S.CHECK_BORDER
  if PixelUtil and PixelUtil.SetPoint then
    PixelUtil.SetPoint(inner, 'TOPLEFT', box, 'TOPLEFT', B, -B, 1, 1)
    PixelUtil.SetPoint(inner, 'BOTTOMRIGHT', box, 'BOTTOMRIGHT', -B, B, 1, 1)
  else
    inner:SetPoint('TOPLEFT', B, -B)
    inner:SetPoint('BOTTOMRIGHT', -B, B)
  end
  inner:SetTexture(T.FLAT)
  inner:SetVertexColor(unpack(S.CHECK_BG))
  local check = box:CreateTexture(nil, 'OVERLAY')
  check:SetAllPoints()
  check:SetTexture(T.CHECK)
  function box.setChecked(v) check:SetShown(v and true or false) end
  return box
end

local function percentText(v)
  return math.floor(v * S.PERCENT + 0.5) .. '%'
end

-- Schieberegler im TWF-Look. onChange(v) bekommt den auf ganze Prozent gerundeten Wert;
-- slider.setQuiet(v) stellt den Regler ein, ohne onChange auszulösen.
local function makeSlider(parent, min, max, step, onChange)
  local slider = CreateFrame('Slider', nil, parent)
  slider:SetOrientation('HORIZONTAL')
  slider:SetHeight(S.THUMB_H)
  slider:EnableMouse(true)
  local track = slider:CreateTexture(nil, 'BACKGROUND')
  track:SetTexture(T.FLAT)
  track:SetVertexColor(unpack(S.TRACK_COLOR))
  track:SetHeight(S.SLIDER_H)
  track:SetPoint('LEFT')
  track:SetPoint('RIGHT')
  slider:SetThumbTexture(T.FLAT)
  local thumb = slider:GetThumbTexture()
  thumb:SetSize(S.THUMB_W, S.THUMB_H)
  thumb:SetVertexColor(unpack(C.TITLE_COLOR))
  slider:SetMinMaxValues(min, max)
  slider:SetValueStep(step)
  if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end

  local quiet = false
  function slider.setQuiet(v)
    quiet = true
    slider:SetValue(v)
    quiet = false
  end
  slider:SetScript('OnValueChanged', function(_, v)
    if quiet then return end
    -- auf ganze Prozent runden (vermeidet 0.30000000004 usw.)
    onChange(math.floor(v * S.PERCENT + 0.5) / S.PERCENT)
  end)
  return slider
end

local function buildCheck(parent, opt, y)
  local row = newRow(parent, y, S.ROW_H)
  local hl = row:CreateTexture(nil, 'HIGHLIGHT')
  hl:SetAllPoints()
  hl:SetTexture(T.FLAT)
  hl:SetVertexColor(1, 1, 1, D.ROW_HIGHLIGHT_ALPHA)

  local box = makeCheckBox(row)
  box:SetPoint('LEFT')
  local label = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  label:SetPoint('LEFT', box, 'RIGHT', S.TEXT_GAP, 0)
  label:SetText(L[opt.label])

  local function update() box.setChecked(getValue(opt)) end
  row:SetScript('OnClick', function()
    local v = not getValue(opt)
    setValue(opt, v)
    update()
    afterChange(opt, v)
  end)
  row:SetScript('OnEnter', function(self) showTip(self, opt) end)
  row:SetScript('OnLeave', hideTip)
  updaters[#updaters + 1] = update
  return y - S.ROW_H
end

-- Drei Rollen-Knöpfe Tank / DD / Heal (C.ROLES), rechtsbündig
local function buildRole(parent, opt, y)
  local row = newRow(parent, y, S.ROW_H)
  local label = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  label:SetPoint('LEFT')
  label:SetText(L[opt.label])

  local buttons, prev = {}, nil
  for i = #C.ROLES, 1, -1 do
    local role = C.ROLES[i]
    local btn = ns.makeFlatButton(row, ns.roleName(role), S.ROLE_BUTTON_W)
    if prev then btn:SetPoint('RIGHT', prev, 'LEFT', -D.BUTTON_GAP, 0) else btn:SetPoint('RIGHT') end
    prev = btn
    buttons[role] = btn
  end

  local function update()
    for role, btn in pairs(buttons) do
      btn.bg:SetVertexColor(unpack(ns.db.role == role and D.BUTTON_BG_ACTIVE or D.BUTTON_BG))
    end
  end
  for role, btn in pairs(buttons) do
    btn:SetScript('OnClick', function()
      if ns.db.role ~= role then
        ns.setRole(role)
        ns.dbg('SETTING', 'Einstellung role = ' .. role)
      end
      update()
    end)
  end
  row:SetScript('OnEnter', function(self) showTip(self, opt) end)
  row:SetScript('OnLeave', hideTip)
  for _, btn in pairs(buttons) do
    btn:SetScript('OnEnter', function(self) showTip(self, opt) end)
    btn:SetScript('OnLeave', hideTip)
  end
  updaters[#updaters + 1] = update
  return y - S.ROW_H
end

-- Auswahl im Stil der Rollen-Knöpfe (opt.choices, Texte aus opt.choiceLabels), rechtsbündig;
-- Knopfbreite nach Text, weil die Texte je Sprache verschieden lang sind
local function buildChoice(parent, opt, y)
  -- opt.below: Text oben, Knöpfe in einer zweiten Zeile darunter (für drei lange Knöpfe)
  local h = opt.below and S.ROW_H * 2 or S.ROW_H
  local row = newRow(parent, y, h)
  local label = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  if opt.below then label:SetPoint('TOPLEFT', 0, -(S.ROW_H - 12) / 2) else label:SetPoint('LEFT') end
  label:SetText(L[opt.label])
  -- opt.class (z. B. 'PALADIN'): Text in der Klassenfarbe (Klassenfähigkeiten, Nutzer 2026-11-08)
  local cc = opt.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[opt.class]
  if cc then label:SetTextColor(cc.r, cc.g, cc.b) end
  -- opt.spell: Symbol des Zaubers hinter dem Text (z. B. Zorn der Gerechtigkeit)
  if opt.spell then
    local ok, tex = pcall(function()
      if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(opt.spell) end
      return GetSpellTexture(opt.spell)
    end)
    if not (ok and tex) then tex = opt.icon end   -- Zauber unbekannt: festes Ersatzbild
    if tex then
      local icon = row:CreateTexture(nil, 'OVERLAY')
      icon:SetSize(S.SPELL_ICON, S.SPELL_ICON)
      icon:SetPoint('LEFT', label, 'RIGHT', S.TEXT_GAP / 2, 0)
      icon:SetTexture(tex)
      icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)   -- Blizzards Rand am Symbol abschneiden
    end
  end

  local buttons, prev = {}, nil
  for i = #opt.choices, 1, -1 do
    local value = opt.choices[i]
    local btn = ns.makeFlatButton(row, L[opt.choiceLabels[value]])
    if prev then
      btn:SetPoint('RIGHT', prev, 'LEFT', -D.BUTTON_GAP, 0)
    elseif opt.below then
      btn:SetPoint('BOTTOMRIGHT', row, 'BOTTOMRIGHT', opt.shift or S.CHOICE_SHIFT, 2)
    else
      btn:SetPoint('RIGHT', row, 'RIGHT', opt.shift or S.CHOICE_SHIFT, 0)
    end
    prev = btn
    buttons[value] = btn
  end

  local function update()
    for value, btn in pairs(buttons) do
      btn.bg:SetVertexColor(unpack(getValue(opt) == value and D.BUTTON_BG_ACTIVE or D.BUTTON_BG))
    end
  end
  for value, btn in pairs(buttons) do
    btn:SetScript('OnClick', function()
      if getValue(opt) ~= value then
        setValue(opt, value)
        afterChange(opt, value)
      end
      update()
    end)
  end
  row:SetScript('OnEnter', function(self) showTip(self, opt) end)
  row:SetScript('OnLeave', hideTip)
  for _, btn in pairs(buttons) do
    btn:SetScript('OnEnter', function(self) showTip(self, opt) end)
    btn:SetScript('OnLeave', hideTip)
  end
  updaters[#updaters + 1] = update
  return y - h
end

local function buildSlider(parent, opt, y)
  local row = newRow(parent, y, S.SLIDER_ROW_H)
  local label = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  label:SetPoint('TOPLEFT')
  label:SetText(L[opt.label])
  local value = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  value:SetPoint('TOPRIGHT')
  value:SetWidth(S.VALUE_W)
  value:SetJustifyH('RIGHT')

  -- Prozent (×100) oder, bei count = true, die Zahl selbst (z. B. Zeilen)
  local function valueText(v) return opt.count and tostring(v) or percentText(v) end
  local slider = makeSlider(row, opt.min, opt.max, opt.step, function(v)
    if v == getValue(opt) then return end
    setValue(opt, v)
    value:SetText(valueText(v))
    afterChange(opt, v)
  end)
  local hover = { row, slider }
  -- opt.steps: Knöpfe - und + links und rechts, je Klick ein Schritt
  if opt.steps then
    local function button(text, point, dir)
      local btn = ns.makeFlatButton(row, text, S.STEP_BUTTON_W)
      btn:SetPoint(point)
      btn:SetScript('OnClick', function()
        slider:SetValue(math.max(opt.min, math.min(opt.max, getValue(opt) + dir * opt.step)))
      end)
      hover[#hover + 1] = btn
      return btn
    end
    slider:SetPoint('LEFT', button('-', 'BOTTOMLEFT', -1), 'RIGHT', S.TEXT_GAP, 0)
    slider:SetPoint('RIGHT', button('+', 'BOTTOMRIGHT', 1), 'LEFT', -S.TEXT_GAP, 0)
  else
    slider:SetPoint('BOTTOMLEFT')
    slider:SetPoint('BOTTOMRIGHT')
  end

  local function update()
    local v = getValue(opt)
    slider.setQuiet(v)
    value:SetText(valueText(v))
  end
  for _, f in ipairs(hover) do
    f:SetScript('OnEnter', function(self) showTip(self, opt) end)
    f:SetScript('OnLeave', hideTip)
  end
  updaters[#updaters + 1] = update
  return y - S.SLIDER_ROW_H
end

local function buildButton(parent, opt, y)
  local btn = ns.makeFlatButton(parent, L[opt.label])
  btn:SetPoint('TOPLEFT', D.PADDING, y)
  btn:SetScript('OnClick', function()
    ns.dbg('SETTING', 'Knopf ' .. opt.action)
    ns[opt.action]()
  end)
  btn:SetScript('OnEnter', function(self) showTip(self, opt) end)
  btn:SetScript('OnLeave', hideTip)
  return y - S.ROW_H
end

-- Ton-Auswahl (C.ALERT_SOUNDS): Name zwischen < und >. Blättern spielt den neuen Ton gleich an
-- (auch wenn der Warnton aus ist); gemeinsamer Test-Knopf für Ton + Rand darunter (Config).
local function buildSound(parent, opt, y)
  local P = C.SOUND_PICKER
  local list = C.ALERT_SOUNDS
  local row = newRow(parent, y, S.ROW_H)
  local label = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  label:SetPoint('LEFT')
  label:SetText(L[opt.label])

  local nextBtn = ns.makeFlatButton(row, '>', P.ARROW_W)
  nextBtn:SetPoint('RIGHT', row, 'RIGHT', S.CHOICE_SHIFT, 0)
  local name = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  name:SetPoint('RIGHT', nextBtn, 'LEFT', 0, 0)
  name:SetWidth(P.NAME_W)
  name:SetJustifyH('CENTER')
  name:SetWordWrap(false)
  local prevBtn = ns.makeFlatButton(row, '<', P.ARROW_W)
  prevBtn:SetPoint('RIGHT', name, 'LEFT', 0, 0)

  local function index()
    for i, s in ipairs(list) do if s.id == getValue(opt) then return i end end
    return 1
  end
  local function update() name:SetText(L[list[index()].label]) end
  local function step(d)
    local v = list[(index() - 1 + d) % #list + 1].id
    setValue(opt, v)
    update()
    afterChange(opt, v)
    ns.playAlert(true)
  end
  prevBtn:SetScript('OnClick', function() step(-1) end)
  nextBtn:SetScript('OnClick', function() step(1) end)
  for _, f in ipairs({ row, prevBtn, nextBtn }) do
    f:SetScript('OnEnter', function(self) showTip(self, opt) end)
    f:SetScript('OnLeave', hideTip)
  end
  updaters[#updaters + 1] = update
  return y - S.ROW_H
end

-- Grauer Hinweistext unter Optionen (z. B. Zielruf: vorher einen Gegner anvisieren)
local function buildHint(parent, opt, y)
  local fs = parent:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmall')
  fs:SetPoint('TOPLEFT', D.PADDING, y)
  fs:SetPoint('RIGHT', parent, 'RIGHT', -D.PADDING, 0)
  fs:SetJustifyH('LEFT')
  fs:SetJustifyV('TOP')
  fs:SetWordWrap(true)
  fs:SetHeight(S.HINT_H)
  fs:SetText(L[opt.label])
  return y - S.HINT_H
end

-- Leerer Platz, damit gleiche Optionen in mehreren Spalten auf einer Höhe stehen
local function buildSpacer(_, _, y)
  return y - S.ROW_H
end

-- Vorschau „Gestapelt“: zwei Beispiel-Nameplates (rot, gelb), die zweite um den eingestellten
-- Abstand (plateStackGap) nach oben versetzt – so sieht man, wie weit sie auseinanderliegen
local function buildStackPreview(parent, _, y)
  local PV = C.PLATE_STACK_PREVIEW
  local box = CreateFrame('Frame', nil, parent)
  box:SetPoint('TOPLEFT', 0, y)
  box:SetPoint('RIGHT', parent, 'RIGHT')
  box:SetHeight(PV.HEIGHT)
  local bg = box:CreateTexture(nil, 'BACKGROUND')
  bg:SetAllPoints()
  bg:SetColorTexture(unpack(PV.BG))
  local function plate(color)
    local f = CreateFrame('Frame', nil, box)
    f:SetSize(PV.BAR_W, PV.UNIT_H)
    local bar = ns.makeCastBar(f)
    bar:SetSize(PV.BAR_W, PV.BAR_H)
    bar:SetPoint('BOTTOM')
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(PV.HEALTH)
    ns.tintCastBar(bar, color)
    local name = f:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
    name:SetPoint('BOTTOM', bar, 'TOP', 0, C.NAMEPLATES.NAME_Y)
    name:SetText(L.PREVIEW_NAME)
    return f
  end
  local low = plate(C.COLOR.red)
  local high = plate(C.COLOR.yellow)
  low:SetPoint('BOTTOM', box, 'BOTTOM', -PV.SHIFT_X / 2, PV.PAD)
  local function update()
    high:ClearAllPoints()
    high:SetPoint('BOTTOM', low, 'BOTTOM', PV.SHIFT_X, PV.UNIT_H * (ns.db.plateStackGap or 1))
  end
  update()
  updaters[#updaters + 1] = update
  return y - PV.HEIGHT
end

local BUILDERS = {
  stackpreview = buildStackPreview,
  section = buildSection,
  spacer = buildSpacer,
  hint = buildHint,
  check = buildCheck,
  role = buildRole,
  choice = buildChoice,
  sound = buildSound,
  slider = buildSlider,
  button = buildButton,
}

-- Reiter "Nameplates": Aussehen pro Zustand (Anforderung V) ---------------------------------

local PT = C.PLATE_TABLE
local AP = C.ALPHA_POPUP

-- Nach jeder Änderung in der Tabelle: Nameplates und Liste (Punktfarben) neu zeichnen
local function platesChanged(what)
  ns.dbg('PLATES', what)
  ns.notifyModules('OnSettingChanged', 'plates')
  ns.refresh()
  updateAll()
end

-- Blizzards Farbwähler (Farbkreis). color wird direkt geändert, onChange nach jeder Änderung;
-- "Abbrechen" stellt die alte Farbe wieder her.
local function pickColor(color, onChange)
  local old = { color[1], color[2], color[3] }
  local function apply(r, g, b)
    color[1], color[2], color[3] = r, g, b
    onChange()
  end
  local function fromPicker() apply(ColorPickerFrame:GetColorRGB()) end
  local function cancel() apply(old[1], old[2], old[3]) end
  if ColorPickerFrame.SetupColorPickerAndShow then
    ColorPickerFrame:SetupColorPickerAndShow({
      r = old[1], g = old[2], b = old[3], hasOpacity = false,
      swatchFunc = fromPicker, cancelFunc = cancel,
    })
  else
    -- ältere Fassung des Farbwählers
    ColorPickerFrame.hasOpacity = false
    ColorPickerFrame.func = fromPicker
    ColorPickerFrame.cancelFunc = cancel
    ColorPickerFrame:SetColorRGB(old[1], old[2], old[3])
    ColorPickerFrame:Hide()
    ColorPickerFrame:Show()
  end
  -- über unserem Einstellungsfenster anzeigen
  pcall(ColorPickerFrame.SetFrameStrata, ColorPickerFrame, 'FULLSCREEN_DIALOG')
end

-- Kleines Popup mit Schieberegler 0–100 % für die Deckkraft einer Zelle
local popup
local function openAlphaPopup(anchor, title, getCfg, onChange)
  if not popup then
    popup = CreateFrame('Frame', AP.NAME, UIParent, BackdropTemplateMixin and 'BackdropTemplate' or nil)
    popup:SetSize(AP.WIDTH, AP.HEIGHT)
    popup:SetFrameStrata('FULLSCREEN_DIALOG')
    popup:SetClampedToScreen(true)
    popup:EnableMouse(true)
    ns.backdrop(popup, D.BG_ALPHA)
    if UISpecialFrames then table.insert(UISpecialFrames, AP.NAME) end   -- Esc schließt
    popup.title = popup:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
    popup.title:SetPoint('TOPLEFT', D.PADDING, -D.PADDING)
    popup.value = popup:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
    popup.value:SetPoint('TOPRIGHT', -D.PADDING, -D.PADDING)
    popup.slider = makeSlider(popup, AP.MIN, AP.MAX, AP.STEP, function(v) popup.onValue(v) end)
    popup.slider:SetPoint('LEFT', D.PADDING, 0)
    popup.slider:SetPoint('RIGHT', -D.PADDING, 0)
    local ok = ns.makeFlatButton(popup, L.BTN_OK, AP.OK_W)
    ok:SetPoint('BOTTOMRIGHT', -D.PADDING, D.PADDING / 2)
    ok:SetScript('OnClick', function() popup:Hide() end)
  end
  popup.title:SetText(title)
  popup.onValue = function(v)
    getCfg().alpha = v
    popup.value:SetText(percentText(v))
    onChange()
  end
  popup.slider.setQuiet(getCfg().alpha)
  popup.value:SetText(percentText(getCfg().alpha))
  popup:ClearAllPoints()
  popup:SetPoint('TOP', anchor, 'BOTTOM', 0, -2)
  popup:Show()
end

-- Farbfeld mit dünnem Rahmen; gibt eine Funktion zurück, die die Farbe setzt
local function makeSwatch(parent)
  local border = parent:CreateTexture(nil, 'ARTWORK', nil, 1)
  border:SetSize(PT.SWATCH, PT.SWATCH)
  border:SetPoint('CENTER')
  border:SetTexture(T.FLAT)
  border:SetVertexColor(unpack(C.BACKDROP.BORDER_COLOR))
  local fill = parent:CreateTexture(nil, 'ARTWORK', nil, 2)
  fill:SetPoint('TOPLEFT', border, 'TOPLEFT', PT.SWATCH_BORDER, -PT.SWATCH_BORDER)
  fill:SetPoint('BOTTOMRIGHT', border, 'BOTTOMRIGHT', -PT.SWATCH_BORDER, PT.SWATCH_BORDER)
  fill:SetTexture(T.FLAT)
  return function(c) fill:SetVertexColor(c[1], c[2], c[3]) end
end

-- Farbfeld als Option (z. B. Rahmenfarbe des Ziels): Feld an der Stelle des Kästchens,
-- dahinter der Text; Klick öffnet den Farbwähler, jede Änderung wirkt sofort.
local function buildColor(parent, opt, y)
  local row = newRow(parent, y, S.ROW_H)
  local hl = row:CreateTexture(nil, 'HIGHLIGHT')
  hl:SetAllPoints()
  hl:SetTexture(T.FLAT)
  hl:SetVertexColor(1, 1, 1, D.ROW_HIGHLIGHT_ALPHA)
  local holder = CreateFrame('Frame', nil, row)
  holder:SetSize(S.CHECK_SIZE, S.CHECK_SIZE)
  holder:SetPoint('LEFT')
  local paint = makeSwatch(holder)
  local label = row:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
  label:SetPoint('LEFT', holder, 'RIGHT', S.TEXT_GAP, 0)
  label:SetText(L[opt.label])
  local function color()
    -- eigene Kopie, damit der Standardwert in Config.DEFAULTS unverändert bleibt
    if ns.db[opt.key] == C.DEFAULTS[opt.key] then
      local d = C.DEFAULTS[opt.key]
      ns.db[opt.key] = { d[1], d[2], d[3] }
    end
    return ns.db[opt.key]
  end
  local function update() paint(color()) end
  row:SetScript('OnClick', function()
    pickColor(color(), function()
      update()
      afterChange(opt, color())
    end)
  end)
  row:SetScript('OnEnter', function(self) showTip(self, opt) end)
  row:SetScript('OnLeave', hideTip)
  updaters[#updaters + 1] = update
  return y - S.ROW_H
end
BUILDERS.color = buildColor

local function cellButton(parent, x, y)
  local cell = CreateFrame('Button', nil, parent)
  cell:SetSize(PT.COL_W, PT.ROW_H)
  cell:SetPoint('TOPLEFT', x, y)
  local hl = cell:CreateTexture(nil, 'HIGHLIGHT')
  hl:SetAllPoints()
  hl:SetTexture(T.FLAT)
  hl:SetVertexColor(1, 1, 1, D.ROW_HIGHLIGHT_ALPHA)
  return cell
end

-- Zellen-Arten (Zeile kind in C.PLATE_ROWS): (cell, set, st, row, getCfg, changed) richtet die
-- Zelle ein und gibt eine Update-Funktion zurück (Anzeige an den gespeicherten Wert anpassen).
-- row.field = Wert im Zustand; row.needs = Zelle nur sichtbar, wenn dieser Wert an ist.
local function describe(set, st, row) return set .. '/' .. st.key .. ' ' .. row.key end

local CELLS = {
  color = function(cell, set, st, row, getCfg, changed)
    local setSwatch = makeSwatch(cell)
    local content = { cell:GetRegions() }
    local function visible() return not row.needs or getCfg()[row.needs] end
    cell:SetScript('OnClick', function()
      if not visible() then return end
      pickColor(getCfg()[row.field], function() changed(describe(set, st, row)) end)
    end)
    return function()
      local on = visible() and true or false
      setSwatch(getCfg()[row.field])
      for _, region in ipairs(content) do
        if region:GetDrawLayer() ~= 'HIGHLIGHT' then region:SetShown(on) end
      end
      cell:EnableMouse(on)
    end
  end,
  alpha = function(cell, set, st, row, getCfg, changed)
    local fs = cell:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
    fs:SetPoint('CENTER')
    cell:SetScript('OnClick', function()
      openAlphaPopup(cell, L[st.label] .. ' – ' .. L[row.label], getCfg,
        function() changed(describe(set, st, row) .. ' ' .. percentText(getCfg().alpha)) end)
    end)
    return function() fs:SetText(percentText(getCfg().alpha)) end
  end,
  check = function(cell, set, st, row, getCfg, changed)
    local box = makeCheckBox(cell)
    box:SetPoint('CENTER')
    cell:SetScript('OnClick', function()
      local cfg = getCfg()
      cfg[row.field] = not cfg[row.field]
      changed(describe(set, st, row) .. ' ' .. tostring(cfg[row.field]))
    end)
    return function() box.setChecked(getCfg()[row.field]) end
  end,
}

local function tableHeight()
  return PT.TITLE_H + PT.HEAD_H + #C.PLATE_ROWS * PT.ROW_H
end

-- Eine Tabelle (Satz 'shared', 'tank', 'dps' oder 'heal') ab Höhe top; gibt ihren Rahmen zurück
-- Vorschau-Balken (Anforderung AE): zeigt den zuletzt geänderten bzw. mit der Maus berührten
-- Zustand (Spaltenkopf oder Zelle) und bleibt dabei, bis ein anderer Zustand dran ist.
local preview = { set = nil, key = nil }

local function paintPreview()
  if not preview.plate then return end
  local set = preview.set or ns.plateSet()
  local key = preview.key or PT.PREVIEW.START
  if not (ns.db.plates[set] and ns.db.plates[set][key]) then set = ns.plateSet() end
  local cfg = ns.db.plates[set][key]
  ns.paintPreviewPlate(preview.plate, cfg, key)
  -- Debuffs über dem Namen bzw. unter dem Balken (I25): Balken und Zustandsname rücken mit
  local above, below = ns.previewDebuffRoom()
  if not cfg.show then above, below = 0, 0 end
  preview.plate:ClearAllPoints()
  preview.plate:SetPoint('TOP', preview.col, 'TOP', 0, PT.PREVIEW.Y - above)
  preview.label:ClearAllPoints()
  preview.label:SetPoint('TOP', preview.plate, 'BOTTOM', 0, -(PT.PREVIEW.LABEL_GAP + below))
  local st
  for _, s in ipairs(C.PLATE_STATES) do if s.key == key then st = s end end
  local text = st and L[st.label] or key
  if set ~= 'shared' then text = text .. ' · ' .. L[C.PLATE_SET_LABEL[set]] end
  preview.label:SetText(text)
end

local function previewSelect(set, key)
  if preview.set == set and preview.key == key then return end
  -- Solange Farbwähler oder Deckkraft-Fenster offen ist, bleibt die Vorschau beim bearbeiteten
  -- Zustand (sonst springt sie, wenn die Maus auf dem Weg dorthin über andere Zellen fährt)
  if (ColorPickerFrame and ColorPickerFrame:IsShown()) or (popup and popup:IsShown()) then return end
  preview.set, preview.key = set, key
  paintPreview()
end

local function buildPreview(page, x, w)
  local col = CreateFrame('Frame', nil, page)
  col:SetPoint('TOPLEFT', x, 0)
  col:SetSize(w, 1)
  buildSection(col, { label = 'SEC_PREVIEW' }, 0)
  preview.col = col
  preview.plate = ns.createPreviewPlate(col)
  preview.plate:SetPoint('TOP', col, 'TOP', 0, PT.PREVIEW.Y)
  preview.label = col:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmall')
  preview.label:SetPoint('TOP', preview.plate, 'BOTTOM', 0, -PT.PREVIEW.LABEL_GAP)
  updaters[#updaters + 1] = paintPreview
end

local function buildStateTable(page, set, top)
  local tbl = CreateFrame('Frame', nil, page)
  tbl:SetPoint('TOPLEFT', 0, top)
  tbl:SetPoint('RIGHT', page, 'RIGHT')
  tbl:SetHeight(tableHeight())

  local title = tbl:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
  title:SetPoint('TOPLEFT', D.PADDING, 0)
  title:SetTextColor(unpack(C.TITLE_COLOR))
  local ac = PT.ACTIVE_COLOR
  local activeMark = string.format(' |cff%02x%02x%02x%s|r', ac[1] * 255, ac[2] * 255, ac[3] * 255, L.ACTIVE_MARK)
  updaters[#updaters + 1] = function()
    local text = L[C.PLATE_SET_LABEL[set]]
    if set ~= 'shared' and ns.db.role == set then text = text .. activeMark end
    title:SetText(text)
  end

  local x0 = D.PADDING + PT.LABEL_W
  local headY = -PT.TITLE_H
  for i, st in ipairs(C.PLATE_STATES) do
    local head = CreateFrame('Button', nil, tbl)
    head:SetSize(PT.COL_W, PT.HEAD_H)
    head:SetPoint('TOPLEFT', x0 + (i - 1) * PT.COL_W, headY)
    local fs = head:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
    fs:SetAllPoints()
    fs:SetJustifyH('CENTER')
    fs:SetJustifyV('MIDDLE')
    fs:SetWordWrap(true)
    fs:SetText(L[st.label])
    fs:SetTextColor(unpack(C.TITLE_COLOR))
    if not ns.stateUsed(set, st) then head:SetAlpha(PT.DISABLED_ALPHA) end
    head:SetScript('OnEnter', function(self)
      ns.showTooltip(self, L[st.label], L[st.tip])
      if ns.stateUsed(set, st) then previewSelect(set, st.key) end
    end)
    head:SetScript('OnLeave', hideTip)
  end

  local y = headY - PT.HEAD_H
  local function changed(what) platesChanged(what) end
  for r, row in ipairs(C.PLATE_ROWS) do
    if r % 2 == 1 then
      local stripe = tbl:CreateTexture(nil, 'BACKGROUND', nil, 1)
      stripe:SetPoint('TOPLEFT', D.PADDING, y)
      stripe:SetPoint('RIGHT', tbl, 'RIGHT', -D.PADDING, 0)
      stripe:SetHeight(PT.ROW_H)
      stripe:SetTexture(T.FLAT)
      stripe:SetVertexColor(1, 1, 1, PT.STRIPE_ALPHA)
    end
    local labelBtn = CreateFrame('Button', nil, tbl)
    labelBtn:SetSize(PT.LABEL_W, PT.ROW_H)
    labelBtn:SetPoint('TOPLEFT', D.PADDING, y)
    local label = labelBtn:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
    label:SetPoint('LEFT', S.TEXT_GAP, 0)
    label:SetText(L[row.label])
    labelBtn:SetScript('OnEnter', function(self) ns.showTooltip(self, L[row.label], L[row.tip]) end)
    labelBtn:SetScript('OnLeave', hideTip)

    for i, st in ipairs(C.PLATE_STATES) do
      local x = x0 + (i - 1) * PT.COL_W
      if ns.cellUsed(set, st, row) then
        local cell = cellButton(tbl, x, y)
        local function getCfg() return ns.db.plates[set][st.key] end
        -- Änderung in dieser Spalte: Vorschau springt auf diesen Zustand
        local function cellChanged(what)
          preview.set, preview.key = set, st.key
          changed(what)
        end
        updaters[#updaters + 1] = CELLS[row.kind](cell, set, st, row, getCfg, cellChanged)
        cell:HookScript('OnEnter', function() previewSelect(set, st.key) end)
      else
        -- Zustand gibt es in diesem Modus nicht bzw. Zeile passt nicht dazu: ausgegraut, ohne Bedienung
        local fs = tbl:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmall')
        fs:SetPoint('CENTER', tbl, 'TOPLEFT', x + PT.COL_W / 2, y - PT.ROW_H / 2)
        fs:SetText(PT.EMPTY)
      end
    end
    y = y - PT.ROW_H
  end
  return tbl
end

-- Wird die Option gerade gezeigt? opt.showIf = { key = …, value = … }: nur, solange die
-- Einstellung key den Wert value hat (z. B. Fenster-Einstellungen nur bei "Klassisch", AI)
local function optionVisible(opt)
  local s = opt.showIf
  if s and s.fn then return s.fn() end
  return not s or ns.db[s.key] == s.value
end

-- Optionen einer Liste aus Config.OPTIONS in Spalten nebeneinander ({ type = 'column' }
-- beginnt eine neue). Jede Option sitzt in einem eigenen Platz, damit ausgeblendete Optionen
-- (showIf) keine Lücke lassen. Gibt eine Funktion zurück, die die Höhe der längsten Spalte liefert.
local function buildOptions(page, list)
  local nCols = 1
  for _, opt in ipairs(list) do
    if opt.type == 'column' then nCols = nCols + 1 end
  end
  local colW = S.WIDTH / nCols
  local columns, col = {}, nil
  local function newColumn()
    col = { frame = CreateFrame('Frame', nil, page), slots = {} }
    col.frame:SetPoint('TOPLEFT', #columns * colW, 0)
    col.frame:SetSize(colW, 1)
    columns[#columns + 1] = col
  end
  newColumn()
  for _, opt in ipairs(list) do
    if opt.type == 'column' then
      newColumn()
    else
      local builder = BUILDERS[opt.type]
      if builder then
        local slot = CreateFrame('Frame', nil, col.frame)
        slot:SetPoint('RIGHT', col.frame, 'RIGHT')
        slot:SetHeight(-builder(slot, opt, 0))
        col.slots[#col.slots + 1] = { frame = slot, opt = opt }
      else
        ns.dbg('SETTING', 'Unbekannter Optionstyp in Config.OPTIONS: ' .. tostring(opt.type))
      end
    end
  end

  -- sichtbare Plätze untereinander stapeln; läuft nach jeder Änderung (Updater)
  local maxH = 0
  local function relayout()
    maxH = 0
    for _, c in ipairs(columns) do
      local y = 0
      for _, s in ipairs(c.slots) do
        local on = optionVisible(s.opt)
        s.frame:SetShown(on)
        if on then
          s.frame:SetPoint('TOPLEFT', c.frame, 'TOPLEFT', 0, y)
          y = y - s.frame:GetHeight()
        end
      end
      maxH = math.max(maxH, -y)
    end
  end
  relayout()
  updaters[#updaters + 1] = relayout
  return function() return maxH end
end

-- Reiter "Nameplates": oben die Schalter aus Config.OPTIONS.nameplates (darin auch "Farben für
-- alle Modi gleich"), darunter "Farben zurücksetzen" und die gemeinsame Tabelle oder die drei
-- Tabellen Tank/DD/Heal. Gibt eine Funktion zurück, die die nötige Höhe liefert (eine bzw. drei Tabellen).
local function buildNameplates(page)
  local optH = buildOptions(page, C.OPTIONS.nameplates)() + PT.OPTIONS_GAP
  -- Vorschau in der freien mittleren Spalte (die Optionen haben drei Spalten)
  buildPreview(page, S.WIDTH / 3, S.WIDTH / 3)
  -- + Platz für die größten Vorschau-Debuffs (200 %, I25)
  local debuffRoom = (C.DEBUFF_BAR.PREVIEW_SIZE + C.DEBUFF_BAR.GAP) * 2 + C.DEBUFF_BAR.BELOW_Y
  optH = math.max(optH, -PT.PREVIEW.Y + C.NAMEPLATES.HEIGHT + PT.PREVIEW.LABEL_GAP + PT.PREVIEW.LABEL_H + debuffRoom)

  local reset = ns.makeFlatButton(page, L.BTN_RESET_COLORS, PT.RESET_W)
  reset:SetPoint('TOPRIGHT', -D.PADDING, -optH)
  reset:SetScript('OnClick', function()
    ns.resetPlates()
    platesChanged('Farben zurückgesetzt')
  end)
  reset:SetScript('OnEnter', function(self) ns.showTooltip(self, L.BTN_RESET_COLORS, L.TIP_RESET_COLORS) end)
  reset:SetScript('OnLeave', hideTip)

  local top = -optH - PT.TOP_H
  local step = tableHeight() + PT.TABLE_GAP
  local shared = buildStateTable(page, 'shared', top)
  local perRole = {}
  for i, role in ipairs(C.ROLES) do
    perRole[#perRole + 1] = buildStateTable(page, role, top - (i - 1) * step)
  end
  updaters[#updaters + 1] = function()
    local on = ns.db.plateShared
    shared:SetShown(on)
    for _, tbl in ipairs(perRole) do tbl:SetShown(not on) end
  end
  -- Höhe hängt von "Farben gleich" ab: eine Tabelle oder drei untereinander
  return function()
    if ns.db.plateShared then return optH + PT.TOP_H + tableHeight() end
    return optH + PT.TOP_H + #C.ROLES * step - PT.TABLE_GAP
  end
end

local PAGE_BUILDERS = {
  general = function(page) return buildOptions(page, C.OPTIONS.general) end,
  nameplates = buildNameplates,
  view = function(page) return buildOptions(page, C.OPTIONS.view) end,   -- Höhe hängt von showIf ab
}

-- Fenster ----------------------------------------------------------------------------------

local tabs = {}         -- key -> { button, page }
local currentTab

local function selectTab(key)
  currentTab = key
  for k, t in pairs(tabs) do
    local active = k == key
    t.page:SetShown(active)
    t.button.bg:SetVertexColor(unpack(active and D.BUTTON_BG_ACTIVE or D.BUTTON_BG))
  end
  ns.dbg('SETTING', 'Reiter ' .. key)
end

local function build()
  win = ns.makeDialog(S.NAME, S.WIDTH, L.SETTINGS_TITLE)
  win:SetPoint('CENTER')

  -- Reiterleiste unter der Kopfleiste, darunter je Reiter eine Seite
  local tabY = -(W.HEADER_H + S.TOP_GAP)
  win.pageTop = -tabY + D.BUTTON_H + S.TAB_BOTTOM_GAP
  local heights = {}     -- je Reiter: feste Höhe oder Funktion (Nameplates: eine/drei Tabellen)
  for i, tab in ipairs(S.TABS) do
    local btn = ns.makeFlatButton(win, L[tab.label], S.TAB_W)
    btn:SetPoint('TOPLEFT', D.PADDING + (i - 1) * (S.TAB_W + S.TAB_GAP), tabY)
    btn:SetScript('OnClick', function() selectTab(tab.key) end)
    local page = CreateFrame('Frame', nil, win)
    page:SetPoint('TOPLEFT', 0, -win.pageTop)
    page:SetPoint('RIGHT', win, 'RIGHT')
    page:SetHeight(1)
    heights[#heights + 1] = PAGE_BUILDERS[tab.key](page)
    tabs[tab.key] = { button = btn, page = page }
  end
  -- Ein Fenster für alle Reiter: so hoch wie der längste Inhalt
  -- Alle Reiter gleich groß: so hoch wie der längste Inhalt. Ändert sich nur, wenn
  -- "Farben gleich" umgeschaltet wird (Updater läuft nach jeder Änderung).
  local function fitHeight()
    local maxH = 0
    for _, h in ipairs(heights) do
      maxH = math.max(maxH, type(h) == 'function' and h() or h)
    end
    win:SetHeight(win.pageTop + maxH + D.PADDING)
  end
  updaters[#updaters + 1] = fitHeight
  fitHeight()
  selectTab(S.TABS[1].key)
  win:SetScript('OnShow', updateAll)
  -- Nach dem Schließen prüfen, ob eingeschaltete Funktionen weitere Spiel-Optionen brauchen (M)
  win:SetScript('OnHide', function()
    if popup then popup:Hide() end
    ns.checkGameOptions(false)
  end)
  ns.dbg('SETTING', 'Einstellungsfenster aufgebaut (' .. #S.TABS .. ' Reiter, '
    .. #C.PLATE_STATES .. ' Zustände)')
end

-- Anzeige an aktuelle Werte anpassen, falls sich etwas außerhalb des Fensters ändert
-- (z. B. /twf lock, Minimap-Menü, Rollen-Button im Fensterkopf). Wird von applyLook aufgerufen.
function ns.updateSettingsWindow()
  if win and win:IsShown() then updateAll() end
end

-- Zahnrad: Fenster öffnen/schließen
function ns.toggleSettings()
  if not win then build() end
  if win:IsShown() then win:Hide() else win:Show() end
end

-- Seite unter Optionen → AddOns ------------------------------------------------------------

local function registerOptionsPanel()
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then
    ns.dbg('OPTIONS_PANEL', 'Optionen-API fehlt, keine Seite unter Optionen → AddOns angelegt')
    return
  end
  local P = C.OPTIONS_PANEL
  local panel = CreateFrame('Frame')

  local title = panel:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLarge')
  title:SetPoint('TOPLEFT', P.TITLE_X, P.TITLE_Y)
  title:SetText(L.MENU_TITLE)

  local text = panel:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
  text:SetPoint('TOPLEFT', title, 'BOTTOMLEFT', 0, P.TEXT_Y)
  text:SetText(L.PANEL_TEXT)

  local btn = CreateFrame('Button', nil, panel, 'UIPanelButtonTemplate')
  btn:SetSize(P.BUTTON_W, P.BUTTON_H)
  btn:SetPoint('TOPLEFT', text, 'BOTTOMLEFT', 0, P.BUTTON_Y)
  btn:SetText(L.PANEL_BUTTON)
  btn:SetScript('OnClick', function()
    -- Spiel-Optionen schließen, damit unser Fenster nicht dahinter liegt
    if SettingsPanel and SettingsPanel:IsShown() then pcall(HideUIPanel, SettingsPanel) end
    if not (win and win:IsShown()) then ns.toggleSettings() end
  end)

  local ok, err = pcall(function()
    local category = Settings.RegisterCanvasLayoutCategory(panel, L.MENU_TITLE)
    Settings.RegisterAddOnCategory(category)
  end)
  if ok then
    ns.dbg('OPTIONS_PANEL', 'Seite unter Optionen → AddOns angelegt')
  else
    ns.dbg('OPTIONS_PANEL', 'Seite unter Optionen → AddOns fehlgeschlagen: ' .. tostring(err))
  end
end

ns.RegisterModule('Settings', { OnLogin = registerOptionsPanel })
