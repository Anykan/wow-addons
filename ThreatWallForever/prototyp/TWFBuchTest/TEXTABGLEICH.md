# Textabgleich Handbuch ↔ TWF (deDE, erzeugt 2026-11-20)

Grundsatz AP: Das Buch nutzt die TWF-Texte, nichts doppelt. Spalte **Entscheidung** = welcher Text künftig in TWF steht.

## 1. Namen von Einstellungen

| Buch | Buchtext | TWF-Schlüssel | TWF-Text | Stand |
|---|---|---|---|---|
| O_ROLE | Rolle | OPT_ROLE | Rolle | gleich |
| O_ROLE_SYNC | Rolle mit Gruppenrolle synchronisieren | OPT_ROLE_SYNC | Rolle mit Gruppenrolle synchronisieren | gleich |
| O_MINIMAP | Minimap-Button | MENU_MINIMAP | Minimap-Button | gleich |
| O_LOCK | Alles fixieren | MENU_LOCK | Alles fixieren | gleich |
| O_PALADIN | Paladin | OPT_PALADIN_RF | Paladin | gleich |
| O_RESET | Alles zurücksetzen | MENU_RESET_ALL | Alles zurücksetzen | gleich |
| O_ALERT_GROUP | Nur in einer Gruppe | OPT_ALERT_GROUP_ONLY | Nur in einer Gruppe | gleich |
| O_SOUND | Warnton | MENU_SOUND | Warnton | gleich |
| O_SOUND_PICK | Ton | OPT_SOUND_PICK | Ton | gleich |
| O_SOUND_CHANNEL | Kanal | OPT_SOUND_CHANNEL | Kanal | gleich |
| O_EDGE | Bildschirmrand | OPT_EDGE_FLASH | Bildschirmrand | gleich |
| O_EDGE_COLOR | Randfarbe und Deckkraft | OPT_EDGE_COLOR + MENU_BACKGROUND | Randfarbe · Deckkraft | zusammengesetzt |
| O_ALERT_TEST | Testen | BTN_ALERT_TEST | Testen | gleich |
| O_TWF_PLATES | TWF-Nameplates | OPT_TWF_NAMEPLATES | TWF-Nameplates | gleich |
| O_SYMBOL_MARKS | Aggro-Ziel anzeigen | OPT_SYMBOL_MARKS | Aggro-Ziel anzeigen | gleich |
| O_SHOW_ALL | Alle Gegner auflisten | MENU_SHOW_ALL | Alle Gegner auflisten | gleich |
| O_HEALTH_PCT | Leben in % | OPT_HEALTH_PCT | Leben in % | gleich |
| O_PLATE_LEAD | Tank: Vorsprung statt Aggro-% | OPT_PLATE_LEAD | Tank: Vorsprung statt Aggro-% | gleich |
| O_PLATE_SHARED | Farben für alle Modi gleich | OPT_PLATE_SHARED | Farben für alle Modi gleich | gleich |
| O_DEBUFFS | Debuffleiste | OPT_PLATE_DEBUFFS | Debuffleiste | gleich |
| O_ALPHA_TARGET | Deckkraft: Ziel | OPT_ALPHA_TARGET | Deckkraft: Ziel | gleich |
| O_ALPHA_OCCLUDED | Deckkraft: hinter Wänden | OPT_ALPHA_OCCLUDED | Deckkraft: hinter Wänden | gleich |
| O_ROW_COLOR | Farbe und Deckkraft | ROW_COLOR + ROW_ALPHA | Farbe · Deckkraft | zusammengesetzt |
| O_ROW_BLINK | Blinken und Rahmenfarbe | ROW_BLINK + ROW_FRAME | Blinken · Rahmenfarbe | zusammengesetzt |
| O_ROW_THREAT | Aggro-% und Farbe | ROW_THREAT + ROW_THREAT_COLOR | Aggro-% · Aggro-%-Farbe | zusammengesetzt |
| O_ROW_HEALTH | Lebensfarbe | ROW_HEALTH_COLOR | Lebensfarbe | gleich |
| O_ROW_SHOW | Balken zeigen | ROW_SHOW | Balken zeigen | gleich |
| O_RESET_COLORS | Farben zurücksetzen | BTN_RESET_COLORS | Farben zurücksetzen | gleich |
| O_SHOW_LIST | Liste aktivieren | OPT_SHOW_LIST | Liste aktivieren | gleich |
| O_LIST_WHEN | Nur im Kampf / in einer Gruppe / in Instanzen zeigen | MENU_COMBAT_ONLY + MENU_GROUP_ONLY + MENU_INSTANCE_ONLY | Nur im Kampf zeigen · Nur in einer Gruppe zeigen · Nur in Instanzen zeigen | zusammengesetzt |
| O_LIST_THREAT | Aggro-% in der Liste | OPT_LIST_THREAT | Aggro-% in der Liste | gleich |
| O_LIST_LEAD | Tank: Vorsprung statt Aggro-% | OPT_LIST_LEAD | Tank: Vorsprung statt Aggro-% | gleich |
| O_HIGHLIGHT | Aktives Ziel hervorheben | MENU_HIGHLIGHT | Aktives Ziel hervorheben | gleich |
| O_ROWS | Min. und Max. Zeilen | OPT_MIN_ROWS + OPT_MAX_ROWS | Min. Zeilen · Max. Zeilen | zusammengesetzt |
| O_LIST_LOOK | Deckkraft und Skalierung | MENU_BACKGROUND + MENU_SCALE | Deckkraft · Skalierung | zusammengesetzt |
| O_TEST_ROWS | Testzeilen | MENU_TEST | Testzeilen | gleich |
| O_BAR_ON | Ziel und Fokus aktivieren | OPT_TARGET_BAR + OPT_FOCUS_BAR | Ziel aktivieren · Fokus aktivieren | zusammengesetzt |
| O_BAR_STYLE | Darstellung | OPT_BAR_STYLE | Darstellung | gleich |
| O_BAR_WHEN | Nur im Kampf / in einer Gruppe / in Instanzen sichtbar | OPT_BAR_COMBAT + OPT_BAR_GROUP + OPT_BAR_INSTANCE | Nur im Kampf sichtbar · Nur in einer Gruppe sichtbar · Nur in Instanzen sichtbar | zusammengesetzt |
| O_BAR_ALPHA | Deckkraft | OPT_BAR_ALPHA | Deckkraft | gleich |
| O_CLASSIC_THREAT | Aggro-% anzeigen | OPT_CLASSIC_THREAT | Aggro-% anzeigen | gleich |
| O_CLASSIC_LEAD | Vorsprung beim Halter | OPT_CLASSIC_LEAD | Vorsprung beim Halter | gleich |
| O_CLASSIC_PETS | Begleiter auflisten | OPT_CLASSIC_PETS | Begleiter auflisten | gleich |

## 2. Überschriften, Zustände, Rollen

| Buch | Buchtext | TWF-Schlüssel | TWF-Text | Stand |
|---|---|---|---|---|
| ST_GREEN | Sicher | STATE_GREEN | Sicher | gleich |
| ST_YELLOW | Unsicher | STATE_YELLOW | Unsicher | gleich |
| ST_RED | Problem | STATE_RED | Problem | gleich |
| ST_BROWN | Anderer Tank | STATE_BROWN | Anderer Tank | gleich |
| ST_PULL | Ziehst vom Tank | STATE_PULL | Ziehst vom Tank | gleich |
| ST_BLUE | Nicht mit dir | STATE_BLUE | Nicht mit dir | gleich |
| ST_GREY | Außer Kampf | STATE_GREY | Außer Kampf | gleich |
| ST_FOREIGN | Fremde Gruppe | STATE_FOREIGN | Fremde Gruppe | gleich |
| ROLE_BTN_TANK | Tank | ROLE_TANK | Tank | gleich |
| ROLE_BTN_DPS | DD | ROLE_DPS | DD | gleich |
| ROLE_BTN_HEAL | Heal | ROLE_HEAL | Heal | gleich |
| CUSTOM_ALERT | Warnung | SEC_ALERT | Warnung | gleich |
| CUSTOM_DISPLAY | Anzeige | SEC_DISPLAY | Anzeige | gleich |
| CUSTOM_TOOLS | Werkzeuge | SEC_TOOLS | Werkzeuge | gleich |
| WARN_R_HEAD | Klassenfähigkeiten | SEC_CLASS | Klassenfähigkeiten | gleich |
| WARN_PAL_HEAD | Paladin | OPT_PALADIN_RF | Paladin | gleich |
| CUSTOM_GENERAL | Reiter Allgemein | TAB_GENERAL | Allgemein | abweichend |
| CUSTOM_PLATES | Reiter Nameplates | TAB_NAMEPLATES | Nameplates | abweichend |
| CUSTOM_LIST | Reiter Ansicht: Liste | TAB_VIEW + SEC_LIST | Ansicht · Liste | abweichend |
| CUSTOM_BARS | Reiter Ansicht: Ziel und Fokus | TAB_VIEW + SEC_TARGET/SEC_FOCUS | Ansicht · Ziel · Fokus | abweichend |
| CUSTOM_WALL | Die Mauer | STYLE_WALL | Mauer | abweichend |
| CUSTOM_CLASSIC | Klassisches Fenster | STYLE_CLASSIC | Klassisch | abweichend |
| PLATES_PRE_TIP | Ohne Gegner-Nameplates findet TWF nur Gegner, die du oder ein Mitspieler anvisiert hat. | GOPT_ENEMIES_TIP | Ohne sie findet TWF nur Gegner, die du oder ein Mitspieler anvisiert hat. Kurztaste: V | abweichend |

## 3. Beschreibungen: Buch (OT_*) gegen Tooltip (TIP_*)

Künftig zeigt das Buch den Tooltip. Wo der Buchtext besser ist, wird der **Tooltip in TWF** angepasst.

### Rolle  (`OT_ROLE` ↔ `TIP_ROLE`)
- **Buch:** *Tank*: Die Liste zeigt Gegner, bei denen du die Aggro verlierst. *DD* und *Heal*: Die Liste zeigt Gegner, bei denen du Aggro ziehst.
- **TWF TIP_ROLE:** Tank: Die Liste zeigt Gegner, bei denen du die Aggro verlierst. / DD und Heal: Die Liste zeigt Gegner, bei denen du Aggro ziehst. / Jede Rolle kann eigene Nameplate-Farben haben (Reiter Nameplates).
- **Entscheidung:** offen

### Rolle mit Gruppenrolle synchronisieren  (`OT_ROLE_SYNC` ↔ `TIP_ROLE_SYNC`)
- **Buch:** Änderst du im Spiel deine Gruppenrolle, schaltet TWF auf dieselbe Rolle. Von Hand umschalten geht weiterhin. Solo ändert sich nichts.
- **TWF TIP_ROLE_SYNC:** An: Änderst du im Spiel deine Rolle (Rechtsklick aufs Porträt > Rolle oder Gruppensuche), schaltet TWF auf dieselbe Rolle. Von Hand umschalten geht weiter; TWF folgt wieder, sobald sich die Gruppenrolle das nächste Mal ändert. Solo ändert sich nichts.
- **Entscheidung:** offen

### Minimap-Button  (`OT_MINIMAP` ↔ `TIP_MINIMAP`)
- **Buch:** Zeigt den TWF-Button an der Minimap. Linksklick blendet TWF ein und aus, Rechtsklick öffnet die Einstellungen.
- **TWF TIP_MINIMAP:** Zeigt den TWF-Button an der Minimap (Linksklick: ein/aus, Rechtsklick: Einstellungen).
- **Entscheidung:** offen

### Alles fixieren  (`OT_LOCK` ↔ `TIP_LOCK`)
- **Buch:** Hält alle TWF-Fenster fest, damit sie nicht versehentlich verschoben oder in der Größe verändert werden.
- **TWF TIP_LOCK:** Fixiert alle TWF-Fenster, damit sie nicht versehentlich verschoben oder in der Größe geändert werden.
- **Entscheidung:** offen

### Paladin  (`OT_PALADIN` ↔ `TIP_PALADIN_RF`)
- **Buch:** Nur im Tank-Modus: erinnert dich an *Zorn der Gerechtigkeit*, bei 20 und 10 Minuten Restzeit, ab 5 Minuten jede Minute und sofort, wenn er fehlt.
- **TWF TIP_PALADIN_RF:** Nur im Tank-Modus: erinnert an Zorn der Gerechtigkeit. Meldung in der Bildschirmmitte bei 20 und 10 Min. Restzeit, dann jede Minute ab 5 Min., und wenn er fehlt.
- **Entscheidung:** offen

### Alles zurücksetzen  (`OT_RESET` ↔ `TIP_RESET_ALL`)
- **Buch:** Setzt TWF zurück wie frisch installiert: alle Einstellungen, Farben und Positionen, für alle Charaktere. Vorher fragt TWF sicherheitshalber nach.
- **TWF TIP_RESET_ALL:** Setzt TWF komplett zurück, wie frisch installiert: alle Einstellungen, Farben und Positionen. Gilt für alle Charaktere. Vorher kommt eine Sicherheitsabfrage.
- **Entscheidung:** offen

### Nur in einer Gruppe  (`OT_ALERT_GROUP` ↔ `TIP_ALERT_GROUP_ONLY`)
- **Buch:** Warnton und Bildschirmrand gibt es nur in einer Gruppe oder einem Schlachtzug. Allein bleibt es still.
- **TWF TIP_ALERT_GROUP_ONLY:** Warnton und Bildschirmrand nur, wenn du in einer Gruppe oder einem Schlachtzug bist. Allein bleibt es still.
- **Entscheidung:** offen

### Warnton  (`OT_SOUND` ↔ `TIP_SOUND`)
- **Buch:** Spielt einen Ton, sobald ein Gegner gelb oder rot wird.
- **TWF TIP_SOUND:** Spielt einen Warnton, wenn ein Gegner rot oder gelb wird.
- **Entscheidung:** offen

### Ton  (`OT_SOUND_PICK` ↔ `TIP_SOUND_PICK`)
- **Buch:** Mit < und > blätterst du durch die Warntöne, jeder spielt sofort zur Probe.
- **TWF TIP_SOUND_PICK:** Welcher Warnton gespielt wird. Mit < und > blättern, der Ton spielt dabei gleich an.
- **Entscheidung:** offen

### Kanal  (`OT_SOUND_CHANNEL` ↔ `TIP_SOUND_CHANNEL`)
- **Buch:** Welcher Lautstärkeregler aus den Audio-Einstellungen des Spiels für den Warnton gilt. *Effekte*: so laut wie deine Soundeffekte. *Master*: nur die Gesamtlautstärke zählt, hörbar auch bei leisen Effekten.
- **TWF TIP_SOUND_CHANNEL:** Effekte: Der Warnton folgt dem Effekte-Regler im Spiel. / Master: Der Warnton folgt nur der Gesamtlautstärke.
- **Entscheidung:** offen

### Bildschirmrand  (`OT_EDGE` ↔ `TIP_EDGE_FLASH`)
- **Buch:** Der Bildschirmrand blitzt einmal auf, wenn ein Gegner gelb oder rot wird, zusammen mit dem Warnton.
- **TWF TIP_EDGE_FLASH:** Der Bildschirmrand blitzt einmal in deiner Farbe auf, wenn ein Gegner rot oder gelb wird – zusammen mit dem Warnton.
- **Entscheidung:** offen

### Randfarbe  (`OT_EDGE_COLOR` ↔ `TIP_EDGE_COLOR + TIP_EDGE_ALPHA`)
- **Buch:** Ein Klick auf das Farbfeld öffnet den Farbwähler. Der Regler bestimmt, wie kräftig der Rand aufblitzt.
- **TWF TIP_EDGE_COLOR:** Farbe des Bildschirmrands. Klick öffnet den Farbwähler.
- **TWF TIP_EDGE_ALPHA:** Wie kräftig der Bildschirmrand aufblitzt.
- **Entscheidung:** offen

### Testen  (`OT_ALERT_TEST` ↔ `TIP_ALERT_TEST`)
- **Buch:** Spielt die Warnung so, wie sie im Kampf kommt: Warnton und Bildschirmrand, soweit eingeschaltet.
- **TWF TIP_ALERT_TEST:** Spielt die Warnung so, wie sie im Kampf kommt: Warnton und Bildschirmrand, soweit eingeschaltet.
- **Entscheidung:** offen

### TWF-Nameplates  (`OT_TWF_PLATES` ↔ `TIP_TWF_NAMEPLATES`)
- **Buch:** Ersetzt Blizzards Nameplates: Gegner im Kampf bekommen einen Balken in Ampelfarbe mit Name und Leben, dein Ziel zusätzlich seine Zauberleiste. Aus: Blizzards Original.
- **TWF TIP_TWF_NAMEPLATES:** An: Blizzards Nameplates werden ausgeblendet. Gegner im Kampf bekommen eine TWF-Nameplate mit Lebensbalken in Ampelfarbe, Name und Leben in %. Dein Ziel zeigt zusätzlich seine Zauberleiste. / Blauer Balken: Der Gegner kämpft, ist aber von TWF noch nicht erfasst, weil du selbst noch nicht mit ihm im Kampf bist. Greif aktiv in den Kampf ein, dann wechselt er auf die Ampelfarbe. / Grauer Balken: Gegner außerhalb des Kampfs. / Dunkelgrauer Balken: Der Gegner gehört einer anderen Gruppe (keine EP, keine Beute). / Aus: Blizzards Original-Nameplates.
- **Entscheidung:** offen

### Aggro-Ziel anzeigen  (`OT_SYMBOL_MARKS` ↔ `TIP_SYMBOL_MARKS`)
- **Buch:** Zeigt, wen ein Gegner angreift. In der Liste immer nur das Rollensymbol. Über dem Gegner: als Tank Rollensymbol und Name, als DD und Heal nur das Symbol. Greift er dich an, steht dort nichts.
- **TWF TIP_SYMBOL_MARKS:** Zeigt, wen ein Mob angreift. In der Liste: immer nur das Rollensymbol. An der Nameplate über dem Mob: im Tank-Modus Rollensymbol und Name des Spielers, im DD/Heal-Modus nur das Rollensymbol. Greift der Mob dich an, wird nichts angezeigt, ebenso solange der Balken blau ist (du bist noch nicht mit dem Mob im Kampf).
- **Entscheidung:** offen

### Alle Gegner auflisten  (`OT_SHOW_ALL` ↔ `TIP_SHOW_ALL`)
- **Buch:** Die Liste zeigt auch Gegner ohne Aggro-Problem (grün), solange sie im Kampf sind. Aus: nur die Problemfälle.
- **TWF TIP_SHOW_ALL:** An: Die Liste zeigt auch Gegner ohne Aggro-Problem (grün), solange sie im Kampf sind. Aus: nur Gegner mit Aggro-Problem.
- **Entscheidung:** offen

### Leben in %  (`OT_HEALTH_PCT` ↔ `TIP_HEALTH_PCT`)
- **Buch:** Rechts im Balken steht das Leben des Gegners in %. Aus: das Restleben als Zahl.
- **TWF TIP_HEALTH_PCT:** An: Rechts im Balken steht das Leben des Gegners in %. Aus: das Restleben als Zahl.
- **Entscheidung:** offen

### Tank: Vorsprung statt Aggro-%  (`OT_PLATE_LEAD` ↔ `TIP_PLATE_LEAD`)
- **Buch:** Nur Tank-Modus und nur in einer Gruppe: Hältst du einen Gegner, zeigt der Balken über ihm deinen Vorsprung vor dem Nächsten statt deiner Aggro-%. Von Haus aus aus.
- **TWF TIP_PLATE_LEAD:** Tank-Modus: Bei jedem Mob, den du hältst, zeigt der Balken deinen Vorsprung vor dem Nächsten statt der Aggro-% (wie im Blizzard-Tooltip, z. B. 400 % = viermal so viel Bedrohung wie Platz 2). Allein oder wenn jemand anderes den Mob hält: normale Aggro-%. Farbe = Aggro-%-Farbe des Zustands.
- **Entscheidung:** offen

### Farben für alle Modi gleich  (`OT_PLATE_SHARED` ↔ `TIP_PLATE_SHARED`)
- **Buch:** An: eine Farbtabelle für Tank, DD und Heal. Rot steht immer für das Problem deiner Rolle. Aus: Jede Rolle bekommt ihre eigene Tabelle.
- **TWF TIP_PLATE_SHARED:** An: eine Tabelle für Tank, DD und Heal. Rot steht immer für das Problem deines Modus: Aggro verloren (Tank) bzw. Aggro gezogen (DD/Heal). / Aus: eine eigene Tabelle pro Modus.
- **Entscheidung:** offen

### Debuffleiste  (`OT_DEBUFFS` ↔ `TIP_PLATE_DEBUFFS + TIP_DEBUFF_POS + TIP_DEBUFF_SCALE`)
- **Buch:** Zeigt an den TWF-Nameplates deine eigenen Effekte auf dem Gegner, z. B. Rüstung zerreißen, Siegel oder Flüche. *Position* und *Größe* stellst du darunter ein.
- **TWF TIP_PLATE_DEBUFFS:** Zeigt an den TWF-Nameplates deine eigenen Effekte auf dem Gegner, z. B. Rüstung zerreißen, Siegel oder Flüche.
- **TWF TIP_DEBUFF_POS:** Wo die Debuffleiste an den TWF-Nameplates steht: über dem Namen oder unter dem Balken.
- **TWF TIP_DEBUFF_SCALE:** Wie groß die Symbole der Debuffleiste sind.
- **Entscheidung:** offen

### Deckkraft: Ziel  (`OT_ALPHA_TARGET` ↔ `TIP_ALPHA_TARGET`)
- **Buch:** Wie deutlich der Balken deines aktuellen Ziels zu sehen ist, auch wenn es hinter einer Wand steht.
- **TWF TIP_ALPHA_TARGET:** Deckkraft des TWF-Balkens deines aktuellen Ziels. Gilt auch, wenn dein Ziel hinter einer Wand steht.
- **Entscheidung:** offen

### Deckkraft: hinter Wänden  (`OT_ALPHA_OCCLUDED` ↔ `TIP_ALPHA_OCCLUDED`)
- **Buch:** Wie blass Gegner hinter Wänden oder Bäumen werden. Alle anderen Balken nutzen die Deckkraft ihres Zustands.
- **TWF TIP_ALPHA_OCCLUDED:** Deckkraft der TWF-Balken von Gegnern hinter einer Wand oder einem Baum (außer deinem Ziel). Alle anderen Balken nutzen die Deckkraft ihres Zustands (Reiter Nameplates).
- **Entscheidung:** offen

### Farbe  (`OT_ROW_COLOR` ↔ `TIP_ROW_COLOR + TIP_ROW_ALPHA`)
- **Buch:** Farbe des Balkens und wie durchsichtig er ist. Ein Klick aufs Feld öffnet den Wähler.
- **TWF TIP_ROW_COLOR:** Farbe des Balkens. Klicken, um eine Farbe zu wählen.
- **TWF TIP_ROW_ALPHA:** Deckkraft des Balkens. Klicken, um sie zu ändern. Für dein Ziel und Gegner hinter Wänden gelten stattdessen die Regler im Abschnitt Deckkraft (Reiter Nameplates).
- **Entscheidung:** offen

### Blinken  (`OT_ROW_BLINK` ↔ `TIP_ROW_BLINK + TIP_ROW_FRAME`)
- **Buch:** Der Balken bekommt einen blinkenden Rahmen in einer Farbe deiner Wahl.
- **TWF TIP_ROW_BLINK:** Der Balken bekommt einen blinkenden Rahmen.
- **TWF TIP_ROW_FRAME:** Farbe des blinkenden Rahmens. Klicken, um eine Farbe zu wählen.
- **Entscheidung:** offen

### Aggro-%  (`OT_ROW_THREAT` ↔ `TIP_ROW_THREAT + TIP_ROW_THREAT_COLOR`)
- **Buch:** Zeigt deine Aggro links im Balken, in einer Textfarbe deiner Wahl.
- **TWF TIP_ROW_THREAT:** Zeigt deine eigene Live-Aggro auf den Gegner in % links im Balken (rechts bleibt das Leben in %). Bei 100 % hast du die Aggro oder ziehst sie. Funktioniert auf allen Nameplates, nicht nur am Ziel.
- **TWF TIP_ROW_THREAT_COLOR:** Textfarbe der Aggro-%. Klicken, um eine Farbe zu wählen.
- **Entscheidung:** offen

### Lebensfarbe  (`OT_ROW_HEALTH` ↔ `TIP_ROW_HEALTH_COLOR`)
- **Buch:** Textfarbe des Lebens rechts im Balken.
- **TWF TIP_ROW_HEALTH_COLOR:** Textfarbe des Lebens rechts im Balken (% oder Zahl). Klicken, um eine Farbe zu wählen.
- **Entscheidung:** offen

### Balken zeigen  (`OT_ROW_SHOW` ↔ `TIP_ROW_SHOW`)
- **Buch:** Aus: Gegner in diesem Zustand zeigen nur ihren Namen. Dein Ziel bekommt immer einen Balken.
- **TWF TIP_ROW_SHOW:** Aus: Gegner in diesem Zustand zeigen nur ihren Namen, keinen Balken. Dein Ziel bekommt immer einen Balken.
- **Entscheidung:** offen

### Farben zurücksetzen  (`OT_RESET_COLORS` ↔ `TIP_RESET_COLORS`)
- **Buch:** Der Knopf über der Tabelle stellt alle Tabellen wieder auf das Standard-Aussehen.
- **TWF TIP_RESET_COLORS:** Setzt alle Tabellen (alle Modi) auf das Standard-Aussehen zurück.
- **Entscheidung:** offen

### Liste aktivieren  (`OT_SHOW_LIST` ↔ `TIP_SHOW_LIST`)
- **Buch:** Blendet das TWF-Fenster mit der Liste ein oder aus, genau wie der Befehl /twf.
- **TWF TIP_SHOW_LIST:** Blendet das TWF-Fenster mit der Liste ein oder aus – wie /twf oder Linksklick auf den Minimap-Button.
- **Entscheidung:** offen

### Nur im Kampf zeigen  (`OT_LIST_WHEN` ↔ `TIP_COMBAT_ONLY + TIP_GROUP_ONLY + TIP_INSTANCE_ONLY`)
- **Buch:** Drei einzelne Haken, beliebig kombinierbar. Die Liste verschwindet, solange du *nicht im Kampf*, *in keiner Gruppe* oder *in keinem Dungeon oder Schlachtzug* bist. Nameplates, Ziel und Fokus bleiben davon unberührt.
- **TWF TIP_COMBAT_ONLY:** Blendet die Liste (TWF-Fenster) außerhalb des Kampfs aus. Nameplates und Leisten sind davon nicht betroffen.
- **TWF TIP_GROUP_ONLY:** Blendet die Liste (TWF-Fenster) aus, solange du in keiner Gruppe oder keinem Schlachtzug bist. Nameplates und Leisten sind davon nicht betroffen.
- **TWF TIP_INSTANCE_ONLY:** Blendet die Liste (TWF-Fenster) aus, solange du in keinem Dungeon und keinem Schlachtzug bist. Nameplates und Leisten sind davon nicht betroffen.
- **Entscheidung:** offen

### Aggro-% in der Liste  (`OT_LIST_THREAT` ↔ `TIP_LIST_THREAT`)
- **Buch:** Zeigt deine Aggro in % vorn in jeder Zeile.
- **TWF TIP_LIST_THREAT:** Zeigt deine Live-Aggro in % vorn in jeder Zeile, vor dem Ampelpunkt. Textfarbe = „Aggro-%-Farbe“ des Zustands (Reiter Nameplates). Leer, wenn das Spiel für diesen Gegner keinen Wert liefert.
- **Entscheidung:** offen

### Tank: Vorsprung statt Aggro-%  (`OT_LIST_LEAD` ↔ `TIP_LIST_LEAD`)
- **Buch:** Nur Tank-Modus und nur in einer Gruppe: Die Liste zeigt bei Gegnern, die du hältst, deinen Vorsprung statt der Aggro-%. Von Haus aus an.
- **TWF TIP_LIST_LEAD:** Tank-Modus: Die Liste zeigt bei jedem Mob, den du hältst, deinen Vorsprung vor dem Nächsten statt der Aggro-% (in einer Gruppe). Sonst die normalen Aggro-%.
- **Entscheidung:** offen

### Aktives Ziel hervorheben  (`OT_HIGHLIGHT` ↔ `TIP_HIGHLIGHT + TIP_HIGHLIGHT_COLOR`)
- **Buch:** Legt einen pulsierenden Rahmen um die Zeile deines Ziels. Die Farbe des Rahmens kannst du frei wählen.
- **TWF TIP_HIGHLIGHT:** Legt einen pulsierenden Rahmen um die Zeile deines aktuellen Ziels.
- **TWF TIP_HIGHLIGHT_COLOR:** Farbe des pulsierenden Rahmens um die Zeile deines aktuellen Ziels. Klicken, um eine Farbe zu wählen.
- **Entscheidung:** offen

### Min. Zeilen  (`OT_ROWS` ↔ `TIP_MIN_ROWS + TIP_MAX_ROWS`)
- **Buch:** Das Fenster ist immer mindestens so hoch wie Min., damit es nicht springt, und wächst bis Max. Die Gesamtzahl steht im Kopf.
- **TWF TIP_MIN_ROWS:** Das TWF-Fenster ist immer mindestens so hoch (Platz für so viele Gegner), damit es nicht bei jedem einzelnen Gegner springt.
- **TWF TIP_MAX_ROWS:** Bei mehr Gegnern wächst das Fenster nach unten bis zu so vielen Zeilen. Was darüber hinausgeht, wird abgeschnitten; die Gesamtzahl steht im Kopf.
- **Entscheidung:** offen

### Deckkraft  (`OT_LIST_LOOK` ↔ `TIP_BACKGROUND + TIP_SCALE`)
- **Buch:** Wie durchsichtig der Hintergrund ist und wie groß das Fenster.
- **TWF TIP_BACKGROUND:** Deckkraft des Hintergrunds vom TWF-Fenster.
- **TWF TIP_SCALE:** Größe des TWF-Fensters.
- **Entscheidung:** offen

### Testzeilen  (`OT_TEST_ROWS` ↔ `TIP_TEST`)
- **Buch:** Zeigt Beispielzeilen in voller Größe, damit du das Fenster ohne Kampf einrichten kannst.
- **TWF TIP_TEST:** Zeigt Beispielzeilen, damit du das Fenster ohne Kampf einrichten kannst. Das Fenster zeigt dabei seine volle Größe (Max. Zeilen).
- **Entscheidung:** offen

### Ziel aktivieren  (`OT_BAR_ON` ↔ `TIP_TARGET_BAR + TIP_FOCUS_BAR`)
- **Buch:** Zeigt die Aggro deiner Gruppe auf deinem Ziel bzw. deinem Fokus-Ziel.
- **TWF TIP_TARGET_BAR:** Zeigt die Aggro deiner Gruppe auf deinem aktuellen Ziel – als Mauer oder als klassisches Fenster (siehe Darstellung). Die Mauer zum Andocken nah an die Aktionsleiste oder die Fokus-Mauer ziehen.
- **TWF TIP_FOCUS_BAR:** Zeigt die Aggro deiner Gruppe auf deinem Fokus-Ziel – als Mauer oder als klassisches Fenster (siehe Darstellung). Die Mauer zum Andocken nah an die Aktionsleiste oder die Ziel-Mauer ziehen.
- **Entscheidung:** offen

### Darstellung  (`OT_BAR_STYLE` ↔ `TIP_BAR_STYLE`)
- **Buch:** *Mauer*: eine senkrechte Leiste mit deiner Gruppe als Symbole. *Klassisch*: ein Fenster mit einer Zeile pro Mitspieler, wer den Gegner hält, steht oben.
- **TWF TIP_BAR_STYLE:** Mauer: die senkrechte Leiste mit deiner Gruppe als Symbole. / Klassisch: ein Fenster wie die Liste, darin pro Gruppenmitglied eine Zeile mit seiner Aggro. Wer den Gegner hält, steht oben.
- **Entscheidung:** offen

### Nur im Kampf sichtbar  (`OT_BAR_WHEN` ↔ `TIP_BAR_COMBAT + TIP_BAR_GROUP + TIP_BAR_INSTANCE`)
- **Buch:** Drei einzelne Haken, wie bei der Liste. Die Anzeige erscheint nur, solange du im Kampf, in einer Gruppe oder in einem Dungeon oder Schlachtzug bist. Für Ziel und Fokus stellst du das getrennt ein.
- **TWF TIP_BAR_COMBAT:** An: Die Leiste erscheint nur, solange du im Kampf bist. Ist sie an die andere Leiste angedockt, rückt sie währenddessen an die Aktionsleiste.
- **TWF TIP_BAR_GROUP:** An: Die Leiste erscheint nur, solange du in einer Gruppe oder einem Schlachtzug bist.
- **TWF TIP_BAR_INSTANCE:** An: Die Anzeige erscheint nur, solange du in einem Dungeon oder Schlachtzug bist.
- **Entscheidung:** offen

### Deckkraft  (`OT_BAR_ALPHA` ↔ `TIP_BAR_ALPHA`)
- **Buch:** Wie durchsichtig die Anzeige samt Rahmen und Symbolen ist.
- **TWF TIP_BAR_ALPHA:** Wie durchsichtig die Leiste ist – samt Rahmen, Mauer und Symbolen.
- **Entscheidung:** offen

### Aggro-% anzeigen  (`OT_CLASSIC_THREAT` ↔ `TIP_CLASSIC_THREAT`)
- **Buch:** Zeigt rechts in jeder Zeile die Aggro des Mitspielers.
- **TWF TIP_CLASSIC_THREAT:** Zeigt rechts in jeder Zeile die Aggro des Mitspielers in %.
- **Entscheidung:** offen

### Vorsprung beim Halter  (`OT_CLASSIC_LEAD` ↔ `TIP_CLASSIC_LEAD`)
- **Buch:** Wer den Gegner hält, bekommt statt Aggro-% seinen Vorsprung vor dem Nächsten.
- **TWF TIP_CLASSIC_LEAD:** Wer den Gegner hält, bekommt statt seiner Aggro-% den Vorsprung vor dem Nächsten.
- **Entscheidung:** offen

### Begleiter auflisten  (`OT_CLASSIC_PETS` ↔ `TIP_CLASSIC_PETS`)
- **Buch:** Tiere von Jägern und Dämonen von Hexenmeistern bekommen eine eigene Zeile.
- **TWF TIP_CLASSIC_PETS:** Begleiter (z. B. Tiere von Jägern und Dämonen von Hexenmeistern) bekommen eine eigene Zeile.
- **Entscheidung:** offen

## 4. Einstellungsnamen im Fließtext (werden Platzhalter)

| Buch-Schlüssel | *Hervorhebung* | TWF-Schlüssel |
|---|---|---|
| LIST_ROLE_AUTO_P | Rolle mit Gruppenrolle synchronisieren | OPT_ROLE_SYNC |
| LIST_SIZE_LOOK | Deckkraft | ROW_ALPHA |
| LIST_SIZE_LOOK | Skalierung | MENU_SCALE |
| LIST_SIZE_TEST | Testzeilen | MENU_TEST |
| LIST_L_P | Problem | STATE_RED |
| LIST_R_P1 | Ziel | SEC_TARGET |
| LIST_R_COLORS | Rahmenfarbe Ziel | OPT_HIGHLIGHT_COLOR |
| LIST_R_TIP | Min. Zeilen | OPT_MIN_ROWS |
| LIST_R_TIP | Max. Zeilen | OPT_MAX_ROWS |
| LIST_ALL_P2 | Alle Gegner auflisten | MENU_SHOW_ALL |
| LIST_SYM_TIP | Aggro-Ziel anzeigen | OPT_SYMBOL_MARKS |
| PLATES_PRE_P3 | TWF-Nameplates | OPT_TWF_NAMEPLATES |
| PLATES_L_P | Farbe | ROW_COLOR |
| PLATES2_R_P | Ziel | SEC_TARGET |
| PLATES2_R_TIP | Nameplates | TAB_NAMEPLATES |
| PLATES2_R_TIP | Deckkraft | ROW_ALPHA |
| PLATES2_R_TIP | Deckkraft: hinter Wänden | OPT_ALPHA_OCCLUDED |
| PLATES2_R_TIP | Deckkraft: Ziel | OPT_ALPHA_TARGET |
| WARN_L_LIST | Warnton | MENU_SOUND |
| WARN_L_LIST | Bildschirmrand | OPT_EDGE_FLASH |
| WARN_WHERE_P | Allgemein | TAB_GENERAL |
| WARN_WHERE_P | Warnung | SEC_ALERT |
| WARN_PAL_WHERE | Allgemein | TAB_GENERAL |
| WARN_PAL_WHERE | Klassenfähigkeiten | SEC_CLASS |
| WARN_PAL_WHERE | Paladin | OPT_PALADIN_RF |
| TANK_R_SETTINGS | Tank: Vorsprung statt Aggro-% | OPT_LIST_LEAD |
| TANK_R_SETTINGS | Liste | SEC_LIST |
| HEAL_R_P1 | Farben für alle Modi gleich | OPT_PLATE_SHARED |
| HEAL_R_TIP | Rolle mit Gruppenrolle synchronisieren | OPT_ROLE_SYNC |
| CUSTOM_NEEDS_PLATES | TWF-Nameplates | OPT_TWF_NAMEPLATES |
| CUSTOM_STATES_P | Anderer Tank | STATE_BROWN |
| CUSTOM_STATES_P | Ziehst vom Tank | STATE_PULL |
