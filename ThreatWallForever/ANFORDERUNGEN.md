# Threat Wall Forever — Anforderungen, Ideen & Stand

Stand 2026-10-19: **0.5 fertig gebaut** (alle Tests bestanden, Paket + Patchnotes + Beschreibung fertig), Upload bei CurseForge durch den Nutzer; danach TOC → 0.6-dev. Im Spiel heißt das Addon „Threat Wall Forever“, intern (Ordner, Code) „ThreatWallForever“.

**Regel:** Nur was der Nutzer **klar als Anforderung angibt**, steht in Teil 2. Details, die Claude innerhalb einer Anforderung ergänzt hat, sind mit *(Vorschlag Claude, offen)* markiert, bis der Nutzer sie bestätigt. Alles, worüber wir nur reden oder was Claude vorschlägt, steht in Teil 3 als Idee. Aus einer Idee wird erst dann eine Anforderung, wenn der Nutzer das ausdrücklich sagt.

**Aufbau:** Teil 1 Offene Punkte · Teil 2 Beschlossene Anforderungen (F … AG, in Reihenfolge) · Teil 3 Ideen · Teil 4 Bugs · Teil 5 Veröffentlichungen · Teil 6 Archiv (ersetzte/zurückgenommene Anforderungen, frühe Ideen).

# Teil 1 — Offene Punkte

## ToDo nächste Sitzung
- **Mauer überarbeiten, ggf. komplett neu bauen** (Nutzer 2026-11-15: „sollten uns die Mauer noch mal anschauen und ggf. komplett neu machen“). Anlass: Spieler-Meldung, Ziel-Mauer bei kleinster UI-Skalierung verzerrt. Stand der Untersuchung (Werte vom Melder, nicht vom Nutzer):
  - UI-Skalierung 64 %, UI-Höhe 1181. Debug: Leisten nach 3/8/15 s immer 36 x 450 → Messzeitpunkt (Fix 0.5.1) ist **nicht** die Ursache.
  - `MultiBarRightButton1` und `…12` beide oben 108 / unten 63 → seine Seitenleiste steht waagerecht, TWF nimmt den Ersatzweg (`SKIN_SOURCES`). Knopf sichtbar, Leiste an, Grafik `ui-hud-actionbar-iconframe-addrow` (wie beim Nutzer).
  - Verzerrung wandert mit der Mauer (Mauer in Bildmitte gezogen + `/reload` → bleibt) → kommt von TWF, nicht vom Chat.
  - Test per `/run`: Slice-Ränder 14 → 8 ändert das Bild deutlich (Knopf-Umriss weg, dafür unten eingeschnürt, Mauer ragt unten heraus; Nutzer: „verschlimmbessert“). → Ursache liegt im Neun-Teile-Strecken der geliehenen Knopfgrafik (`applySkin`, feste `SKIN_SLICE` = 14); `addrow`-Grafik ist unten nicht symmetrisch, bei kleiner Skalierung werden die Ecken relativ größer.
  - Besprochene Wege (nichts entschieden): A Rahmengrafik mit UI-Skalierung umrechnen; B bei kleiner Skalierung schlichter runder Ersatzrahmen. Nutzer will stattdessen die Mauer grundsätzlich neu anschauen (z. B. eigener Rahmen statt geliehener Blizzard-Knopfgrafik).
  - Verwandt: Bug B4 (Bartender), Fix 0.5.1 (Rahmen nach Spielstart verzerrt).
- ✅ **Nächste Version = 0.5.2**, TOC steht auf `0.5.2-dev` (Nutzer 2026-10-19). Rahmen-Fix eingetragen als `NEWS_0_5_2_FIXED` (Neuigkeiten), Version `0.5.2` in `C.NEWS.VERSIONS`.
- Rahmen-Fix beobachten (mehrere echte Spielstarts, ~15 s warten); beim Abschluss Patchnotes 0.5.2 + `DATES` in `changelog-bauen.py` + Changelog neu bauen.
- Push auf GitHub (auf „push“).
- **Titan-Panel-Anbindung** (Nutzer-Wunsch, noch nicht geplant): TWF als Titan-Plugin, damit Aggro-Infos in der Titan-Leiste stehen können. Vorbild: `WaffenFaehigkeit` (eigenes Addon im Repo, Titan-Button mit `TitanPanelComboTemplate`, Abhängigkeit `Titan`). Vorher klären, was genau in die Leiste soll.

## Leisten (AC) – noch nicht umgesetzt
- Checkbox Rolle/Klasse in den Einstellungen (bisher nur Klick auf den Halter).
- Checkbox % an den Symbolen.
- Schlachtzug (raid1–40 auf dem Turm).

## Konkurrenzvergleich (neu bewertet 2026-10-18)
- TWF 0.5 ist das breiteste „Problem-zuerst“-Addon: Aggro auf allen Gegnern, Problem-Liste, Gruppen-Mauern (auch mit geheimen Werten) und Schlachtzugsymbole im Kampf – letztere beiden hat derzeit kein anderes. ForeverThreat bleibt stärker bei klassischer Omen-Tabelle, Profilen (I17) und Begleiter-Bedrohung (I13); NKThreat hat den größten Umfang, blendet in Instanzen aber Nameplates aus. Lücken TWF: Gruppentests der Mauern, Profile, Pet in der Ampel, Schlachtzug auf den Mauern, Bekanntheit (Beschreibung soll Alleinstellungsmerkmale nach vorn stellen).

## Testergebnisse Gruppe/Instanz 0.5
- 2026-10-19: **#15 Instanz bestanden** – Trash und **Boss** („läuft alles, wie es soll“, „Boss ist auch i. O.“). **Damit alle Pflichttests für 0.5 bestanden**; nur #17 (Leisten nach echtem Spielstart) wird beobachtet.
- 2026-10-19: **#8–#13 bestanden** (Gruppe): Mitspieler auf dem Turm und wandern mit, Vorsprung oben, Aggro-Wechsel rückt nach oben, Goldring blinkt ab 85 % rot, Tooltip live, Rollensymbol des Halters in der Liste.
- 2026-10-19: **#16 bestanden** (Versionscheck sendet bei „0.5-dev“ beim Gruppenbeitritt nichts).
- 2026-10-19: **#14 bestanden** („Nur in einer Gruppe sichtbar/zeigen“: in der Gruppe erscheinen Mauern und Liste).

## Konkurrenzabgleich 2026-10-19 (CurseForge-Seiten gelesen, nichts selbst getestet)
- **ForeverThreat** (Hauptprojekt, ~29.900 DL, v1.6.10 vom 18.10.): jetzt **Ziel oder Fokus** als Quelle, Raid-Top-X, Modi Auto/Tank/DD/Heal, Warnungen, Profile Export/Import, Testmodus, DE/EN/**ES neu**, LibDBIcon. Keine Nameplates, keine Schlachtzugsymbole.
- **ForeverThreat** (zweites Projekt, 334 DL, 0.2.6): Pet-Bedrohung, Rollen-/Klassensymbole, Party/Raid-Sync, benannte Profile mit Prüfung.
- **Forever: Threat (Plates & Bar)** (1.731 DL, 1.2.0 vom 16.10.): Balken unter der Mana-Leiste, Tank-Vorsprung, Nameplate-Ränder, Multi-Target, **automatische Tank-Erkennung** (Gruppenrolle, Raid-Maintank, Fähigkeiten), Nah-/Fernkampf-Schwellen.
- **ThreatLedger** (15 DL, 05.10.): sehr viele Funktionen – **Zeit bis zum Ziehen** (Bedrohung/s), **roter Bildschirmrand**, Multi-Mob-Fenster, Nameplate-Ränder, Kampf-Zusammenfassung, Nano-Balken, Gruppenchat-Ansagen, Pet, Fokus.
- **Sexy Nameplates** (221 DL, 17.10.): Bedrohung + **wer den Mob hält** an jeder Nameplate (auch in Dungeons), Auto-Modus, EN/RU.
- **NKThreat**: kein Forever-Port gefunden (Classic Era/TBC/MoP).
- **TWF 0.5.1** (91 DL): weiter allein mit **Schlachtzugsymbolen im Kampf** und der **Gruppen-Mauer** (Positionen trotz geheimer Werte), Problem-Liste, Optik pro Zustand mit Vorschau, Neuigkeiten + Versionshinweis, 4 Sprachen. Nicht mehr allein: Bedrohung auf allen Nameplates (Sexy Nameplates, ThreatLedger), Fokus als Quelle (ForeverThreat).
- **Lücken TWF** (Ideen, nicht beschlossen): Zeit bis zum Ziehen, Bildschirmrand-Warnung (I10), Schlachtzug auf den Mauern (AC), Profile (I17), Pet in der Ampel (I13), automatische Tank-Erkennung (Raid-Maintank), Kampf-Zusammenfassung.
- **Auffällig:** Die **Kurzbeschreibung (Summary) auf CurseForge ist noch die alte** – neue Fassung steht bereit.

## Konkurrenzabgleich 2026-11-08 (Patchnotes auf CurseForge seit 19./20.10., nichts getestet)
- **NKThreat** 2.17.2 → **2.19.1** (sehr aktiv): 2.18 eigenes **Gegner-Fenster** (eine Zeile je Gegner, Sortierung/Filter – wie unsere Liste), Bedrohungs-Abzeichen an **Einheitenfenstern**, eigene Nameplate-Farbe für DD/Heiler mit Aggro, Mana-Gegner blau färben, **Versions-Fenster** `/nkt versions` (wer in Gruppe/Gilde welche Version hat). 2.19 **Zeit-bis-Aggro-Spalte (ETA)** je Spieler und für den Halter, „Spark“ am Balkenende, **Native-Theme** im Stil von Blizzards Schadensmesser (neuer Standard), **Zauberleisten-Look** für Ziel/Fokus-Balken (haben wir schon), „Neu in 2.19“-Fenster; Fixes: Boss-Werte blieben hängen, Warnung bei gesperrten Zahlen über den Status des Halters, TPS-Verlauf beim Zielwechsel.
- **ThreatClassic2** 2.75 → **2.77**: TPS-Ersatz, wenn GUIDs gesperrt; Fix beim Abfragen von **Zorn der Gerechtigkeit** auf Schlachtfeldern (haben also auch eine Zorn-Prüfung).
- **Threat Display** 2.2.0 → **2.4.2** (12 Versionen): 2.2.4 große Zahlen abgekürzt (+12.3K); 2.3 Stile Balken/Karte, frei platzierbar, optional Bedrohung an allen Nameplates, Warn-Animation Blinken/Pulsieren, **Bildschirmrand-Blitz** (wie unser AK); 2.4 Versatz-Regler und Position „über dem Namen“ an Nameplates, Zahl in dunklem Kästchen; 2.4.1 Links „Fehler melden/Feedback“.
- **ThreatMeter** 0.7.4 → **0.7.6**: Fenster rasten an Blizzards **Schadensmesser** an, Bearbeitungsmodus-Griffe für Fenster 2/3.
- **Forever Threat** → **1.24** (25.10.): Standard-Deckkraft 50 % passend zum Schadensmesser; Hinweistext ausblendbar.
- **ThreatPlates** → 13.3.6: nur allgemeine Nameplate-Fixes, nichts zu Bedrohung.
- **Einordnung für TWF** *(Claude, keine Anforderung)*: Bildschirmrand, Warnton-Auswahl, Zorn-Erinnerung, Neuigkeiten-Fenster, Zauberleisten-Look haben wir. Neu bei anderen: Zeit bis Aggro (= unsere I20), Versions-Übersicht (würde bei B5 helfen), Andocken an Blizzards Schadensmesser, Abzeichen an Einheitenfenstern, große Zahlen abkürzen.

## Konkurrenzabgleich 2026-11-09 (CurseForge-Seiten, nichts getestet)
- **ForeverThreat** (Loyftwa, ~98.400 DL, stark gewachsen) 1.6.10 → **1.7.3** (9.11.): 1.7.x bringt **TPS**, **Zeit bis Aggro**, **Raid-Tank-Ansicht** und einen **sicheren Spott-Knopf** (Klick = Spott); 1.7.2 zeigt darauf das Spott-Icon der Klasse mit Abklingzeit-Uhr in Sekunden. Sprachen jetzt DE/EN/ES/FR/KO. Changelogs zu 1.7.0/1.7.1/1.7.3 nicht lesbar.
- **BlizzThreatPlates-Forever** (neu im Blick, ~61.500 DL, 1.4.12 vom 8.11.): Prozent + **Differenz zum Stärksten** an allen Nameplates (nicht anvisierte als Schnappschuss mit *), **Ziel des Gegners** am Namensschild, Farben je Dungeon/Raid und Tank/DD, blinkender Rahmen bei Aggroverlust auf Nicht-Ziel, Plater/Platynator-Modus.
- **Forever: Threat (Plates & Bar)** (~4.500 DL) 1.2.0 → **1.3.0** (8.11.): Changelog nicht lesbar; hat eine **lila Farbe „anderer Tank hat übernommen“** (wie unser Braun).
- **ForeverThreat** (iThomthi, ~4.800 DL) 0.2.6 → **0.3.6** (9.11.): Pet + Besitzer, Sync, Profile, `/ft version`.
- **Forever Simple Threat** (neu im Blick, ~2.600 DL, 0.14.2): kleines Gruppenfenster, „unsorted“ wenn Werte gesperrt.
- **ThreatSignal/ThreatMaster** (nur Retail, 23 DL): Tank-Farbe „anderer Tank“, Rahmen am **Gruppenfenster** des Spielers mit Aggro, **Maus-über-Gruppenfenster-Spott**.
- Unverändert seit 08.11.: NKThreat 2.19.1, ThreatClassic2 2.77, Threat Display 2.4.2.
- **Einordnung für TWF** *(Claude, keine Anforderung)*: Spott wird zum Trend (ForeverThreat-Knopf, ThreatSignal) → I12 gewinnt an Gewicht; Zeit bis Aggro haben jetzt NKThreat und ForeverThreat (I20). „Anderer Tank“ haben jetzt auch Plates & Bar und BlizzThreatPlates (Tank-Paletten) – TWF dort nicht mehr allein, weiter allein: Schlachtzugsymbole im Kampf, Gruppen-Mauer, Klassen-Erinnerungen.

## Konkurrenzabgleich 2026-11-28 (Changelogs auf CurseForge seit 09.11., nichts getestet)
- **Downloads:** ForeverThreat (Loyftwa) ~98.400 → **~429.000**; BlizzThreatPlates-Forever ~61.500 → ~207.000; NKThreat ~145.000; ThreatClassic2 (Forever-Datei 2.78 allein ~113.000); Forever Simple Threat ~8.100; ForeverThreat (iThomthi) ~11.700; Forever: Threat (Plates & Bar) ~8.000 (seit 08.11. kein Update). **TWF ~5.000.**
- **ForeverThreat (Loyftwa)** 1.7.3 → **1.16.1** (27.11., ~20 Versionen, fast täglich): Warnung „Zeit bis Aggro“ (`AGGRO IN 4.2s!`, Schwelle einstellbar), eigene Hoch-Bedrohungs-Schwelle, **Tank-Vorsprung-Warnung** (1–15 s), verschiedene Töne je Lage, **Töne solo standardmäßig aus**, eigener Lautstärkeregler (Standard 35 %, Kanal Effekte statt Master), Raid-Ansicht **„Tanks + Gefahr“** + Vorlagen Dungeon-Tank/Raid-Tank/Raid-DD, neues Fenster im Blizzard-Schadensmesser-Stil mit Klassensymbolen, **Aggro-Krone** am Halter, **Tank-Serie** („Streak 1:24 / Best 3:51“), Top-3-Rennen (#1–#3), Spaß-Meldungen ab 97/99 % („One crit away…“), **Sitzungs-Statistik** (Aggro verloren/gewonnen, Tankwechsel, längster Vorsprung, knappste Zeit bis Aggro) + kopierbare Zusammenfassung, **benannte Profile** (10 Stück) neben Export/Import, **Bedrohungs-Spitzen** („SPIKE“) und Markierungen 80/90/100 % im Balken, **Tankwechsel-Hilfe** (ALT/NEU-Kennzeichen 4 s nach Spott), Taint-Fix der Blizzard-Einstellungen (`IsUserOAuthed`), Sprachen jetzt auch RU (6).
- **NKThreat** 2.19.1 → **2.20.1** (25.11.): 2.19.2 Tank-/DD-Vorlagen der Gegnerliste sortieren wirklich verschieden (Tank: Mobs nicht auf mir zuerst, Bosse/Elite vorn), Hinweis „Differenz/Wert nur fürs Ziel, nicht gegen Bosse in Instanzen“, falscher „Spott fehlgeschlagen“ beim Zielwechsel behoben; 2.19.3 Fehlerflut „arithmetic on local 'width' (a secret number value)“ an Abzeichen/Nameplates behoben (= unsere REGEL 20a); 2.20.0 **Töne ohne Gruppe jetzt stumm**, „Warnungen zeigen: immer / Gruppe / nur Schlachtzug“, Warnung nach **Zeit bis Aggro** und nach **Tank-Vorsprung**, Ton bei Aggro gewonnen/verloren, Segen-der-Rettung-Prüfung beim Bereitschaftscheck (auf Forever aus), automatische Rolle nutzt jetzt Maintank-Markierung; 2.20.1 **Hinweis, wenn Gegner-Nameplates aus sind** (Chat, Popup „Einschalten“, Streifen in der Liste) – haben wir seit 0.1 (Hint.lua).
- **BlizzThreatPlates-Forever** 1.4.12 → **1.4.17.5** (28.11.): **Profile speichern/laden/teilen per Code**, **Quick Edit (Beta)**: Elemente der Nameplate ziehen/skalieren mit Vorschau, Raster, Einrasten; Threat-Layouts Modern/Klassisch, Prozent jetzt überall die eigene Bedrohung; Rahmenbreite Ziel/Nicht-Ziel getrennt, Farben Off-Tank; Warnung zeigt „!!“ statt %; Abstände Nameplates (CVars, waagerecht/senkrecht, wie unser AQ), eigene Größen in Instanzen, Elite-Markierung, Dungeon-Quest-Färbung, Debuff-/CC-Layouts; viele Hotfixes (zuletzt fremde Debuffs sichtbar).
- **Threat Display** 2.4.2 → **2.14.0** (~15 Versionen): Einstellungen mit **Live-Vorschau** (Übungspuppe, Lagen Sicher/Knapp/Zieht/Tankt/verliert/Boss gesperrt, Regler 0–130 %, Auto-Abspielen, Einstellung beim Zeigen golden hervorgehoben), Vorlagen Klassik/Minimal/Fett/Tank/Heiler, Ton-Bereich mit Voreinstellungen Stumm/Dezent/Klar und „höchstens alle N s“, stumm in Schlachtfeldern/Zwischensequenzen, solo standardmäßig ausgeblendet; für Tanks **„Lose: 2 Mobs“-Zähler**, **„Vorsprung verloren“** (< 110 %), **„Mobs, die dich brauchen“** = pulsierender roter Rahmen an Nameplates; Bedrohungsfarben auf Nameplate-Balken (Tank eigene Farbe für anderen Tank), **„Kein Ziel“-Warnung** im Kampf, Anzeige als Reiter über dem Zielrahmen.
- **ThreatClassic2** 2.77 → **2.79** (27.11.): zugewiesene Tank-Rolle für die Tank-Erkennung, lange Namen kürzen.
- **ThreatMeter** 0.7.6 → 0.7.7 (20.11., kein Inhalt im Changelog). **ForeverThreat (iThomthi)** 0.3.6 → 0.3.9-beta1: **Tank Guard** (Warnrahmen an Blizzard-Nameplates), Tank-Erkennung über Maintank/Rolle/Verteidigungshaltung/Bärform, Tank-Töne getrennt von DD-Tönen, kyrillische Namen + Umschrift, in Schlachtfeldern ganz pausiert. **Forever Simple Threat** 0.14.2 → 0.17.0: Minimap-Knopf, ganze Namen, Schalter „in Schlachtfeldern zeigen“.
- **Neu im Blick:** **Brentagon** (Azarill, ~4.100 DL, 2.8.3 vom 24.11.): Blizzard-Nameplates grün/gelb/rot nach Aggro, Klassenfarben-Namen zeigen, wer zieht und wer getroffen wird („Loose: > YOU“), Ziel-Umriss, optionale Liste, LibDBIcon, „Meine Rolle: immer Tank“, **Tank automatisch über Haltung/Form**, wenn keine Rollen vergeben – inhaltlich am nächsten an TWF. **Threat Box** (Vatik, ~1.400 DL, 0.1.1): % in einem Kästchen im Stil des Stufen-Kästchens, füllt sich, Tank-Farben umgekehrt, wer Aggro hat, **Pet-Bedrohung**, per Maus auf einer Nameplate-Vorschau platzierbar. **Threat Board** (Macarin, 18 Versionen seit 11.11.): Gegner-Tafel für Tanks, DD/Heal-Modus, Ton beim Verlieren, tote Mobs grau/entfernt, Ultra-Leicht-Modus. **Reach** (1.0.0, 25.11.): Aggro-Radius je Mob vor dem Pull. Ältere Neue: Aggro Gauge, BetterThreatMeter (Bildschirmrand, Ton), Forever Nameplates+, Yes Plater!, Tepiuz Threat, Threat Percent Plate.
- **Einordnung für TWF** *(Claude, keine Anforderung)*:
  - **Allgemeiner Trend:** Warntöne solo aus (ForeverThreat, NKThreat, Threat Display, Threat Board) – TWF hat dafür AL „Warnung nur in Gruppe“, Standard aber **aus** (`alertGroupOnly = false`) → TWF warnt solo, die anderen schweigen dort inzwischen. Tank-Erkennung ohne Gruppenrolle (Haltung/Form/Maintank: Brentagon, iThomthi, TC2) – TWF nutzt nur `UnitGroupRolesAssigned`. **Schlachtfelder** pausieren/ausblenden (iThomthi, Simple Threat, Threat Display).
  - **Warnung „Tank-Vorsprung schmilzt“** haben jetzt ForeverThreat, NKThreat und Threat Display – TWF zeigt den Vorsprung, warnt aber nicht eigens (würde zu `UnitThreatLeadSituation` passen, s. Code-Analyse). Zeit bis Aggro (I20) ist bei ForeverThreat/NKThreat Standard.
  - **„Problem zuerst“ nicht mehr allein:** Threat Display („Lose: 2 Mobs“, „Mobs, die dich brauchen“), NKThreat-Tank-Vorlage und Brentagon („Loose: > YOU“) zeigen jetzt ebenfalls nur/zuerst die Problem-Mobs. Weiter allein bei TWF: Gruppen-Mauer, Schlachtzugsymbole im Kampf, Kompendium, Klassen-Erinnerungen (Zorn).
  - **Bedienung:** Live-Vorschau in den Einstellungen (Threat Display) und Ziehen auf der Nameplate (BlizzThreatPlates Quick Edit, Threat Box) – TWF hat Vorschau-Balken (AE) und Abstands-Vorschau (AQ). Profile (I17) haben inzwischen fast alle großen.
  - **Spielspaß/Bindung:** ForeverThreat setzt stark auf Statistik, Serie, Krone, Spaß-Meldungen – nichts davon bei TWF.

## Raid-Paket – Vorschlag 2026-11-28 (Nutzer: „wir müssen für den Raid gute Sachen einbauen“, „merk dir das alles“; **nichts beschlossen**, Raids öffnen 9.12.)
- **Grundlagen:** Mauer im Schlachtzug (AC-Rest „raid1–40 auf dem Turm“; Liste kennt Raid schon über `ns.candidateUnits`), Raid-Tempo (Abfrage 10er 0,2 s … 40er 0,35 s, Ereignisse bündeln – aus Code-Analyse 2026-10-20), Tank-Erkennung I43 (Raids oft ohne Rollen, aber mit Maintank).
- **Funktionen (Reihenfolge Claude):** 1 Raidleiter-Fenster I44 · 2 Tank-Vorsprung als Stufe I40 · 3 Aggro des zweiten Tanks I37 / Raidleiter-Mauer I54 · 4 Bereitschaftscheck I51 · 5 Tank-Zuordnung per Symbol I52 · 6 Aggro-Rückblick I50.
- **Einschätzung Claude:** bis 9.12. realistisch Grundlagen + 1–3; 4–6 später.
- **Tests vorher (am besten 10er-Raid):** `UnitThreatSituation("raidN","nameplateM")` in Raid-Instanz und gegen Bosse lesbar? (1–3) · `UnitThreatLeadSituation` über Nameplates (2, Testzeile bei I40) · Addon-Nachrichten im Instanzkampf (`/run print(C_ChatInfo.SendAddonMessage("TWF","T:1","PARTY"))`; vor/nach dem Kampf gehen sie sicher) (5, 6) · Leistung bei 40 Spielern + vielen Nameplates.
- **Addon-Austausch im Raid (Klärung 2026-11-28):** `SendAddonMessage` an RAID geht (TWF nutzt es schon beim Versionscheck), laut NKThreat aber **im Instanzkampf gesperrt** (selbst noch nicht getestet); Blizzard-Drossel, max. 255 Zeichen. I44 braucht keinen Austausch (jedes TWF fragt selbst ab).
- **Recherche-Ergebnis Raidleiter:** kein eigenes Aggro-Werkzeug für Raidleiter gefunden; Teile bei AGRO/NKThreat (Aggro-/Spott-Ansagen im Chat), ForeverThreat („Tanks + Gefahr“ nur Ziel/Fokus), RaiderCheck/SecretChecklist (Verbrauchsgüter, Ausrüstung – keine Aggro).

## Code-Analyse fremder Threat-Addons 2026-10-20 (Stand gemerkt, später weiter)
Kopien in `X:\Claude Workspace\addon-analyse\2026-10-20\` (nur gelesen, nichts übernommen, nicht im Repo, nichts im Spiel getestet): ForeverThreat 1.6.10, NKThreat 2.17.1, ThreatClassic2 2.75, ThreatDisplay 2.2.1, ThreatMeter 0.7.4, TidyPlates_ThreatPlates 13.3.1.
- **Neue Spielfunktionen:**
  - `C_Secrets.ShouldUnitThreatValuesBeSecret(einheit, mob)` / `ShouldUnitThreatStateBeSecret` (NKThreat, ThreatDisplay): vorab fragen, ob gesperrt. Laut beiden: Zahlen gegen normale Mobs lesbar, nur bei manchen Bossen gesperrt. ThreatClassic2 rechnet ohne Prüfung mit allen Gruppenwerten am Ziel → starker Hinweis, dass lesbar.
  - `UnitThreatLeadSituation(einheit, mob)` (NKThreat): Tank-Vorsprung als Stufe 0–3 (0 bequem … 3 gleich weg), **lesbar auch bei gesperrten Zahlen** → Tank-Alarm/Farbe an Mauer-Kopf, Nameplates, Liste.
  - `C_CurveUtil.EvaluateColorValueFromBoolean` (NKThreat, ThreatPlates): Farbe aus gesperrtem Ja/Nein. Zahlen-Kurven nehmen laut NKThreat keine gesperrten Werte von Addons → I1 endgültig tot.
- **Algorithmen:**
  - Sortierung in Stufen (ThreatMeter, ForeverThreat): Ziel des Mobs > hält Aggro > Status ≥ 2 > Status 1 > Rohwert > % > Status; ThreatMeter nimmt den besten Wert, der bei allen Zeilen lesbar ist (= unser Weg C).
  - Zeit bis zum Ziehen (ThreatClassic2, NKThreat): BpS über die ersten 4 s gemittelt, danach gleitender Mittelwert, läuft bei Stillstand aus; `Sekunden = fehlende Bedrohung / (meine BpS − Tank-BpS × 1,1 bzw. 1,3)`, ab 100 s ausblenden. Nur Ziel/Fokus.
  - Spott (ForeverThreat): `UNIT_SPELLCAST_SUCCEEDED` + Spott-ID-Liste (Retail-IDs, Forever-IDs selbst prüfen), nur wenn Ziel-GUID des Zaubernden = beobachteter Mob, Tank-Wechsel-Fenster 2,5 s (bestätigt I12 Weg A).
  - Bildschirm-Blitz (ThreatDisplay): Vollbild-Fläche rot 30 %, blendet in 0,5 s aus (Vorlage I10). Zähler „Pulling: 2 Mobs“ über alle Nameplates, Status 1 als Ersatz.
  - Raid-Tempo (ForeverThreat): Abfrage 10er 0,2 s … 40er 0,35 s; `UNIT_THREAT_*`-Ereignisse zu einem Durchlauf zusammengefasst (vor Raid-Öffnung 9.12. wichtig).
- **Kleinere Funktionen:** Heiler-Modus mit früheren Warnstufen 60/75/90 % (ForeverThreat); Chat-Hinweis „Aggro → Name“ (ForeverThreat); Tank-Warnung, wenn jemand nahe kommt (ThreatClassic2); Profile mit Export überall (bestätigt I17); `## AllowLoadGameType: camelot` bzw. `_Camelot.toc` (ForeverThreat, ThreatMeter; „camelot“ = interner Name von Forever).
- **TWF vorne:** Schlachtzugsymbole im Kampf (ThreatPlates hat es auskommentiert); „anderer Tank“ auf Forever (ThreatPlates schaltet es ab); Gruppen-Rangfolge mit gesperrten Werten (Balken-Trick der Mauer, sonst niemand).
- **Offener Vorschlag (Nutzer noch nicht entschieden):** (1) `C_Secrets`/`UnitThreatLeadSituation` in den Solo-Test bei AI; (2) I20 Zeit bis zum Ziehen; (3) I21 Übersetzen über CurseForge; (4) I10 um Blitz + Zähler ergänzen; (5) I12 um ForeverThreat-Ablauf ergänzen; (6) Prüfpunkt Spielstart: `AllowLoadGameType: camelot` und Raid-Tempo vor 9.12.

## Tests für die Klassik-Liste (AI, Konzeptphase)
- **Solo, normaler Mob im Ziel (draußen und im Kampf):** `/run print("Werte geheim:",C_Secrets.ShouldUnitThreatValuesBeSecret("player","target"),"Fokus:",UnitExists("focus") and C_Secrets.ShouldUnitThreatValuesBeSecret("player","focus"),"Lead:",UnitThreatLeadSituation and "JA" or "nein")` → `false` = lesbar.
  - ✅ **Ergebnis 2026-11-06 (solo, draußen, im Kampf, Ziel + Fokus auf zwei Mobs):** `false`, `false`, `JA` → eigene Werte gegen Ziel und Fokus **lesbar**, `UnitThreatLeadSituation` vorhanden.
  - ✅ **Gruppe, Instanz und Bosse 2026-11-06:** Klassik-Fenster „lief wunderbar“ (Nutzer). Tests für AI damit abgeschlossen.
- **Gruppe:** dasselbe mit `"party1"` statt `"player"`, einmal an einem **Boss**. Alternativ `/threat debug` (Forever Threat) – zeigt pro Einheit SECRET oder Wert.
- **Gruppe, Dungeon, mitten im Kampf:** `/run print(C_ChatInfo.SendAddonMessage("TWF","T:1","PARTY"))` → 0/true = Sync möglich, sonst gesperrt.

## Tests, die eine Gruppe brauchen
- I12 Spott: Zauber-Nummer der Mitspieler lesbar? (Testzeile bei I12)
- Balken-Trick mit Mitspieler-Werten über Nameplates (Grundlage Mauer-Ansicht, I4).

## Prüfen zum Spielstart WoW Forever (5.11.2026, 0:00 MEZ)
Recherche 2026-10-19 (Entwicklernotizen bis 16.10., Foren, Addon-Seiten): Gesperrte Werte bleiben (Blizzard-UI-Team bestätigt), keine Änderungen an Addon-API, Schlachtzugsymbolen, Fokus oder Addon-Nachrichten angekündigt. TWF nutzt weder Kampflog noch Secure Snippets noch `WOW_PROJECT_ID`.
- **Interface-Nummer:** TOC hat seit 2026-10-20 `16001, 16002` (ForeverThreat 1.6.10 trägt 16002 schon ein). ✅ **Geprüft 2026-11-05:** Start-Client 1.60.1.70790 meldet Interface **16001** → passt. 16002 auf Wunsch des Nutzers für 0.5.2 wieder entfernt (TOC nur `16001`). Ändert der Start-Client die Nummer, steht TWF als „veraltet“ → Nummer anpassen, neu hochladen.
- **Nameplate-Sichtweite:** seit 16.10. sind Nameplates von Gegnern deutlich über/unter dir erst aus kürzerer Entfernung sichtbar → Liste/Mauer sehen solche Mobs später. Prüfen, ob das stört.
- **Aktionsleisten:** neue Option „Kompakte Aktionsleiste“, Einstellungen jetzt im Bearbeitungsmodus, eigene Gamepad-Leisten → prüfen, ob die Mauern richtig andocken bzw. der Ersatz-Platz am rechten Rand greift.
- Am Rande: Blizzard hat eine eigene einfache „Aggro-Anzeige“ (Optionen, Suche „Threat“) – evtl. Werbeargument „mehr als Blizzards Aggro-Anzeige“.


## Version 0.8 — fertig gebaut 2026-11-20 (Upload bei CurseForge durch den Nutzer)
- **Release vorbereitet 2026-11-20 (Nutzer: „spricht etwas dagegen, dass du alles committest und für Release vorbereitest?“):** TOC `0.8`; vorher englische Texte: ” “ → ' (Spielschrift kann ” nicht), Pfeil → in den Stapel-Tooltips → > (4 Sprachen); `release/ThreatWallForever-0.8-patchnotes.html` (4 Sprachen, mit ⚠️ Neustart-Hinweis) und oben in `PATCHNOTES.html`; Changelog neu gebaut (10 Versionen); Paket `release/ThreatWallForever-0.8.zip` (36 Dateien inkl. `Media/`, identisch mit dem getesteten Spielordner); Commit `758d3e9` + Tag `twf-v0.8`, **gepusht 2026-11-20**. Für CurseForge vorgeschlagen (Nutzer ändert selbst): Name „Threat Wall Forever - Threat Meter, Threat Nameplates & Aggro Warning for Tanks, DPS & Healers“, Summary siehe Abschnitt „CurseForge 0.8“. Nächstes `-dev` nur auf Ansage.
- Bisher in 0.8-dev: Textfixes B7, B9, B11 (4 Sprachen); Patchnotes-Zeile 0.5 „Was ist neu?“ neu formuliert (4 Sprachen).
- **Neuer Name online 2026-11-20** („Threat Wall Forever - Threat Meter, Threat Nameplates & Aggro Warning for Tanks, DPS & Healers“), Suche danach: aggro warning 1., threat 2., threat meter 2., threat nameplates 2. (vorher nicht Top 50), aggro meter 2., aggro 3., forever threat 3., tank 11. (vorher nicht Top 50), healer 14., dps 18. Summary auf CurseForge noch die alte.
- **CurseForge 0.8 (2026-11-20, Nutzer: „Beschreibung nicht viel anders, Keywords prüfen“):** CURSEFORGE-BESCHREIBUNG.html in 4 Sprachen knapp ergänzt (Stichpunkt Kompendium, Halbsatz Stapeln, „So geht's los“: Linksklick Kompendium / `/twf buch`). Suche geprüft (Relevanz, Forever-Projekte): threat ≈3., threat meter ≈3., aggro ≈3., aggro meter ≈2., forever threat ≈4.; **nicht in Top 50: „threat nameplates“, „tank“, „aggro warning“**. Konkurrenz trägt die Suchbegriffe im **Projektnamen** (z. B. NKThreat „Threat Meter & Threat Nameplates, … Aggro Alerts“). Vorschlag (Nutzer entscheidet, ändert selbst auf CurseForge): Name „Threat Wall Forever - Threat Meter, Threat Nameplates & Aggro Warning“, Summary „Threat meter & threat nameplates reinvented for WoW Forever: live threat % on every enemy nameplate, aggro warning, a group threat wall, tank lead & second-tank detection, in-game compendium. For tanks, DPS and healers.“ (219 Zeichen); Kategorie Unit Frames prüfen (dort stehen viele Nameplate-Addons).
- **Release-Prüfung 0.8 (2026-11-20):** Syntax aller TOC-Dateien, 4 Sprachen gleich (485 Texte), Patchnotes 2/1/4 Punkte, Kompendium ↔ Addon stimmig, Spiel-Kopie = Arbeitsordner. Behoben: `release/paket-bauen.py` packt jetzt `Media/` (Texturen) mit ein (fehlte, Kompendium wäre ohne Grafiken gewesen). Ergänzt: `NEWS_0_8_NOTE` (Spiel neu starten, 4 Sprachen, Text wie 0.6), `DATES['0.8'] = '20.11.2026'` in `changelog-bauen.py` (beim Release ggf. anpassen). Offen (Nutzer nicht entschieden): CurseForge-Beschreibung um Kompendium/Gestapelt ergänzen. Patchnote „größere Schrift Neuigkeiten“: Nutzer „nein“.
- **Neuigkeiten-Fenster größer** (Nutzer 2026-11-20: „Schrift etwas zu klein“): Schriften eine Stufe größer (`C.NEWS.FONT_TITLE/HEAD/TEXT`), Fenster 500 × 420. **Einband:** Versionsnummer unten mittig in Gold, ohne „Version“, aus `ns.VERSION` (`C.BOOK.COVER_VERSION_*`). Beides im Spiel getestet 2026-11-20 („i. O.“).
- **Spieltest 2026-11-20 (Nutzer: „alles i. O.“):** Abstand-Regler mit Vorschau (AQ), Kompendium komplett (selbstfüllende Seiten, Beispiele, Wasserzeichen, kein Seitenüberlauf), `/twf buch`, B10 freundliche Nameplates.
- **AS Zielruf: Gegner aus der Liste nach vorn holen (aus I59, Nutzer 2026-12-31: „das sollten wir auf jeden Fall einbauen … Lass uns ne 1.0er Version machen“) — GEBAUT 2026-12-31 (1.0-dev), im Spiel UNGETESTET:** eigenes Modul `Zielruf.lua`, Werte in `C.CALL`, Name „Zielruf“ *(Vorschlag Claude)*.
  - Zeile überfahren: Balken größer und vorn, übrige blass. Zeile klicken: Balken rückt samt eigener Klickfläche (`SetAllHitTestPoints`) heraus, goldener Rahmen um die Zeile; zurück nach Anvisieren, zweitem Klick oder 5 s.
  - Einstellungen Reiter Allgemein unter „Überlappende Nameplates“: Schalter (`listCall`, Standard an), Regler mit - und + „Nach oben“ (`callUp` 0–170, Standard 90) und „Zur Seite“ (`callSide` -160 bis 160), Hinweis „vorher einen Gegner anvisieren“ + Vorschau am Ziel. Bei „Gestapelt“ nur größer, kein Verschieben.
  - Nameplates werden dafür außerhalb des Kampfs vergrößert (`SetNamePlateSize`, höchstens 512 x 256), aus = Blizzards Größe. Nach unten und an feste Bildschirmstellen geht nicht (Sperre 03.11.2026).
  - Offen: Test im Spiel (Kampf, Instanz, seitlich, Vorschau, freundliche Nameplates bei seitlicher Verschiebung). Fokus-Knopf aus dem Prototyp ist NICHT dabei. Prototyp-Quelle: `prototyp/TWFZielhilfeTest` (aus dem Spielordner entfernt).
- **AQ Überlappende Nameplates (aus I31/I32, Nutzer 2026-11-20), gebaut, im Spiel teilweise getestet:** Reiter Allgemein, Abschnitt Anzeige, Auswahl **„Überlappende Nameplates“: Standard | Gestapelt** (`db.plateOverlap`, Standard `default`; Knöpfe in eigener Zeile, `below`) und Regler **„Abstand (gestapelt)“** 100–250 % (`db.plateStackGap`, Standard 1,8 = Spiel-Variable `nameplateOverlapV`; Nutzer: „Abstand einstellbar“).
  - **Vorschau (Nutzer 2026-11-20):** Nur bei „Gestapelt“ erscheinen unter der Auswahl ein Kasten mit zwei Beispiel-Nameplates (rot, gelb), die zweite um den eingestellten Abstand versetzt, und darunter der Regler (`type = 'stackpreview'`, `showIf.fn`, Maße `C.PLATE_STACK_PREVIEW`). Im Spiel ungetestet.
  - **Gestapelt** = Blizzards „Namensplaketten stapeln“ → **Feindliche Einheiten**. Im Forever-Client eine Mehrfachauswahl, gespeichert als Bitfeld `nameplateStackingTypes`; TWF setzt nur Bit `Enum.NamePlateStackType.Enemy` = 1 (`SetCVarBitfield`), das Freundlich-Bit (2) bleibt unberührt. Dazu Abstände `nameplateOverlapV` = Regler, `nameplateOverlapH` 1,0, `nameplateMotionSpeed` 0,1 (`C.PLATE_STACK_EXTRA`); vorherige Werte in `db.plateStackSaved`, beim Abwählen zurück. Auswahl zeigt immer den Stand im Spiel; im Kampf gesperrt (`HINT_IN_COMBAT`).
  - **Tests 2026-11-20:** `nameplateMotion` gibt es nicht (`nil`); Lauscher auf SetCVar → `nameplateStackingTypes`; nur Feindliche → Bit 1 = true; mit Blizzard-Standardabständen (1,1/0,8/0,025) nur leichtes Verschieben, mit 1,8/1,0/0,1 „deutlich sichtbar“; über TWF „Gestapelt scheint gut“. Nameplate-Variablen im Kampf gesperrt, auch per /run.
  - **„Vordergrund“ (größtes Problem vorn) wieder entfernt** (Nutzer: „nimm Vordergrund komplett raus“): Blizzard blockiert im Kampf `SetFrameLevel` an Nameplates („Interface-Aktion auf Grund eines Addons fehlgeschlagen“, Ebenen blieben 100/101; Ziel bekommt von Blizzard +1). Der frühere `/run`-Test mit `pcall` → `true` war ein Fehlschluss (Blockade ist kein Lua-Fehler). Nur TWF-Balken umsortieren wäre irreführend (Klick trifft Blizzards oberste Nameplate). Alter Wert `front` gilt als Standard.
  - Texte 4 Sprachen: `OPT_PLATE_OVERLAP`, `TIP_PLATE_OVERLAP`, `OVERLAP_DEFAULT/STACK`, `OPT_STACK_GAP`, `TIP_STACK_GAP`, Buch `BOOK_OT_PLATE_OVERLAP`, `BOOK_OT_STACK_GAP`, Patchnotes `NEWS_0_8_NEW` (zweiter Punkt). Spieler-Antwort (Krieger-Tank) noch offen.
- **Patchnotes 0.8 vorab eingetragen 2026-11-20 (Nutzer: „Patchnotes 0.8 schon mal einbauen, neues Kompendium bzw. interaktives Buch“):** `NEWS_0_8_NEW` (Kompendium) und `NEWS_0_8_CHANGED` (Minimap-Button) in 4 Sprachen, `C.NEWS.VERSIONS` beginnt mit 0.8. `NEWS_0_8_FIXED` (Tooltips, einheitliche Namen) am 2026-11-20 ergänzt (Nutzer: „Behoben-Notes bau mit ein“), `/twf buch` im Neu-Punkt erwähnt.
- Tooltips aktualisiert 2026-11-20 (4 Sprachen, beim Buch-Abgleich gefunden, im Spiel ungetestet): `TIP_BAR_ALPHA`/`TIP_BAR_COMBAT`/`TIP_BAR_GROUP` „Leiste“ → „Anzeige“ (es gibt auch das klassische Fenster); `TIP_COMBAT_ONLY`/`TIP_GROUP_ONLY`/`TIP_INSTANCE_ONLY` „Nameplates und Leisten“ → „Nameplates, Ziel und Fokus“; `TIP_ROW_THREAT` „Leben in %“ → „Leben“ (kann auch Zahl sein).
- **AP Handbuch ins Addon (Prototyp `prototyp/TWFBuchTest`) — Grundsatz Texte (Nutzer 2026-11-20):**
  - Buchtexte sind in Ordnung, wenn sie mit TWF übereinstimmen; dafür nutzt das Buch **dieselben Variablen** wie TWF (Single Source of Truth).
  - Beim Verschieben ins Addon darf es **keinen Text doppelt** geben, der übersetzt werden muss: Einstellungsnamen (`OPT_*`/`MENU_*`), Zustände (`STATE_*`), Reiter/Abschnitte (`TAB_*`/`SEC_*`), Rollen (`ROLE_*`) und Patchnotes (`NEWS_*`) kommen aus `ns.L` von TWF.
  - **Erklärtexte bleiben eigene Buchtexte** (Nutzer 2026-11-20: „das Buch kann so in DE bleiben, es muss nicht 100 % identisch sein, das Buch soll Hilfe geben und nicht Kurzform sein“). Die Beschreibungen im Kapitel Anpassung (`OT_*`) werden **nicht** durch die Tooltips ersetzt; sie dürfen ausführlicher sein, müssen aber inhaltlich zu TWF passen. Die deutschen Buchtexte sind damit abgenommen.
  - Einstellungsnamen im Fließtext als Platzhalter (z. B. `{MENU_SHOW_ALL}`), damit Umbenennungen automatisch im Buch ankommen.
  - Abgleich Buch ↔ TWF: `prototyp/TWFBuchTest/TEXTABGLEICH.md` (Teil 1, 2, 4 = Namen/Platzhalter; Teil 3 nur zur Info, Erklärtexte bleiben).
  - **Eingebaut 2026-11-20 (Nutzer: „pack das Buch ins TWF … Sprachen gleich mit“), im Spiel ungetestet:**
    - Neues Modul `Buch.lua` (aus dem Prototyp, ohne Prototyp-Minimap-Knopf, Sprachmenü und `/twfbuch`); Maße/Tinten in `C.BOOK`, Balkenfarben aus `C.COLOR`; Debug-Code `BOOK` (Seite läuft über). Texturen in `Media/`. TOC nach Settings.lua.
    - Name im Spiel: **„Kompendium“** (EN/FR Compendium, ES Compendio) – Untertitel auf Einband und Buch.
    - Texte: 206 eigene Buchtexte als `BOOK_<Schlüssel>` in allen 4 Locales (99 je Sprache neu übersetzt: Kapitel Tank, Schaden, Heiler, Anpassung); 50 Buchtexte entfallen, weil sie über `ALIAS` direkt aus TWF kommen (Einstellungsnamen, Zustände, Rollen, Abschnitte); Patchnotes direkt aus `NEWS_*` und `C.NEWS.VERSIONS`; Einstellungsnamen, Reiter, Rollen, Kanal-/Darstellungsnamen und „Zorn der Gerechtigkeit“ im Fließtext als Platzhalter `{SCHLÜSSEL}`. TRANSLATING.md um die Platzhalter-Regel ergänzt.
    - **Minimap-Button (Nutzer 2026-11-20): Linksklick öffnet das Kompendium, Rechtsklick die Einstellungen; Ein-/Ausblenden über den Button entfällt** (Liste weiter über `/twf` und „Liste aktivieren“). Texte angepasst: `MM_LEFT`, `TIP_MINIMAP`, `TIP_SHOW_LIST`, `LOADED` (4 Sprachen). Damit ist **I30 erledigt** und **B6 entfällt**.
    - **Ganzes Buch füllt sich selbst** (2026-11-20, Nutzer: „Kapitel VIII umsortieren …“, dann „das Selbstfüllende sollte fürs ganze Buch sein“): jedes Kapitel ist eine Folge von Bausteinen (`blocks = function(B)`: H, H2, P, Tip, Opts, States, Space, Fn für Beispiele/Vorführungen, Break); `FlowSpreads` misst und verteilt sie auf Seiten. Jedes Kapitel beginnt auf einer neuen Doppelseite; Überschriften und Sätze mit „:“ am Ende bleiben beim nächsten Baustein; Inhaltsverzeichnis per `Break` immer auf eigener Seite. Patchnotes behalten ihre eigene Aufteilung (Versionsliste, jede Version neue Seite). Nebenbei: Titel im Beispiel-Fensterkopf zeigt jetzt die echte Version statt fest „0.7“.
    - Installierte Prototyp-Kopie `AddOns/TWFBuchTest` gelöscht (Quelle bleibt in `prototyp/TWFBuchTest`).
  - Versionsliste im Kapitel Patchnotes bricht seit 2026-11-20 auf die nächste Seite um (Release-Regel 1, Buch.lua `PatchSpreads`, im Spiel ungetestet). **Spieltest 2026-11-20 (Nutzer): „schien ok zu sein, nichts Auffälliges“.** Entschieden 2026-11-20: Knopf „Warnton anhören“ bleibt so (Nutzer: „Warnton i. O.“); Neuigkeiten-Popup bleibt so (Nutzer: „Neuigkeiten i. O.“, I29 damit erledigt). **`/twf buch`** (auch `/twf book`) öffnet/schließt das Kompendium (Slash.lua, Hilfe `HELP` und Buchtext Minimap-Button in 4 Sprachen) – im Spiel ungetestet.

## Version 0.7 — fertig gebaut 2026-11-08 (Upload bei CurseForge durch den Nutzer)
- **Release vorbereitet 2026-11-08 (Nutzer: „lass uns alles für Release vorbereiten“):** Neuigkeiten NEWS_0_7_NEW/CHANGED/FIXED in 4 Sprachen (`C.NEWS.VERSIONS` beginnt mit 0.7; kein Neustart-Hinweis, keine neue Datei → /reload reicht), `release/ThreatWallForever-0.7-patchnotes.html`, oben in `PATCHNOTES.html`, Changelog neu gebaut (0.7 = 08.11.2026). CurseForge-Beschreibung danach überarbeitet (Nutzer 2026-11-08: „mach alles rein 1–6“, „Texte, die sehr gut zu finden sind“): kürzere Überschrift + Unterzeile mit Suchbegriffen (Threat meter, Aggro warning, Threat nameplates, WoW Forever), Mauer oder klassisches Fenster, Warnungen, Paladin-Zorn, „wann“, Abschnitt „Gemacht für WoW Forever“ (ohne Sync, auch ohne Addon bei Mitspielern), „So geht's los“, Bilder-Hinweis, „Mitmachen“ (Kommentare, Übersetzen über GitHub-TRANSLATING.md), 4 Sprachen. Neuigkeiten-Fenster: **Info-Symbol (blaues i, `Interface/Common/help-i`) oben rechts** neben dem X (erst Fragezeichen, Nutzer: lieber i), Tooltip „Threat Wall Forever – Entwickelt von Nays-Pull – Wünsche und Ideen gern bei CurseForge in den Kommentaren“ (Nutzer 2026-11-08; Name „Nays-Pull“ von Claude so geschrieben). ✅ **Abgeschlossen 2026-11-08 (Nutzer: „bau mir 0.7 komplett fertig, bereinige alles, prüfe die Sprachen, danach push“):** Sprachen geprüft – in 3 englischen Texten (NEWS_0_5_CHANGED/FIXED, TIP_LIST_THREAT) das nicht darstellbare ” durch ' ersetzt; Prüfskripte ohne Fehler; TOC `0.7`; Paket `release/ThreatWallForever-0.7.zip` (24 Dateien, identisch mit Spielordner); Changelog neu gebaut; Commit + Tag `twf-v0.7`, gepusht. Offene Tests (AJ 8, AL, AM, AN-Rest, I25 im Spielalltag) nach dem Release.
- **AJ Warnton wählbar (aus I10, Nutzer 2026-11-08: „bau das mal so ein und mach gleich eine 0.7-dev draus“):** Reiter Allgemein, Abschnitt Warnung, unter „Warnton“ (Zeilen immer sichtbar, Nutzer: Punkt 4 „nein“):
  - **Ton:** Name zwischen `<` und `>` (blättert durch `C.ALERT_SOUNDS`: Schlachtzugwarnung 8959 = Standard, Wecker 1 12867, Wecker 2 12889, Boss-Emote 12197, GM-Nachricht 15273, Horn 44292, Fanfare 1 73280, Fanfare 2 73281); beim Blättern spielt der Ton kurz an; Knopf **„Test“** spielt ihn (auch wenn Warnton aus). `db.soundId`, Baustein `type = 'sound'` (Settings.lua `buildSound`).
  - **Kanal:** Effekte | Master (`db.soundChannel`, Standard **Effekte** = 'SFX'; bisher fest Master). Kein Lautstärkeregler (Nutzer: „zu viel Gefrickel“).
  - **Fix:** kein Warnton mehr, wenn ein Gegner braun wird (anderer Tank hält ihn, Anforderung T) – war am Code abgelesen, nicht im Spiel beobachtet.
  - *(Entscheidung Claude, vom Nutzer nicht ausdrücklich beantwortet: Standard-Kanal Effekte, Braun-Fix – „bau das so ein“)*. Gebaut 2026-11-08. **Getestet 2026-11-08 (Nutzer: „1–5 i. O.“):** Blättern + Anspielen, Test-Knopf bei ausgeschaltetem Warnton, Kanal Effekte (Effekte-Regler 0 = still), Kanal Master, Speichern nach /reload. **6–7 i. O. (2026-11-08):** echter Warnton im Kampf mit gewähltem Ton, Checkbox aus = kein Ton. **Offen:** 8 Gruppe mit zweitem Tank: braun ohne Ton.
- **AK Bildschirmrand blitzt auf (aus I10, Nutzer 2026-11-08, im Test-Addon „TWF Rand-Test“ ausgesucht, danach gelöscht):** Reiter Allgemein, Abschnitt Warnung, unter dem Warnton: Checkbox **„Bildschirmrand“** (Standard aus, *Standard-Vorschlag Claude*), **Randfarbe** (Farbwähler, Standard Rot), **Deckkraft** (Regler 10–100 %, Standard 80 %), Knopf **„Rand testen“**.
  - Eigener Rand: vier Farbverläufe an den Kanten (außen Farbe → innen durchsichtig), 120 px (`C.EDGE_FLASH`), blitzt **einmal** auf (ca. 1 s), immer **zusammen mit dem Warnton** (Gelb/Rot, nicht bei Braun). Nutzer: „Blinken nur einmal, Pulsieren nicht, das wird zu viel“. Detection.lua `ns.flashEdge`.
  - Gebaut 2026-11-08. **Getestet 2026-11-08 (Nutzer: „1–3 i. O.“):** Rand testen mit Farbe/Deckkraft, im Kampf blitzt er zusammen mit dem Ton, ausgeschaltet kein Rand (Ton bleibt).
- **AL Warnung nur in einer Gruppe (I10, Nutzer 2026-11-08: „Haken Nur in Gruppe muss auch dazu“, „als erste Auswahl vor Warnton“):** Checkbox **„Nur in einer Gruppe“** als erste Zeile im Abschnitt Warnung (`db.alertGroupOnly`, Standard aus *(Vorschlag Claude)*): Warnton und Bildschirmrand nur in Gruppe/Schlachtzug; der Knopf „Testen“ zeigt die Warnung auch solo. Gebaut 2026-11-08, im Spiel ungetestet.
  - **Damit ist I10 abgeschlossen** (Nutzer: „letzter Punkt zu I10, dann ist das durch“); „eigener Ton pro Zustand“ entfällt.
- **AM Nur in Instanzen (aus I11, Nutzer 2026-11-08: „Checkbox in den Reiter Ansicht für Liste, Ziel und Fokus, nach dem Eintrag Nur in Gruppe“):** je Spalte Checkbox **„Nur in Instanzen zeigen“** (Liste, `db.instanceOnly`) bzw. **„Nur in Instanzen sichtbar“** (Ziel/Fokus, `db.<key>BarInstance`, gilt für Mauer und Klassik-Fenster), Standard aus. Instanz = Dungeon oder Schlachtzug (`ns.inInstance`: `IsInInstance` Typ 'party'/'raid'; Schlachtfelder/Arenen nicht). Wechsel wird im Takt erkannt. Einstellungsfenster wächst automatisch mit (Höhe = längster Reiter). Gebaut 2026-11-08, im Spiel ungetestet.
- **AN Paladin: Zorn der Gerechtigkeit überwachen (aus I24, Nutzer 2026-11-08):** Reiter Allgemein, dritte Spalte unter Werkzeuge: neue Überschrift **„Klassenfähigkeiten“**, darin **„Paladin“ Aus | An** (`db.paladinRF`, Standard An *(Vorschlag Claude, nicht ausdrücklich beantwortet)*).
  - Nur **Paladin + TWF-Rolle Tank + Zorn gelernt** (Nutzer 2026-11-08: „auf Stufe 1 hat man das nicht“ → Zauberbuch-Prüfung `IsPlayerSpell(25780)` statt Stufe; auf Forever ab Stufe 10). Außerhalb des Kampfs Zorn (spellId 25780) lesen und Ablaufzeit merken; im Kampf nach der Uhr weiterzählen (Auren dort gesperrt).
  - **Textmeldung in der Bildschirmmitte** (RaidNotice, orange) mit Zaubername und Rest: bei **20, 10, 5, 4, 3, 2, 1 Min.**, jede Stufe einmal; Stufen über dem Rest beim (Neu-)Buffen gelten als erledigt; ist der Rest beim Erkennen schon ≤ 5 Min., sofort eine Meldung. **Neu gebufft** (Ablaufzeit springt > 5 s) → zurücksetzen. Bei 0 bzw. fehlt: **„Zorn der Gerechtigkeit fehlt!“** einmal, nach jedem Kampfende erneut, solange er fehlt (Nutzer Frage 1: ja).
  - Grenze: Neu-Buffen **im** Kampf erkennt TWF erst nach dem Kampf.
  - **Segen der Rettung (Nutzer 2026-11-08: „packen wir doch mit rein, zweiter Eintrag Paladin mit dem Segen und Icon, An/Aus“):** zweiter Eintrag „Paladin“ (Klassenfarbe, Symbol Segen der Rettung) Aus | An (`db.paladinSalv`, Standard An). **Jede Klasse** im TWF-Tank-Modus (Nutzer 2026-11-08: „egal mit welcher Klasse“), nur außerhalb des Kampfs prüfbar: liegt Segen der Rettung (IDs 1038, Großer 25895 – Classic-IDs, auf Forever ungeprüft) auf dir → Meldung „Segen der Rettung entfernen!“ einmal, nach jedem Kampfende erneut, solange er da ist. Eintrag bleibt „Paladin“ (Klassenfarbe, Herkunft des Segens). Symbol fehlte (ID 1038 im Forever-Client unbekannt) → festes Ersatzbild `Spell_Holy_SealOfSalvation`; Erkennung zusätzlich über den Namen („Segen der Rettung“ bzw. Übersetzung, deckt auch den Großen Segen ab). Im Spiel noch ungetestet (Nutzer hat den Segen noch nicht). **Recherche 2026-11-08: Segen der Rettung gibt es auf Forever nicht mehr.** Laut Fan-Zusammenfassungen der Patchnotes: am 15.10. durch „Salvation“/„Mass Salvation“ (keine Segen mehr, dazu „Revoke“) ersetzt, am **2.11. ganz entfernt** (auch Segen des Lichts); als Ausgleich Bedrohung von Bärengestalt und Verteidigungshaltung erhöht. Großer Segen der Rettung laut theforeverera.com seit Build 1.60.1.70450 (17.10.) entfernt. → Eintrag ist auf Forever wirkungslos; Im Spiel bestätigt (Nutzer: „gibt's beim Trainer nicht mehr“). **Ausgebaut 2026-11-08 (Nutzer: „Ja, ausbauen“):** Eintrag, Prüfung und Texte entfernt; gespeicherter Wert `paladinSalv` wird beim Laden gelöscht (Core.lua `upgradeDB`).
  - Darstellung (Nutzer 2026-11-08): Knöpfe nicht mehr bis an den Fensterrand (`shift = 0`); Klassenname in der **Klassenfarbe** (`class = 'PALADIN'`) – gilt auch für spätere Klassen. Dahinter das **Symbol von Zorn der Gerechtigkeit** (`spell = 25780`).
  - **Ton (Nutzer 2026-11-08: „Warnton muss mit rein bei Zorn, PvP-Alarm“):** jede Zorn-Meldung spielt **Ton 36609** (vom Nutzer ausgesucht) über den Kanal des Warntons, fest an (`C.CLASS_ABILITIES.RF_SOUND`). Segen der Rettung ohne Ton.
  - Detection.lua (Modul „Klassenfaehigkeiten“). **Getestet 2026-11-08 (Nutzer: „sound geht, text geht“):** Countdown-Meldungen mit Ton. Offen: Neu-Buffen setzt zurück, „fehlt!“, Rolle DD = still, Aus = still; Segen der Rettung (Nutzer hat ihn noch nicht).
- **AO Fenstertitel (Nutzer 2026-11-08: „bisschen Kosmetik … bessere Werbung für Stream“):** Liste: Titel **„Threat Wall Forever <Version>“** statt „TWF <Version>“ (Texte TITLE_TANK/DPS/HEAL, in allen Sprachen der Eigenname). Klassik-Fenster: **„Spieler auf Ziel:“** bzw. **„Spieler auf Fokusziel:“** vor Schlachtzugsymbol und Gegnername (EN Players on target/focus, ES Jugadores en objetivo/foco, FR Joueurs sur la cible/le focus). Im Spiel ungetestet.
- **Nachtrag AJ/AK (Nutzer 2026-11-08: „Testen und Rand testen zusammenfassen, ideal live …“):** Ein gemeinsamer Knopf **„Testen“** unter dem Abschnitt (`ns.testAlert`; Korrektur Nutzer 2026-11-08: spielt nur, was eingeschaltet ist – Rand aus = kein Rand beim Testen); Test-Knopf neben dem Ton entfällt. **Live-Vorschau:** Ton blättern oder Kanal ändern oder Warnton einschalten → Ton spielt einmal; Randfarbe, Deckkraft ändern oder Rand einschalten → Rand blitzt, beim Ziehen des Reglers/im Farbwähler bleibt er sichtbar und blendet nach der letzten Änderung aus (`ns.previewEdge`). **Getestet 2026-11-08 (Nutzer: „scheint so i. O. zu sein“).** Vorschau beim Ändern läuft auch bei ausgeschaltetem Ton/Rand (Claude, vom Nutzer nicht beanstandet).

## Version 0.6 (geplant)
- **AI Klassik-Liste** für Ziel und Fokus (Teil 2). ✅ **Allein, Gruppe, Instanz und Bosse getestet 2026-11-06 („lief wunderbar“).**
- **Alles zurücksetzen (Nutzer 2026-11-06, Vorschlag freigegeben, gebaut, ungetestet):** Knopf Reiter Allgemein → Werkzeuge „Position zurücksetzen“ → **„Alles zurücksetzen“** (`ns.resetAll`, Window.lua). Sicherheitsabfrage im TWF-Stil (Zurücksetzen / Abbrechen); bei Ja `ThreatWallForeverDB = nil` + `ReloadUI()` → wie Neuinstallation inkl. Willkommensfenster, für alle Charaktere (Account-Variable). Spiel-Optionen (CVars) bleiben. `/twf reset` setzt weiter nur die Position der Liste. Texte DE/EN/ES/FR (MENU_RESET/TIP_RESET ersetzt). **Im Spiel getestet 2026-11-06: Reset i. O.** (Ziel-Mauer danach sichtbar = gewollter Standard seit 0.5.2, Nutzer bestätigt).
- **Neue Standardwerte (Nutzer 2026-11-06, gebaut, nach „Alles zurücksetzen“ im Spiel getestet i. O.):** Startposition Liste, Ziel- und Fokus-Klassik-Fenster nebeneinander auf einer Höhe, wie vom Nutzer eingerichtet (gemessen bei UIParent 2100 x 1181, UI-Skalierung 0,65) – gespeichert als obere linke Ecke relativ zur Bildschirmmitte: Liste (−433, −134), Ziel (−107, −134), Fokus (190, −134) (`C.WINDOW.DEFAULT_X/Y`, `C.CLASSIC.DEFAULT_POS`; vorher Liste mittig). Gilt für Neuinstallation, „Alles zurücksetzen“ und `/twf reset`. „Alles zurücksetzen“ nimmt der Liste zusätzlich `SetUserPlaced`, sonst stellt das Spiel die alte Position aus seinem Layout-Speicher her. Klassik-Fenster Min./Max. Zeilen **1 / 5**; Liste bleibt 5 / 10.
- **Fix Kästchenrand (2026-11-06, im Spiel bestätigt):** Bei UI-Skalierung < 1 fehlte je nach Position eine Kante der Checkbox (1 Einheit < 1 Bildpunkt). Innenfläche jetzt per `PixelUtil.SetPoint` mit mindestens 1 Bildpunkt Rand (Settings.lua `makeCheckBox`). Für Patchnotes „Behoben“.
- **Abschluss 0.6 später (Nutzer 2026-11-06: „8–10 später“):** Neuigkeiten/Patchnotes 4 Sprachen, CurseForge-Beschreibung + Changelog (Tooltips TIP_TARGET_BAR/TIP_FOCUS_BAR dabei auf Mauer + Klassisch anpassen), Version 0.6 + Paket + Tag – erst auf Ansage.
  - **Texte vorbereitet 2026-11-06 (Nutzer: „bereite alles vor fürs Release, mach mir Texte“):** `release/ThreatWallForever-0.6-patchnotes.html` (EN/DE/ES/FR, ⚠️ Neustart-Hinweis, Toca-Credit), oben in `PATCHNOTES.html` eingefügt; `release/changelog-bauen.py` um 0.6 (06.11.2026) ergänzt und `release/ThreatWallForever-CHANGELOG.html` neu gebaut; CurseForge-Beschreibung: „Mauer oder klassisches Fenster“; Tooltips Ziel/Fokus aktivieren beschreiben jetzt Mauer + Klassisch (4 Sprachen). ✅ **Abgeschlossen 2026-11-06 (Nutzer: „Ja, abschließen“):** TOC `0.6`, Paket `release/ThreatWallForever-0.6.zip` (24 Dateien, identisch mit Spielordner), Commit `80bbe4a` + Tag `twf-v0.6`, gepusht 2026-11-06. Upload zu CurseForge macht der Nutzer.
- **Neuigkeiten 0.6 schon eingebaut (Nutzer 2026-11-06, Dev-Version):** `C.NEWS.VERSIONS` beginnt mit '0.6'; neue optionale Hinweiszeile je Version `NEWS_<Version>_NOTE` (orange, unter dem Kopf; News.lua); Texte NEWS_0_6_NOTE/NEW/CHANGED/FIXED in 4 Sprachen (Vorschlag vom 06.11.: Klassische Ansicht, Debuffleiste, Alles zurücksetzen / Startposition, Einstellungen einheitlich / Kästchenrand). Debuffleisten-Text allgemein bis zum Gruppentest. Anzeigen mit `/twf news`.
- **Für die Patchnotes/Neuigkeiten 0.6 (Nutzer 2026-11-06):** Hinweis **„Nach dem Update das Spiel komplett neu starten“** (neue Datei Klassik.lua in der TOC, `/reload` reicht nicht) – in allen 4 Sprachen, gut sichtbar oben.

## Version 0.5.2 — veröffentlicht 2026-11-05 (Bugfix)
- **Neue Standardwerte (Nutzer 2026-11-05, nach seiner Konfiguration, umgesetzt):** Fokus-Mauer `focusBar` = **aus**, Ziel-Mauer bleibt **an**, Tank-Liste `listLead` (Vorsprung statt Aggro-%) = **an**. Nur für Neuinstallationen. Für Patchnotes „Geändert“ (4 Sprachen).
- **Beschlossen 2026-11-05, umgesetzt (noch im Spiel testen: Neuinstallation solo → Liste sichtbar):** Standard `groupOnly` (Liste nur in Gruppe) von `true` auf **`false`**, damit man nach Neuinstallation solo etwas sieht (Nutzer: „muss Liste an sein und nur in Gruppe deaktiv“). Gilt nur für Neuinstallationen; Patchnotes „Geändert“ in 4 Sprachen.
- **Fix Rahmen der Mauern:** nach dem Spielstart manchmal verzerrt (Knopf-Rahmen beim ersten Messen noch nicht fertig, Maße gleich → kein Neuaufbau). Jetzt Neuaufbau nach 3/8/15 s immer komplett (Commit 0670859f3). Für die Patchnotes/Neuigkeiten der nächsten Version: „Rahmen der Mauern – war nach dem Spielstart manchmal verzerrt“ (DE/EN/ES/FR-Texte siehe Commit ef790a582). **Test:** echter Spielstart, ~15 s warten.
- 0.5.1 wurde am 2026-10-19 vom Nutzer **ohne** diesen Fix veröffentlicht; Tag `twf-v0.5.1` = b71a45aba, Paket daraus neu gebaut.

# Teil 2 — Beschlossene Anforderungen

## F. Einstellungsfenster statt Dropdown-Menü — ✅ umgesetzt 2026-10-04 (im Spiel getestet)
- Das Zahnrad im TWF-Fensterkopf öffnet ein **eigenes Einstellungsfenster (Pop-up)** mit allen Optionen, statt des bisherigen Dropdowns (`showMenu(gear, SETTINGS)`).
- Die Befehle `/twf options` und `/twf config` werden **ersatzlos entfernt** (auch aus der Hilfe `L.HELP`). Das Einstellungsfenster öffnet sich nur über das Zahnrad.
- **Minimap-Button:**
  - Linksklick: TWF-Fenster ein- und ausblenden (ist bereits so)
  - Rechtsklick: Kleines Dropdown wie bisher, aber **nur mit „Fenster fixieren“** (`locked`). Bisher öffnet der Rechtsklick das komplette Menü.
  - **Geändert 2026-10-17 (Version 0.4, Nutzerwunsch):** Rechtsklick öffnet/schließt jetzt das **Einstellungsfenster**. Fenster fixieren nur noch über die Checkbox oder `/twf lock`. `ns.MINIMAP_MENU`/`ns.showMenu` (Menu.lua) dadurch derzeit ungenutzt.
  - Tooltip-Texte (`MM_LEFT`/`MM_RIGHT`) entsprechend anpassen.
- Inhalt: **alle** bisherigen Menüpunkte plus die Optionen neuer Funktionen, sobald sie beschlossen sind. Bisherige Punkte:
  - Rolle (Tank / DD-Heal)
  - Fenster sperren
  - Nur im Kampf
  - Nur in der Gruppe
  - Alle Kämpfe zeigen
  - Aktives Ziel hervorheben
  - Sound
  - ~~Debug-Meldungen~~ (entfällt, siehe H)
  - Hintergrund-Deckkraft (0–100 %)
  - Skalierung (80–150 %)
  - Minimap-Button
  - Testzeilen
  - Position zurücksetzen
- **Optik passend zum TWF-Fenster** (Damage-Meter-Look).
- **Schieberegler** für Deckkraft und Skalierung (statt Durchklicken), Min/Max/Schritt aus `Config.lua`.
- TWF erscheint zusätzlich im Spiel unter **Optionen → AddOns**.
- Aufbau: eine Seite mit Abschnitten **oder** Reiter (z. B. Allgemein / Liste / Debug), wird erst entschieden, wenn feststeht, wie viele Optionen es gibt.
- **Entscheidungen beim Bau (2026-10-04):**
  - Eine Seite mit Abschnitten: Allgemein (Rolle als zwei Knöpfe, Fenster fixieren, Minimap-Button) · Anzeige (Nur im Kampf, Nur in Gruppe, Alle Kämpfe, Ziel hervorheben, Warnton) · Aussehen (Schieberegler) · Werkzeuge (Testzeilen, Position zurücksetzen).
  - Schieberegler in **10-%-Schritten** (Hintergrund 0–100 %, Skalierung 80–150 %).
  - **Jede Option hat einen Tooltip** mit kurzer Erklärung (DE/EN).
  - Optionen → AddOns: Seite mit **Knopf „Einstellungen öffnen“**, keine doppelten Optionen.
  - Das Zahnrad öffnet/schließt das Fenster; Esc und X schließen; verschiebbar; Position wird nicht gespeichert.
  - H (Debug-Befehle) wird im selben Schritt gebaut.

## G. Mehrsprachig DE/EN, seit 0.3 auch ES/FR (gilt für ALLES, was der Spieler sieht)
- Alle sichtbaren Texte gibt es auf Deutsch und Englisch: Fenster, Einstellungsfenster, Dropdown, Tooltips, Chat-Meldungen, Popups, Hilfe.
- Die Sprache richtet sich automatisch nach der Spielsprache (`GetLocale()`): `deDE` = Deutsch, `esES`/`esMX` = Spanisch, `frFR` = Französisch (seit 0.3, Übersetzung ohne Prüfung durch Muttersprachler), alles andere = Englisch (Fallback).
- Ist heute schon so umgesetzt: `Locales.lua` hat 50 Schlüssel, EN und DE sind vollständig.
- Regel für alle neuen Funktionen: **jeder neue Text sofort als Locale-Schlüssel in allen Sprachen (EN, DE, ES, FR)**, kein fest eingetippter Text im Code. Patchnotes ebenfalls in allen Sprachen (REGELN 14).
- **Ausnahme Debug/Entwickler-Ausgaben: nur Deutsch**, unabhängig von der Spielsprache (die sieht nur der Entwickler). Das betrifft:
  - die Debug-Meldungen bei Statuswechseln
  - den Rohdaten-Dump
  - `tracked:`-Zeilen, `/twf mark`, `/twf hint` im Debug-Modus
  - die Log-Einträge
  - die Marker-Methoden-Namen
  Diese Texte stehen nicht in den Locales, sondern direkt auf Deutsch im Code (oder in einer eigenen DE-only-Tabelle).

## H. Debug-Schalter per Befehl — ✅ umgesetzt 2026-10-04 (im Spiel getestet)
- `/twf debug 1`: Debug-Meldungen **an**; `/twf debug 0`: Debug-Meldungen **aus**. Der Wert wird in `db.debug` gespeichert.
- **Automatischer `/reload` nur, wenn nötig** (`ReloadUI()`). Stand heute ist er nicht nötig: `db.debug` wird live abgefragt, der Schalter wirkt sofort (wie bisher die Menü-Checkbox). Falls eine spätere Debug-Funktion beim Laden etwas einrichtet, bekommt sie den Reload.
- Ohne Zahl oder mit ungültigem Wert: kurze Hilfe auf Deutsch („Nutze /twf debug 1 oder 0“) plus aktueller Status, **kein** Reload.
- Der bisherige Rohdaten-Dump (heute `/twf debug`) bekommt den eigenen Befehl **`/twf dump`** (vom Nutzer bestätigt). Er erzeugt eine einmalige Momentaufnahme: eine Zeile pro gefundenem Gegner-Token (`hostile`, `combat`, `engaged`, `tanking`, `status`, `mark`, `markOk`) plus `tracked:`-Zeilen der internen Liste. Ausgabe nur auf Deutsch.
- Die Checkbox „Debug messages“ verschwindet aus dem normalen Menü bzw. Einstellungsfenster (reines Entwickler-Werkzeug), damit Spieler sie nicht sehen.
- Die Hilfe (`L.HELP`) für Spieler erwähnt Debug nicht mehr.

## I. Modularer Aufbau (gilt für ALLES, was wir programmieren)
- Jede Funktion bzw. jedes Feature ist ein eigenes Modul in einer eigenen Datei. Eine Änderung betrifft nur dieses Modul.
- Heute ist alles in **einer** Datei (`ThreatWallForever.lua`, 1415 Zeilen), die nur intern in Abschnitte gegliedert ist: Atlas-Helfer, Erkennung, Zeichnen, Zeilen, Fenster, Nameplate-Hinweis, Menü, Minimap, Slash, Boot.
- Struktur (Lade-Reihenfolge = TOC-Reihenfolge):
  ```
  Config.lua          ALLE festlegbaren Werte + Defaults (Single Source of Truth, REGELN.md Nr. 5)
  Core.lua            Namespace, Event-Verteiler, Modul-Registrierung
  Locales.lua         EN/DE für Spieler-Texte
  Utils.lua           pcall-/secret-Helfer, Atlas-Fallbacks
  Debug.lua           Debug-Meldungen, Log, /twf dump  (nur DE)
  Detection.lua       Gegner finden + Ampel-Status (myStatus, candidateUnits)
  AggroHolder.lua     wer hat Aggro (L)
  List.lua            TWF-Fenster + Zeilen
  Nameplates.lua      Umschalten Blizzard/TWF, TWF-Nameplates mit Balken, Name, % (J, K)
  Symbols.lua         Symbol-Markierung Mob/Spieler/Liste (L)
  GroupFrames.lua     Symbol am Gruppenfenster (nur falls in Instanzen nötig, L)
  Settings.lua        Einstellungsfenster (F)
  Hint.lua            Prüfung der Spiel-Optionen + Hinweis-Popup (M)
  Minimap.lua         Minimap-Button, Rechtsklick = Einstellungen (F)
  Slash.lua           /twf-Befehle
  ```
- Regeln:
  - **Gemeinsamer Namespace:** über `local addonName, TWF = ...`, keine globalen Variablen außer der SavedVariable.
  - **Gemeinsame Daten:** Module tauschen sich über eine zentrale Datenquelle aus. `Detection` erzeugt pro Aktualisierung die Gegnerliste, alle Anzeige-Module (Liste, Nameplates, Symbole) lesen nur diese Liste. So hat keine Anzeige eigene Logik zur Erkennung.
  - **Callbacks:** Module melden sich beim Core an, z. B. `TWF:RegisterModule(name, modul)` mit `OnInit`/`OnUpdate(daten)`/`OnSettingChanged(key)`. Neue Funktionen hängen sich ein, ohne andere Dateien zu ändern.
  - **Optionen zentral:** Alle Default-Einstellungen und festen Werte stehen in `Config.lua`, gruppiert pro Modul. Dort steht auch, welche Einträge im Einstellungsfenster erscheinen (Typ, Min/Max/Schritt). Das Einstellungsfenster baut sich daraus **dynamisch** auf. Module bringen keine eigenen Werte mit.
  - **Abschaltbar:** Jedes Anzeige-Modul lässt sich per Option an- und ausschalten. Ist es aus, macht es keine Arbeit (keine Events, keine Updates).
  - **Fehler isolieren:** Ein Fehler in einem Modul darf die anderen nicht mitreißen (Modul-Aufrufe im Core per `pcall`, Fehler ins Debug-Log).
- **Reihenfolge:** Erst den bestehenden Code ohne Verhaltensänderung in Module aufteilen (Refactoring) und im Spiel testen, danach die beschlossenen neuen Funktionen (F–M) als eigene Module bauen.

## J. Checkbox „TWF-Nameplates“: Umschalten Blizzard ↔ TWF (vom Nutzer beschlossen 2026-10-04) — ✅ umgesetzt 2026-10-04 (im Spiel getestet)
- **Änderung 2026-11-20 (B10):** Ausgeblendet werden nur noch **Gegner-Nameplates**; Spieler und freundliche NPCs behalten Blizzards Original (das frühere Ausblenden der freundlichen Nameplates stammte aus dem zurückgenommenen alten L).
- Im Einstellungsfenster gibt es eine Checkbox **„TWF-Nameplates“** (EN: „TWF nameplates“). Tooltip erklärt: an = TWF-Nameplates statt Blizzard, aus = Blizzard-Original.
- Ist sie an: Die originalen Gegner-Nameplates **und die freundlichen Nameplates** (siehe L) werden **optisch** ausgeblendet. Sie bleiben im Spiel eingeschaltet, damit TWF weiter die Daten bekommt.
- **Auch der anvisierte Gegner** bekommt im TWF-Modus eine **TWF-Nameplate** (bestätigt), keine Blizzard-Nameplate mehr. Sie hat zusätzlich eine **eigene Zauberleiste** (siehe K).
- **Ist sie aus:**
  - Es gelten **alle originalen Blizzard-Einstellungen**: Die Nameplates sehen aus und verhalten sich wie ohne TWF.
  - Die **TWF-Nameplates sind ausgeblendet**.
  - Die Checkbox schaltet also zwischen zwei Modi um: *Blizzard-Original* ↔ *TWF-Nameplates*.
  - Folge für die Technik: TWF darf beim Ausschalten nichts zurücklassen. Alle ausgeblendeten UnitFrames bekommen wieder `SetAlpha(1)`. Falls TWF jemals CVars ändert, wird der vorherige Wert gespeichert und beim Ausschalten wiederhergestellt.
  - Umschalten im Kampf: Das, was im Kampf erlaubt ist, passiert sofort; der Rest wird nach dem Kampf nachgeholt.
- **Gilt immer** (bestätigt): überall, nicht nur im Kampf oder in Instanzen. Welche Gegner eine TWF-Nameplate bekommen, regelt K (nur Gegner im Kampf).
- **Standard: AN** (Default `true` in `Config.lua`), die Originale sind also von Anfang an ausgeblendet.
- Damit verschwinden auch die Nameplates von Gegnern hinter Wänden bzw. außerhalb des Kampfs, die das Spiel sonst anzeigt (Hinweis des Nutzers).
- Die eigenen **TWF-Nameplates** sind in K beschrieben.
- Technik (Vorschlag):
  - Ausblenden per `nameplate.UnitFrame:SetAlpha(0)` bei `NAME_PLATE_UNIT_ADDED`.
  - **Test-Ergebnis T5h/T5i:** Blizzard setzt die Deckkraft beim Kampfbeginn zurück → zusätzlich `hooksecurefunc(UnitFrame, "SetAlpha", …)`, der jeden Wert ≠ 0 sofort wieder auf 0 setzt (getestet, funktioniert). Beim Zurückschalten auf Blizzard muss der Hook über ein Kennzeichen deaktiviert werden (Hooks lassen sich nicht entfernen).
  - Zauberleiste des Ziels (K): Blizzards eigene Leiste `UnitFrame.CastBarsContainer` mit `SetIgnoreParentAlpha(true)` sichtbar lassen (getestet, funktioniert, keine Fehler). Eigene Leiste geht nicht (`UnitCastingInfo` geheim, Blizzard-Vorlage im Addon-Frame wirft Fehler).
  - Das Ziel (für die Zauberleiste) wird über einen Frame-Vergleich erkannt (`nameplate == C_NamePlate.GetNamePlateForUnit("target")`), also ohne geheime Werte; Wechsel bei `PLAYER_TARGET_CHANGED`.
  - Eigenes Modul `Nameplates.lua`; alle Werte in `Config.lua`.
- Offene Fragen:
  - Was passiert mit Problem-Gegnern (rot/gelb) und den Ideen A/C? (Bleiben Ideen, solange nicht anders entschieden.)
- Vorher testen (Test 2): Funktioniert `SetAlpha(0)`/`(1)` außerhalb und **im Kampf**? Bleibt die ausgeblendete Nameplate anklickbar? (`SetAlpha(1)` wird zum Zurückschalten auf Blizzard gebraucht.)

## K. TWF-Nameplate: Lebensbalken in Ampelfarbe (vom Nutzer beschlossen 2026-10-04) — ✅ umgesetzt 2026-10-04 (im Spiel getestet)
- Die TWF-Nameplate zeigt den **Lebensbalken des Gegners**.
- Die **Farbe des Balkens ist die Ampelfarbe** des Aggro-Status, mit derselben Logik wie die Liste (`classify()`, eine einzige Quelle):

  | Bedrohungs-Status | Tank-Modus | DD/Heal-Modus |
  |---|---|---|
  | 3 = du hast sicher Aggro | grün | rot |
  | 2 = du hast Aggro, verlierst sie aber | **gelb/gold** | **gelb/gold** |
  | 1 = keine Aggro, aber kurz davor | **gelb/gold** | **gelb/gold** |
  | 0 = keine Aggro | rot | grün |

  - Die beiden Zwischenstufen (2 und 1) sind in **beiden** Modi **gelb/gold**, wie heute in der Liste (Nutzer-Entscheid 2026-10-04, statt Orange).
  - **Änderung gegenüber heute:** `classify()` macht Status 1 im Tank-Modus rot und Status 2 im DD/Heal-Modus rot. Weil Liste und Nameplates dieselbe Logik nutzen (Single Source), ändert sich das **auch für die Liste**.
  - Ungelesener Status (nil) wie heute: Tank = rot, DD/Heal = grün (bestätigt).

- **Optik des Balkens: im Stil des Zauberbalkens von SealTimersForever** (Blizzard-Cast-Bar-Look, gefällt dem Nutzer).
  - **Wiederverwenden (Regel 2):** In SealTimersForever gibt es schon `AtlasesAvailable()`, `StyleBar()` und `ApplyBarStyle()` mit den Atlanten `ui-castingbar-filling-standard` (Füllung, gold), `ui-castingbar-background` (±1 px), `ui-castingbar-frame` (±2 px), Höhe 11 px, Fallback auf eine schlichte Leiste, wenn ein Atlas fehlt. Den Ansatz übernehmen und in TWF als eigenes Hilfsmodul aufbauen. Alle Werte (Atlasnamen, Ränder, Höhe) kommen in `Config.lua`.
  - **Gelb/Gold** = die originale Füllung `ui-castingbar-filling-standard`.
  - **Getestet (T8c) ✔:** Grün = `ui-castingbar-filling-channel`, Rot = `ui-castingbar-interrupted`, Gold = `ui-castingbar-filling-standard`; alle drei vorhanden und passend.
  - **Rot und Grün im selben Stil, wenn möglich:** Blizzard hat dafür vermutlich eigene Cast-Bar-Füllungen, z. B. für unterbrochene (rot) und kanalisierte (grün) Zauber. Ob es die auf Forever gibt und wie sie heißen, muss getestet werden (`C_Texture.GetAtlasInfo`).
  - Fallback, falls es keine roten/grünen Atlanten gibt: die goldene Füllung entsättigen und einfärben, oder eine schlichte Leiste in Rot/Grün. Das wird nach dem Test entschieden.
- Umschalten Tank ↔ DD/Heal (Button im TWF-Fenster) wirkt sofort auch auf die Nameplates.
- **Welche Gegner bekommen eine TWF-Nameplate:** alle Gegner, die **im Kampf** sind, also grün, gelb und rot (bestätigt). Gegner außerhalb des Kampfs bekommen keine TWF-Nameplate.
- Die **Liste bleibt wie gehabt**: nur Problem-Gegner, Grün nur mit „Alle Kämpfe zeigen“.
- Gegner **ohne Bedrohungsdaten**: **blau** (bestätigt). Gemeint sind Gegner, die im Kampf sind, aber nicht mit dir bzw. deiner Gruppe, z. B. ein Mob, der gegen einen Fremden kämpft.
- **Inhalt der TWF-Nameplate** (bestätigt):
  - **Name** des Gegners
  - **Leben in %**
  - **Zauberleiste nur beim eigenen Ziel**; alle anderen Gegner bekommen keine Zauberleiste.
  - Das Ziel bekommt eine **TWF-Nameplate mit eigener Zauberleiste** (bestätigt). Bei einem Zielwechsel wandert die Zauberleiste mit.
  - *(Vorschlag Claude, offen)* Die Zauberleiste kommt ebenfalls im Cast-Bar-Stil (gleiches Hilfsmodul wie der Lebensbalken), unter dem Lebensbalken.
  - Technisches Risiko: Name, Leben und Zauberinfo (`UnitCastingInfo`) könnten im Kampf geheim sein. Prüfen, ob sich geheime Werte direkt anzeigen lassen (`SetText`/`SetValue`), ohne sie auszuwerten (Test 3 erweitern).
- Farben kommen aus `Config.lua` und gelten **gleich für Liste und Nameplates**.
- Offene Fragen:
  - Weitere Inhalte (z. B. Symbole): folgen ggf.
- **Technisches Risiko (Test 3):** `UnitHealth`/`UnitHealthMax` könnten im Kampf geheim sein. Prüfen, ob dann wenigstens `StatusBar:SetValue(geheimerWert)` funktioniert. Wenn beides nicht geht, muss eine Alternative besprochen werden.

## L (neu). Aggro-Ziel am Mob (vom Nutzer beschlossen 2026-10-12, ersetzt Version 1)
Die Markierung hängt nur noch am **Mob**, nicht mehr am Spieler. Keine freundlichen Nameplates, kein Gruppenfenster.
- **Tank-Modus:**
  - Greift der Mob **nicht dich** an (Heiler, DD oder ein zweiter Tank hat ihn), steht als **zweite Zeile über dem Mobnamen**: **Rollensymbol + Name des Angegriffenen**.
  - Bei einem zweiten Tank: Tank-Symbol + sein Name.
  - Der **eigene Name steht nie** dort. Greift der Mob dich an, bleibt die Zeile leer.
  - Spielername in **Klassenfarbe** (zum Start).
- **DD/Heal-Modus:**
  - Bei jedem Mob im Kampf **nur das Rollensymbol** dessen, der ihn hält (Tank, DD, Heiler), **mittig über** dem Mobnamen, ohne Name.
  - Hältst du den Mob selbst: **erst mal nichts**.
- **Ohne gesetzte Rolle:** DD-Symbol.
- **Beim blauen Balken keine Anzeige** (Nutzer-Entscheid 2026-10-13): Bist du selbst nicht im Kampf mit dem Mob, erscheinen weder Symbol noch Name. (Kurz eingebaut war ein Weg über das Ziel des Mobs; wieder entfernt, weil er in Instanzen nicht geht und es überall gleich sein soll.)
- **TWF-Liste:** bleibt, wie sie ist; **zusätzlich** das Symbol vor dem Mobnamen (kein Spielername).
- **Ein-/ausschaltbar:** Checkbox „Aggro-Ziel anzeigen“ (`symbolMarks`, Standard an) im Abschnitt Nameplates.
- Symbolsatz und Größen in `Config.lua` (`C.SYMBOLS`, `C.SYMBOL_LAYOUT`), leicht austauschbar.
- Umsetzung: `Symbols.lua` (Zeile über dem Mobnamen), `Detection.lua` (`ns.aggroHolder`), Symbolfeld in `List.lua`.
- Stand: ✅ umgesetzt, im Spiel getestet und committet am 2026-10-13; laut Nutzer auch in der Instanz getestet (2026-10-13).
- Beim Test angepasst: Symbol über dem Mob 20 px, Spielername in normaler Schriftgröße, Symbol in der Liste 18 px mit 5 px Abstand; Schlachtzugsymbol in der Liste abgeschaltet (`C.ROW.SHOW_RAID_MARK = false`), bis forever-bugs#166 behoben ist.

## M. Hinweis-Fenster: alle nötigen Spiel-Optionen (vom Nutzer beschlossen 2026-10-04) — ✅ umgesetzt 2026-10-04 (im Spiel getestet; freundliche Nameplates werden geprüft, sobald L die Einstellung `symbolMarks` bringt; Zurückstellen alter Werte kommt mit L; Knopf „Spiel-Optionen öffnen“ bleibt, entschieden 2026-10-13)
**Änderung 2026-10-12:** Freundliche Nameplates werden **nicht mehr verlangt** (Nutzer-Entscheid, Schritt zurück zusammen mit L). Geprüft werden derzeit nur die Gegner-Nameplates. Hatte TWF die freundlichen Nameplates eingeschaltet, stellt es einmalig den alten Wert zurück.
- Das bestehende Hinweis-Popup beim Login (heute nur „Gegner-Nameplates an“, CVar `nameplateShowEnemies`) wird erweitert: Es nennt **alle Spiel-Optionen**, die TWF für einen sauberen Betrieb braucht.
- Neu dazu: **Nameplates für Spieler (freundliche Nameplates)** müssen an sein (für L, Symbol über dem Kopf).
- **Vorher genau ermitteln (Analyse + Test auf Forever):** Welche Optionen bzw. CVars braucht TWF wirklich, wofür, und was passiert, wenn eine fehlt? Kandidaten:

  | Option (Spielmenü) | CVar | wofür | Status |
  |---|---|---|---|
  | Gegner-Nameplates | `nameplateShowEnemies` | Erkennung, TWF-Nameplates (J/K) | heute schon im Hinweis |
  | Freundliche Nameplates | `nameplateShowFriendlyPlayers` (Forever, T9); `nameplateShowFriends` gibt es dort nicht | Symbol über dem Spieler (L) | **neu** |
  | Nameplates immer anzeigen (nicht nur im Kampf) | `nameplateShowAll` | Gegner erkennen, bevor sie angreifen? | prüfen, ob nötig |
  | Sichtweite der Nameplates | `nameplateMaxDistance` | wie weit TWF Gegner sieht | prüfen |
  | Nameplates hinter Wänden | `nameplateOccludedAlphaMult` | nur Optik, für TWF evtl. egal | prüfen |
  | Ggf. Gegner-Begleiter/Totems/Minions | `nameplateShowEnemyPets` u. a. | prüfen | prüfen |

- **Robust gegen Umbenennungen (Beta):** Pro Option steht in `Config.lua` eine Liste möglicher CVar-Namen; TWF nimmt den ersten, den es gibt.
- Das Ergebnis der Analyse kommt als **feste Liste in `Config.lua`** (Single Source): CVar, Sollwert, wofür, ab welcher Funktion nötig.
- **Prüfung beim Start (bestätigt):** Bei jedem Login bzw. `/reload` prüft TWF, ob alle Spiel-Optionen so stehen, wie das Addon sie braucht. Das Popup erscheint nur, wenn etwas fehlt.
- **Erneute Prüfung beim Schließen des Einstellungsfensters (bestätigt):** Wurde z. B. eine Funktion eingeschaltet, die eine weitere Spiel-Option braucht, erscheint der Hinweis direkt danach.
- **Nur was gebraucht wird (bestätigt):** Der Hinweis prüft nur, was die **eingeschalteten** Funktionen brauchen (z. B. freundliche Nameplates nur, wenn die Symbol-Markierung aus L an ist).
- **Statusliste mit Knopf (bestätigt):** Das Popup zeigt jede Option als Zeile mit Status ✔/✘ und hat einen Button **„Jetzt einschalten“** (nur außerhalb des Kampfs). TWF merkt sich die alten Werte und stellt sie wieder her, wenn die Funktion ausgeschaltet wird (siehe J).
- **Checkbox „nicht mehr zeigen“ entfällt (bestätigt):** Das Popup kommt nur, wenn etwas nicht passt, deshalb wird die Checkbox nicht mehr gebraucht.
  - Folgen: Der Befehl `/twf hint reset` und die Einstellung `db.hideNameplateHint` sind dann überflüssig. Der alte Key in vorhandenen SavedVariables wird einfach ignoriert (kein Absturz, Regel 10/26).
  - `/twf hint` **bleibt** als Test-Befehl (bestätigt).
  - **(bestätigt)** `/twf hint` öffnet das Popup **immer**, auch wenn alles passt, damit man die Statusliste (✔/✘) zum Testen sieht. Er erscheint nicht in der Spieler-Hilfe.
- Texte im Popup zweisprachig (G).

## N. Name bei Gegnern außerhalb des Kampfs (vom Nutzer beschlossen 2026-10-13)
- Problem: Aus der Ferne zeigt das Spiel den Namen über dem Gegner. Kommt man näher, erscheint die Nameplate (deren Blizzard-Optik TWF ausblendet), und der Name ist weg, bis der Kampf beginnt und die TWF-Nameplate erscheint.
- **Anforderung:** Gegner **außerhalb des Kampfs** zeigen im TWF-Modus **nur ihren Namen** (kein Balken), **so wie im Original**: **rot** für feindliche, **gelb** für passive/neutrale Gegner.
- Sobald der Kampf beginnt, erscheint wie bisher die TWF-Nameplate mit Balken.
- Umsetzung (2026-10-13): TWF zeichnet den Namen **selbst**, in derselben Schrift und an derselben Stelle wie bei der vollen TWF-Nameplate, nur ohne Balken; Farbe über `UnitSelectionColor(unit)` (lesbar getestet: Farbe, Reaktion, Feind). Blizzards eigener Namenstext der Nameplate (`UnitFrame.name`) war ein erster Versuch und ist **grau**, deshalb verworfen.
- Stand: ✅ umgesetzt, im Spiel getestet, Baseline `twf-baseline-2026-10-13`.

## O. Hinter Wänden keine TWF-Nameplates (vom Nutzer beschlossen 2026-10-13)
- **Präzisiert vom Nutzer (2026-10-13):** Hinter Wänden soll nur der **Name der Zwischenebene** verschwinden (Gegner außerhalb des Kampfs, nicht anvisiert). Das **Schlachtzugsymbol bleibt sichtbar**. (Erste Fassung „gar nichts anzeigen“ war zu weit gegriffen.)
- Hintergrund: Blizzard dunkelt Nameplates hinter Wänden nur ab (`nameplateOccludedAlphaMult`, beim Nutzer 0.4). Der TWF-Name im Nur-Name-Zustand ignoriert Blizzards Deckkraft (für kräftiges Rot) und wäre hinter Wänden voll sichtbar.
- Umsetzung (2026-10-13): `nameplate:GetAlpha()` ist lesbar (gemessen: frei 0,6, hinter einem Baum 0,23). `ns.isOccluded()` in `Nameplates.lua` erkennt verdeckte Nameplates an der Deckkraft (Schwelle `C.NAMEPLATES.OCCLUDED_ALPHA = 0.5`); dann blendet TWF den Namen im Nur-Name-Zustand aus. Schlachtzugsymbol, Balken (Kampf/Ziel) und Aggro-Zeile bleiben wie sie sind. Die Spiel-Option wird nicht verändert.
- Stand: ✅ umgesetzt, im Spiel getestet, Baseline `twf-baseline-2026-10-13`. Balken im Kampf/beim Ziel bleiben hinter Wänden sichtbar (vom Nutzer bestätigt).

## P. Aggro in % links im TWF-Balken (vom Nutzer beschlossen 2026-10-16)
- **Anforderung:** Im TWF-Balken steht **links die eigene Aggro in %**, **rechts** wie bisher das **Leben in %**.
- Wert: eigene Bedrohung auf den Mob (`UnitDetailedThreatSituation('player', nameplateN)`, skalierter Prozentwert; 100 % = du hast bzw. ziehst die Aggro). Leer, solange du nicht auf der Bedrohungsliste stehst (blauer/grauer Balken).
- Einstellung: Checkbox **„Aggro-% am Balken“** im Abschnitt Nameplates, Standard **an** (`db.threatPct`).
- Geheime Werte werden nur an den Text weitergereicht (`SetFormattedText`), nie verglichen. Beleg, dass es auf WoW Forever geht: Threat Plates 13.3 und Forever Threat 1.23 zeigen den Wert an (nur angesehen, kein Code übernommen; Threat Plates ist GPL).
- Werte in `C.NAMEPLATES.THREAT_PCT_X` / `THREAT_PCT_FORMAT`; Debug-Meldungen (einmalig): Wert geheim, Anzeige fehlgeschlagen; Umschalten der Checkbox.
- **Getestet 2026-10-17 (draußen, allein):** Über `nameplateN` sind Prozent, Roh-Prozent und Rohwert von `UnitDetailedThreatSituation` **geheim**, aber **live**: Der Rohwert eines **nicht anvisierten** Mobs steigt sichtbar mit (an `SetFormattedText` weitergereicht, Weihe auf zwei Mobs). TWF zeigt also auf allen Nameplates aktuelle Aggro-% – andere Addons (NKThreat, Tiny Threat Plus, ThreatDiff) halten das auf Forever für unmöglich, weil sie mit den Werten rechnen wollen (Abstand zum Zweiten); Rechnen/Vergleichen bleibt verboten.
- **Instanz-Test 2026-10-17:** Aggro-% erscheinen und ändern sich auch in der Instanz, auch bei nicht anvisierten Mobs (Nutzer).
- Stand: ✅ gebaut 2026-10-16, getestet allein, in der Gruppe und in der Instanz (2026-10-17). In 0.3 pro Zustand schaltbar (V).

## T. Anderer Tank hält den Mob: braun (vom Nutzer beschlossen 2026-10-16, war Idee I5)
- **Nur Tank-Modus.** Hält ein **anderer Spieler mit der Rolle Tank** (`UnitGroupRolesAssigned`) den Mob, wird aus **Rot → Braun**, an der Nameplate **und in der Liste** (braune Zeile, eigener Tooltip). **Kein Blinkrahmen** bei braun. **Warnton bleibt** (braun zählt wie eine Verschlechterung von grün).
- Ziehst du dem anderen Tank gleich die Aggro ab (Stufe 1 → gelb), bleibt der Balken **gelb** und bekommt einen **gelb blinkenden** Rahmen (`C.NAMEPLATES.ALARM_PULL`) statt des roten.
- Hält ihn ein DD/Heiler oder hat der andere Tank keine Rolle zugewiesen: unverändert rot. **DD/Heal-Modus unverändert.**
- Umsetzung: `ns.withOtherTank` + `ns.groupRole` in `Detection.lua` (eine Quelle für Liste und Nameplates; Rollenabfrage aus `Symbols.lua` dorthin verschoben), Halter über das vorhandene `ns.aggroHolder`. Farbe `C.COLOR.brown`, Füllung entsättigt + getönt wie Blau/Grau.
- Stand: ✅ gebaut 2026-10-16, in der Gruppe (braun + gelb blinkend beim Abziehen) und in der Instanz (braun) getestet (Nutzer, 2026-10-17).

## U. Fremde Mobs dunkelgrau (vom Nutzer beschlossen 2026-10-16, war Idee I2)
- Mobs, die einer **anderen Gruppe gehören** (keine EP, keine Beute; im Original ausgegraut), bekommen einen **dunkelgrauen Balken** (`C.COLOR.foreign`), **ohne Ampelfarbe und ohne Blinkrahmen** (Variante a).
- Sie erscheinen **nicht in der Problem-Liste** und lösen keinen Warnton aus, auch wenn du auf ihrer Bedrohungsliste stehst.
- Erkennung: `ns.isForeign` (`UnitIsTapDenied`) in `Detection.lua`; lesbar über Nameplate-Token, auch im Kampf (getestet 2026-10-16). Geheim/unlesbar gilt als „nicht fremd“.
- Debug: einmalige Meldung „Fremder Mob erkannt“. Tooltip „TWF-Nameplates“ erklärt den dunkelgrauen Balken (DE/EN).
- Stand: ✅ gebaut 2026-10-16, draußen getestet („passt“). In Instanzen nicht relevant (keine fremden Gruppen).

## V. Aussehen pro Zustand einstellbar, Reiter im Einstellungsfenster, Rolle Tank/DD/Heal (vom Nutzer beschlossen 2026-10-17, Version 0.3)
- **Einstellungsfenster mit Reitern** „Allgemein“ und „Nameplates“, beide gleich groß (760 px breit, Höhe = längster Inhalt, springt beim Reiterwechsel nicht). Die Höhe passt sich an „Farben gleich“ an: an = eine Tabelle (niedriger), aus = drei Tabellen (Nutzer, 2026-10-17). „Allgemein“ in drei Spalten (`{ type = 'column' }` in `C.OPTIONS`).
- **Reiter Nameplates:** Tabelle mit **einer Spalte pro Zustand** (Sicher, Unsicher, Problem, Anderer Tank, Ziehst vom Tank, Nicht mit dir, Außer Kampf, Fremde Gruppe) und den Zeilen **Farbe** (Klick → Blizzards Farbwähler, auf Forever getestet), **Deckkraft** (Anzeige in %, Klick → Popup mit Schieberegler 0–100 %), **Blinken** (Checkbox), **Rahmenfarbe** (nur sichtbar, wenn Blinken an; Farbwähler), **Balken zeigen** (Checkbox; aus = nur der Name).
- **Checkbox „Farben für alle Modi gleich“** (Standard an): eine Tabelle für alle Modi, Farben wie bisher an die Ampel-Bedeutung gebunden (Tank: Rot = Aggro verloren; DD/Heal: Rot = Aggro gezogen). **Aus:** drei Tabellen untereinander (Tank, DD, Heal), jede mit eigenen Werten; in DD/Heal sind „Anderer Tank“ und „Ziehst vom Tank“ ausgegraut. Die gespielte Rolle ist mit „(aktiv)“ markiert.
- **Knopf „Farben zurücksetzen“** im Reiter Nameplates: alle Tabellen auf Standard (= Aussehen wie 0.2).
- **Deckkraft:** Ziel und hinter Wänden weiter als Regler unter „Allgemein“ (Ziel gilt auch hinter Wänden); sonst die Deckkraft des Zustands. Regler „andere Gegner“ entfernt.
- **Entfernt:** Checkbox „Rot blinkender Rahmen“ (S) und „Balken auch außerhalb des Kampfs“ (Q) – beides steckt jetzt in der Tabelle (Blinken pro Zustand, „Balken zeigen“ bei „Außer Kampf“). Feste Rahmen `ALARM`/`ALARM_PULL` und feste Füllungen ersetzt: alle Balken entsättigt + getönt (`C.NAMEPLATES.FILL`), Blinkstärke/-tempo in `C.NAMEPLATES.BLINK` (vorbereitet, später pro Zustand einstellbar).
- **Dein Ziel bekommt immer einen Balken**, auch wenn „Balken zeigen“ für seinen Zustand aus ist (wie bisher beim grauen Ziel).
- **Rolle dreiteilig** Tank / DD / Heal: Einstellungsfenster (drei Knöpfe), Knopf im TWF-Fenster schaltet reihum, `/twf role` ebenso. DD und Heal verhalten sich bei der Aggro gleich, nur die Farben können getrennt sein.
- **Liste:** Punktfarbe folgt der Balkenfarbe des Zustands.
- **Umstieg von 0.2** (einmalig, `PlateStates.lua`): Deckkraft „andere Gegner“ → Deckkraft aller Zustände, „Rot blinkender Rahmen“ aus → Blinken aus, „Balken außerhalb des Kampfs“ an → „Balken zeigen“ bei „Außer Kampf“.
- Umsetzung: neue Datei `PlateStates.lua` (Daten, Standardwerte, Umstieg), `Settings.lua` (Reiter, Tabelle, Farbwähler, Deckkraft-Popup), `Nameplates.lua` (Zustand → Aussehen), Debug-Code `PLATES` (022).
- **Ergänzt 2026-10-17:** Zeilen **„Aggro-%“** (Checkbox pro Zustand, Standard an) und **„Aggro-%-Farbe“** (Textfarbe pro Zustand, Farbwähler, nur sichtbar wenn Aggro-% an; Standard weiß). Checkbox „Aggro-% am Balken“ unter Allgemein entfernt; Umstieg: war sie aus, ist Aggro-% in allen Zuständen aus (`C.PLATE_VERSION` = 2). Zellen-Arten in `C.PLATE_ROWS` (`kind`, `field`, `needs`).
- Stand: ✅ gebaut und im Spiel getestet 2026-10-17: Tests 1–4 (Fenster/Bedienung, Wirkung am Balken, Modi, Umstieg von 0.2) und Instanz-Test (Ampel, Blinken, Aggro-%) i. O. (Nutzer). Veröffentlicht als 0.3.

## W. Fensterhöhe wächst mit der Zahl der Gegner (vom Nutzer beschlossen 2026-10-17, Version 0.3)
- Unter „Allgemein“ Abschnitt **„Fenster“** mit zwei Reglern (Anzahl, nicht %): **Min. Zeilen** (1–15, Standard 5) und **Max. Zeilen** (1–30, Standard 10). Die Regler ziehen sich gegenseitig mit, damit Min. ≤ Max. bleibt.
- Das TWF-Fenster ist mindestens so hoch wie für „Min. Zeilen“ und wächst **nach unten** mit der Zahl der Gegner bis „Max. Zeilen“; darüber wird abgeschnitten (Gesamtzahl im Kopf).
- **Testzeilen an:** Das Fenster zeigt immer „Max. Zeilen“ (Beispielzeilen werden wiederholt).
- Von Hand nur noch die **Breite** ziehbar; die gespeicherte Höhe (`db.height`) und die feste Grenze `C.ROW.MAX` entfallen.
- Umsetzung: `ns.heightForRows` (Window.lua), Höhe in `ns.refresh` (List.lua), Regler mit `count`/`keepBelow`/`keepAbove` (Config/Settings).
- Stand: ✅ gebaut und im Spiel getestet 2026-10-17, auch in der Instanz. Teil von 0.3.

## X. Live-Aggro-% in der Liste (vom Nutzer beschlossen 2026-10-17, Version 0.3)
- Jede Listenzeile zeigt **ganz links** deine **Live-Aggro in %**, dahinter Ampelpunkt, Symbol, Name.
- Checkbox **„Aggro-% in der Liste“** unter Allgemein → Anzeige, Standard **an**. Textfarbe = „Aggro-%-Farbe“ des Zustands aus der Tabelle (Reiter Nameplates).
- Wert aus `UnitDetailedThreatSituation('player', token der Zeile)`, geheim → nur an `SetFormattedText` weitergereicht (vor dem nil-Vergleich auf „geheim“ prüfen). Kein Wert → Feld leer, Zeile bleibt. Sortierung unverändert (nach Ampel).
- Testzeilen zeigen Beispielwerte (100/87/64 %).
- Offen/ungetestet: Zeilen, deren Token kein Nameplate ist (z. B. `party1target`, Mob ohne Nameplate) – liefern evtl. keinen Wert; Instanz.
- Stand: ✅ gebaut 2026-10-17, im Spiel getestet, auch in der Instanz (Nutzer: Aggro-% live auch bei nicht anvisierten Mobs, Ampel/Blinken, Liste/Fensterhöhe, keine Lua-Fehler). Teil von 0.3.

## Y. Übersetzungen über GitHub verbessern (vom Nutzer beschlossen 2026-10-17, Version 0.3)
- **Eine Datei pro Sprache:** `Locales/enUS.lua` (Vorlage, immer geladen = Rückfall), `deDE.lua`, `esES.lua` (esES + esMX), `frFR.lua`; gleiche Reihenfolge der Schlüssel, Kopf mit Regeln für Übersetzer. Vorher eine `Locales.lua`.
- **`TRANSLATING.md`** (DE/EN): Dateien, Regeln (Schlüssel nie ändern, `%s`/`%d`/`\n` behalten, keine `"`), Einreichen per „Edit this file“ → Pull Request, neue Sprache anlegen, Testen.
- **GitHub-Issue-Vorlage** „Übersetzung verbessern / Improve translation“ (`.github/ISSUE_TEMPLATE/translation.yml` im Repo).
- **Prüfskript 5** (`release/pruefung/5-sprachen.py`): Sprachdateien gegen die Vorlage, auch für eingereichte Übersetzungen.
- Patchnotes 0.3 verlinken die Anleitung in allen vier Sprachen. Skripte (Prüfung, Paket) können jetzt Unterordner.
- Stand: ✅ gebaut 2026-10-17, im Spiel getestet (nach Neustart alles auf Deutsch, keine Lua-Fehler; Nutzer). Issue-Vorlage und Anleitung wirken nach dem Push. Teil von 0.3.

## Z. Tank: Vorsprung statt Aggro-% (vom Nutzer beschlossen 2026-10-17, Version 0.4)
- **Balken:** Checkbox **„Tank: Vorsprung statt Aggro-%“** (Allgemein → Nameplates, Standard aus). Im **Tank-Modus** zeigt jeder Balken links statt der Aggro-% den **Vorsprung vor Platz 2** (Blizzard-Tooltip-Wert, z. B. 400 % = viermal so viel Bedrohung wie der Nächste) – aber nur, wenn **du den Mob hältst** (Aggro-Stufe ≥ unsicher, lesbar) und **nicht allein** bist (allein gibt es keinen Platz 2). Sonst die normalen Aggro-%.
- **Liste:** eigene Checkbox **„Tank: Vorsprung in der Liste“** (Allgemein → Anzeige, Standard aus), gleiche Regel.
- Farbe = vorhandene **Aggro-%-Farbe** des Zustands (kein eigenes Farbfeld, Nutzer-Entscheid). DD/Heal-Modus unverändert.
- Technik: `ns.leadValue` in `Detection.lua` (gemeinsam für Balken und Liste), Wert aus `UnitThreatPercentageOfLead` – über `target` lesbar, über Nameplates geheim (nur weitergereicht). Herkunft: Idee I14 / Spielerfrage „Tooltip 400 %, TWF 100 %“.
- Stand: gebaut 2026-10-17, in der Gruppe als Tank getestet: „scheint i. O.“ (Nutzer, 2026-10-17). Instanz-Gegenprobe: „scheint alles zu gehen“ (Nutzer, 2026-10-17). Allein: immer 100 %, kein „0 %“ – „scheint i. O.“ (Nutzer, 2026-10-18). Alle Tests bestanden. Teil von 0.4.

## AA. Restleben als Zahl oder in % (vom Nutzer beschlossen 2026-10-17, Version 0.4)
- Checkbox **„Leben in %“** (Allgemein → Nameplates, Standard **an** = wie bisher). **Aus:** rechts im Balken das **Restleben als Zahl** (z. B. „8240“), nur die aktuelle Zahl (kein „/ Maximum“, sonst zu eng neben den Aggro-%).
- Technik: `UnitHealth` ist geheim, lässt sich aber an `SetFormattedText` weitergeben (Test 2026-10-17: Zahl läuft live mit). Kürzen (8,2k) nicht möglich, weil Rechnen mit geheimen Werten verboten ist (Test mit `AbbreviateLargeNumbers` ohne Rückmeldung).
- Stand: gebaut 2026-10-17, im Spiel getestet: Zahl läuft mit, passt, % wieder umschaltbar (Nutzer, 2026-10-17). Teil von 0.4.

## AB. Rolle mit Gruppenrolle synchronisieren (vom Nutzer beschlossen 2026-10-17, Version 0.4, war Idee I15)
- Checkbox **„Rolle mit Gruppenrolle synchronisieren“** (Allgemein, Standard aus). An: Gruppenrolle im Spiel geändert (Porträt → Rolle, Gruppensuche) → TWF schaltet mit (Tank → Tank, Heiler → Heal, Schaden → DD); beim Einschalten sofort übernommen. Von Hand umschalten bleibt möglich; TWF folgt erst bei der nächsten Änderung der Gruppenrolle. Solo/ohne Rolle: keine Änderung.
- Gegenrichtung (TWF → Gruppenrolle, `UnitSetRole`) auf Forever für Addons gesperrt (getestet).
- Technik: Prüfung im TWF-Takt (`OnTick`, Window.lua), Zuordnung `C.ROLE_FROM_GROUP`.
- Stand: gebaut 2026-10-17, in der Gruppe getestet: Rollenwechsel per Porträt → TWF folgt, von Hand umschaltbar, Haken aus = kein Sync (Nutzer, 2026-10-17). Teil von 0.4.

## AC. Bedrohungs-Leiste als Modul (Fokus / Ziel) (vom Nutzer beschlossen 2026-10-18, aus Idee I4; gebaut in Version 0.5)
- **DESIGN-FREEZE 2026-10-18** (Nutzer): Design eingefroren, Git-Tag `twf-design-leiste-freeze`. Änderungen am Design nur noch auf ausdrückliche Ansage.
- **Design = Prototyp** `prototyp/TWFRennbahnTest/` (Stand 18.10.), Optik **genau wie dort**:
  - **Nur senkrecht** (Turm). Waagerechte Variante entfällt.
  - Größe wie eine **Seiten-Aktionsleiste** (Knopf-Breite, Höhe Knopf 1–12), Rahmen = **Knopf-Rand-Grafik**, kein eigener Hintergrund, Inhalt mittig (−3 px Versatz).
  - **Burgmauer-Turm** (symmetrischer Verband, Zinnen oben, rotes Glühen am Halter-Ende).
  - **Oben:** Rollensymbol des **Aggro-Halters** (egal welche Rolle), darunter nur **Vorsprung-%**.
  - **Auf dem Turm:** Mitspieler nach skaliertem % (Halter-Ende = Ziehgrenze), **alle Symbole gleich groß**, **Checkbox Rolle/Klasse** (Klassenwappen ~75 %), Namen als **Tooltip**, darunter im Tooltip die **% live** (Halter: Vorsprung; Nutzer 2026-10-18; bei geheimen Werten Tooltip-Zeile per `SetFormattedText`), keine % an den Symbolen (optional per Checkbox).
  - **Eigenes Symbol:** dünner **Goldring** (Rolle) bzw. eckiger Goldschein (Klasse), immer vorn; **Alarm ≥ 85 %: rot blinkend**. Warn-Blinken anderer nur bei Klassenwappen.
  - **Magnetisch andockbar** an die Seitenleiste (wandert mit, frei wegziehbar, bis 15 px einrasten, gespeichert, neu messen bei Leiste ein/aus, Bearbeitungsmodus, UI-Skalierung).
- **Modul:** ein Code, mehrfach verwendet: **Fokus-Leiste** und **Ziel-Leiste** (zwei Leisten), jede einzeln an/aus; zweite Leiste dockt an die erste bzw. an die Seitenleiste.
- **Einstellungen:** eigener **Reiter** (Leiste/Fokus), Sichtbarkeit **im Kampf / immer / aus**, Checkbox Rolle/Klasse, Checkbox %. Alle Werte in Config.lua, Texte in allen Sprachen.
- **Werte:** Fokus/Ziel für dich lesbar (getestet); Mitspieler-Werte + Instanz noch zu testen; bei geheimen Werten **Balken-Trick** (getestet). Ohne Gruppe: nur du am Halter-Ende.
- **Schlachtzugsymbol des Mobs** – zuerst unten in der Mauer, seit Test 2026-10-18 **außerhalb über der Leiste** (unten verdeckt es der Spiel-Tooltip) (Nutzer 2026-10-18: „soll immer dort mitkommen“; Ausnahme vom Design-Freeze auf ausdrückliche Ansage): über den Balken-Trick (8 Symbole als Streifen im Guckloch, StatusBar 0–8 ReverseFill), funktioniert mit geheimer Nummer und wechselt im Kampf mit (getestet am Fokus). Ohne Symbol bleibt die Stelle leer.
- **Klick auf das Halter-Symbol oben** schaltet die Symbole zwischen Rolle und Klasse um (Nutzer 2026-10-18; zusätzlich zur Checkbox).
- **Halter immer oben** (Nutzer 2026-10-18: „nur Tank-oben-Version“); `flip` aus dem Prototyp entfällt.
- **Ohne Fokus bzw. Ziel:** richtet sich nach der Einstellung Sichtbarkeit (Nutzer: „wie in den Einstellungen“) – „im Kampf“/„aus“ → nicht sichtbar, „immer“ → leere Leiste bleibt stehen (Auslegung Claude, beim Bau bestätigen lassen).
- **Offen:** Bauzeitpunkt/Version („schauen wir mal“).
- **Bau 2026-10-18 (Version 0.5, Nutzer):** Reiter Ansicht, Spalten Ziel/Fokus je Checkbox **„Ziel-Mauer aktivieren“ / „Fokus-Mauer aktivieren“** (Standard an). Zwei Leisten im Prototyp-Stil mit Überschrift „Fokus“ / „Ziel“, **Standard nebeneinander** (Fokus an der Seitenleiste, Ziel links daneben). Fokus-Leiste = Aggro des Fokus-Mobs, Ziel-Leiste = Aggro des aktuellen Ziels. Modul `Leiste.lua`, Werte `C.BAR`.
  - Technik: Gruppe = player, party1–4, pet; Halter über `UnitThreatSituation` (≥ 2, lesbar); Vorsprung `UnitThreatPercentageOfLead(halter, mob)` (geheim → nur weitergereicht, 0/leer → nichts); Turm-Höhe = skalierte Aggro per Balken-Trick; Alarm-Blinken nur, wenn der eigene Wert lesbar ist; Tooltip-% live per `SetFormattedText`; Schlachtzugsymbol unten per Balken-Trick; Andocken an Seitenleiste oder an die andere Leiste, „Alles fixieren“ sperrt das Ziehen.
  - **Fix 2026-10-19:** Nach echtem Spielstart waren die Leisten manchmal zu groß/verzerrt (gemessen, bevor die Aktionsleisten fertig waren; nach /reload ok). Jetzt Neuaufbau nach 3, 8 und 15 s **immer komplett inkl. Knopf-Rahmen** (19.10.: nach Spielstart war nur der Rahmen verzerrt, Maße gleich → Vergleich reichte nicht) und bei Größenänderung von Knopf 1 der Seitenleisten.
  - **Checkbox „Nur im Kampf sichtbar“** je Leiste (Ziel/Fokus, Nutzer 2026-10-18, Standard aus); Wechsel im TWF-Takt erkannt, angedockte Leiste rückt solange an die Aktionsleiste.
  - **Checkbox „Nur in einer Gruppe sichtbar“** je Leiste (Gruppe **oder Schlachtzug**, wie bei der Liste; Nutzer 2026-10-18, Standard aus).
  - **Schieberegler „Deckkraft“** je Leiste (10–100 %, Standard 100 %, ganze Leiste samt Symbolen; Nutzer 2026-10-18).
  - Noch nicht drin (aus AC): (Sichtbarkeit damit erledigt), Checkbox % an den Symbolen, Checkbox Rolle/Klasse (bisher nur Klick auf den Halter), Schlachtzug (raid1–40).
- Stand: gebaut 2026-10-18, **Test im Spiel offen**.

## AD. Einstellungen in drei Reitern (vom Nutzer beschlossen 2026-10-18, Version 0.5)
- Reiter **Allgemein** (Rolle, Rollen-Sync, Minimap-Button, **„Alles fixieren“** (umbenannt aus „Fenster fixieren“, aus Ansicht verschoben; sperrt später auch Fokus-/Ziel-Leiste, Nutzer 2026-10-18) | Anzeige: TWF-Nameplates, „Alle Gegner auflisten“ (umbenannt, vorher „Alle Kämpfe zeigen“, Nutzer 2026-10-18) | Warnung: Warnton | Werkzeuge: Position zurücksetzen (aus Ansicht verschoben, Nutzer 2026-10-18)), **Nameplates** (links Optionen: Leben in %, Tank-Vorsprung, Farben für alle Modi gleich | Mitte frei | rechts Deckkraft: Ziel, hinter Wänden; darunter „Farben zurücksetzen“ und Farbtabelle wie bisher; Aggro-Ziel nach Allgemein/Anzeige verschoben, Nutzer 2026-10-18), **Ansicht** in drei Spalten (Nutzer 2026-10-18): **Liste** (zuerst „Liste anzeigen“ = `shown`, wie /twf; dann „Nur im Kampf zeigen“, „Nur in einer Gruppe zeigen“ – wieder aus Allgemein hierher, wirken nur auf die Liste (Nutzer 2026-10-18); Aggro-%, Tank-Vorsprung, Ziel hervorheben, Min/Max-Zeilen (Überschriften „Fenster“ und „Aussehen“ entfernt – alles gilt für die Liste, Nutzer 2026-10-18), **Rahmenfarbe Ziel** (neues Farbfeld unter „Aktives Ziel hervorheben“), Deckkraft (umbenannt aus „Hintergrund“, einheitlich mit den Leisten), Skalierung; ganz unten Testzeilen (aus Allgemein verschoben)) | **Ziel** („tbd“) | **Fokus** („tbd“) – Ziel/Fokus sind die Plätze für die Leisten aus AC.
- **Neue Tabellenzeile „Lebensfarbe“** (Nutzer 2026-10-18): unter „Aggro-%-Farbe“, Textfarbe des Lebens rechts im Balken (% oder Zahl) pro Zustand/Rolle, nur bei „Balken zeigen“ bedienbar, Standard Weiß, „Farben zurücksetzen“ inklusive; Feld `healthColor`.
- Nur Anordnung geändert, Verhalten und gespeicherte Werte unverändert. Technik: `C.OPTIONS` je Reiter (`general`, `nameplates`, `view`), ein Baustein `buildOptions`. Neue Texte TAB_VIEW, SEC_VISIBILITY, SEC_LIST, SEC_ALERT, SEC_CONTENT, SEC_OPACITY (4 Sprachen).
- Stand: gebaut 2026-10-18, **Test im Spiel offen**.

## AE. Vorschau-Balken im Reiter Nameplates (vom Nutzer beschlossen 2026-10-18, Version 0.5, war Idee I8)
- Oben in der Mitte (freie Spalte zwischen Optionen und Deckkraft) ein **Muster-Nameplate** mit Beispielwerten („Beispiel-Gegner“, Leben 72 % bzw. 8240, Aggro-% je Zustand).
- Zeigt den **zuletzt geänderten oder mit der Maus berührten Zustand** (Spaltenkopf oder Zelle; bei drei Tabellen inkl. Rolle) und **bleibt dabei**, bis ein anderer Zustand dran ist (Nutzer 2026-10-18: nicht zurückspringen); solange **Farbwähler oder Deckkraft-Fenster offen** ist, wechselt sie nicht. Beim Öffnen: **„Sicher“**.
- Zeigt alles aus der Tabelle: Balkenfarbe, Deckkraft, Blinken + Rahmenfarbe, Aggro-% an/aus + Farbe, Lebensfarbe, „Balken zeigen“ aus = nur Name; dazu „Leben in %“ und „Tank: Vorsprung“. Live, auch beim Ausprobieren im Farbwähler. Darunter klein der Zustandsname (bei drei Tabellen mit Rolle).
- Technik: derselbe Balken-Aufbau wie im Spiel (`createPlate` in Nameplates.lua), Maler `ns.paintPreviewPlate`; Beispielwerte in `C.PLATE_TABLE.PREVIEW`.
- Stand: gebaut 2026-10-18, im Spiel getestet: „sieht gut aus“ (Nutzer, 2026-10-18).

## AF. Fenster „Was ist neu?“ (vom Nutzer beschlossen 2026-10-18, Version 0.5, wie bei CrittersBoard)
- Erscheint **einmal nach einem Update** (Vergleich `db.newsSeen` mit der TOC-Version), **2 s nach dem Login** (Nutzer: 5 s zu lang), **nie im Kampf**; das Hinweis-Popup zu den Spiel-Optionen (M) kommt **erst nach OK** (Nutzer 2026-10-18). **OK oder X** = gesehen bis zur nächsten Version. **`/twf news`** öffnet es jederzeit; `/twf news welcome` (Entwickler, nicht in der Hilfe) zeigt die Willkommensansicht.
- **Changelog-Form (Nutzer 2026-10-18: „professioneller“):** je Version Kopf in Gold (+ „NEU“), feste Abschnitte **Neu** (grün) / **Geändert** (blau) / **Behoben** (orange), Punkte „**Stichwort** – Erklärung“ (Stichwort weiß, Erklärung grau), Trennlinie zwischen Versionen; Texte `NEWS_<Version>_NEW|CHANGED|FIXED`, Farben in `C.NEWS`. 0.1–0.4 ebenso aufbereitet.
- Inhalt: **Kurzfassung aller Versionen, neueste oben, scrollbar** (Nutzer: Liste darf länger werden); Versionen seit dem letzten Besuch mit „NEU“ markiert (Update von ≤ 0.4: nur die aktuelle).
- **Willkommenstext neu (Nutzer 2026-10-18, „viel allgemeiner“):** Dank für die Wahl von TWF, kurz was TWF kann (Aggro im Blick / Für deine Gruppe / Ganz nach deinem Geschmack), „So geht’s los“ (Rolle, Zahnrad), „Deine Ideen zählen“ (Kommentar auf CurseForge); keine Schiebeleiste, Fenster so hoch wie der Text.
- **Erste Installation:** oben ein **einladender Willkommenstext**, aufgebaut wie die CurseForge-Beschreibung (Nutzer 2026-10-18): Aufhänger, fünf Punkte mit Stichwort in Ampelfarben (Live-Aggro, Ampel statt Zahlenwand, Kompakte Liste, Für Tanks, Ganz nach deinem Geschmack), „So geht’s los“ mit Rollensymbolen im Text (keine Emojis – Spielschrift kann sie nicht); **nur die Beschreibung, ohne Versionsliste**, Fenstertitel „Willkommen bei ThreatWall Forever“ (Nutzer 2026-10-18).
- Texte in allen Sprachen (`NEWS_<Version>`, `NEWS_WELCOME` …), Werte in `C.NEWS`, Modul `News.lua` (neue Datei → Spielneustart). Kurzfassung 0.5 beim Abschluss von 0.5 mit den Patchnotes abgleichen.
- Test 2026-10-18 (Nutzer): Text ok; Rollensymbole im Text größer (18 px); **„→“ erschien als Viereck** (Spielschrift kennt es nicht) → überall durch „>“ ersetzt (auch Tooltip Rollen-Sync seit 0.4), Prüfskript 5 meldet solche Zeichen jetzt als Fehler.
- Stand: gebaut 2026-10-18, im Spiel getestet inkl. Ablauf Neuigkeiten > OK > Hinweis-Popup: „sieht gut aus“ (Nutzer, 2026-10-18).

## AG. Listenzeile als Balken wie an den Nameplates (vom Nutzer beschlossen 2026-10-18, Version 0.5)
- Jede Zeile ist ein **Balken im Zauberbalken-Stil** (wie die TWF-Nameplates): **Farbe des Zustands** aus der Tabelle im Reiter Nameplates, **Füllung = Leben** des Gegners. Ampelpunkt entfällt.
- Auf dem Balken von links: **Schlachtzugsymbol** (Balken-Trick, damit Idee **I6 umgesetzt**) → **Aggro-%** bzw. Vorsprung (Textfarbe = Aggro-%-Farbe des Zustands) → **Rollensymbol** des Aggro-Halters → **Name**. Leere/abgeschaltete Felder nehmen keinen Platz weg.
- **Blinken wird nicht übernommen**, nur Farbe und Textfarben (Nutzer). Dein Ziel behält den pulsierenden Rahmen.
- Hat ein Gegner gerade keine Nameplate, behält die Zeile Leben, Symbol und % (sonst könnte der Token auf einen anderen Gegner zeigen; `t.fresh` in Detection.lua).
- Technik: gemeinsame Bausteine in Utils.lua `ns.makeCastBar`/`ns.tintCastBar` (Nameplates + Liste) und `ns.createRaidMark`/`ns.setRaidMark` (Liste + Leisten). **Marks.lua und `/twf mark` entfernt** (alte, gescheiterte Symbol-Wege).
- Stand: gebaut 2026-10-18, im Spiel getestet (Testzeilen, echte Mobs mit Symbol, keine Fehler): bestanden (Nutzer, 2026-10-18).

## AH. Versionshinweis über Gilde/Gruppe/Schlachtzug (vom Nutzer beschlossen 2026-10-18, Version 0.5, war Idee I16)
- Unsichtbare Addon-Nachricht (Präfix `TWF`, Inhalt `V:<Version>`): **einmal nach dem Einloggen an die Gilde** (falls in einer), **einmal beim Beitritt zu Gruppe/Schlachtzug**. Jedes TWF vergleicht; hört es eine **neuere** Version → **einmal pro Sitzung** Chat-Hinweis „Threat Wall Forever X ist verfügbar – du hast Y. Update über CurseForge.“ Hört ein neueres TWF eine **ältere** → antwortet einmal (Zufallsverzögerung 1–5 s, je Kanal höchstens 1 Nachricht pro 60 s).
- Im Kampf wird nicht gesendet (in Instanzen gesperrt); nach dem Kampf in der Gruppe nachgeholt. Kein realm-weiter Kanal.
- **Entwicklungsstand nie senden (Nutzer 2026-10-18):** Während der Entwicklung steht in der TOC `<Version>-dev` (z. B. `0.5-dev`, nach Release `0.6-dev`) → Versionscheck sendet nichts, hört aber zu (eigene Version ohne `-dev` verglichen). `paket-bauen.py` verweigert Pakete mit `-dev` → beim Abschluss Version auf die Release-Nummer setzen.
- Modul `Versionscheck.lua`, Werte `C.VERSIONCHECK`, Text `VERSION_NEWER` (4 Sprachen), Debug-Code 025.
- Stand: gebaut 2026-10-18, **getestet 2026-10-19:** Nutzer (0.5.1) lädt Spieler mit 0.5 in die Gruppe ein → Spieler bekommt den Hinweis. Wichtig: die Version liest das Spiel nur beim **kompletten Start** aus der TOC (nach TOC-Änderung reicht /reload nicht, sonst gilt noch die alte, z. B. -dev → sendet nichts).

## AI. Klassik-Liste für Ziel und Fokus (vom Nutzer beschlossen 2026-10-20, Version 0.6, war Idee I4)
- **ÄNDERUNG (Nutzer 2026-11-06), ersetzt die Checkbox-Lösung unten:**
  - Reiter Ansicht, Spalten Ziel und Fokus: Auswahl im Stil der Rollen-Knöpfe **„Mauer | Klassisch“** (Entweder-oder statt zusätzlicher Checkbox). Standard Mauer (wie heute). Die Mauer-Checkbox bleibt Ein/Aus der Anzeige (Vorschlag, Nutzer hat nicht widersprochen).
  - **Klassisch:** Mauer wird ausgeblendet, stattdessen öffnet sich ein **normales Fenster im Design der TWF-Liste** (Inhalt wie unten „Fenster im alten Stil“). Zurück auf Mauer = Fenster zu, Mauer wieder da.
  - **Zeilen 1–15** wie bei der Liste (die offene Frage „0“ entfällt).
  - **Jedes Fenster individuell gestaltbar**, getrennt für Ziel- und Fokus-Fenster (Nutzer 2026-11-06): **Min./Max. Zeilen, Hintergrund-Deckkraft, Skalierung, Zeilenhöhe, Breite, Aggro-% in der Zeile, Vorsprung** (statt Aggro-%, wie `listLead`).
  - Sortierung bleibt wie unten beschlossen (Halter oben, `C_Secrets` als Weiche, lesbar = echte Sortierung, Boss = grob nach Status).
  - **Entschieden (Nutzer 2026-11-06):** Einstellungen in der Spalte Ziel bzw. Fokus, **nur sichtbar bei „Klassisch“** (Einstellungs-Baukasten braucht abhängige Zeilen); **Breite per Ziehen am Fenster** wie bei der Liste; Checkbox **„Begleiter auflisten“ bleibt** (Pet als eigene Zeile).
  - Vor dem Bau: Solo-Test `C_Secrets` (Teil 1 „Tests für die Klassik-Liste“); Bauplan als Stichpunkte → Freigabe.
  - **Gebaut in 0.6-dev (2026-11-06, Nutzer: „bau es schon mal fertig“; im Spiel ungetestet, nicht committet):**
    - Settings.lua: Optionen sitzen in eigenen Plätzen, `showIf = { key, value }` blendet Zeilen aus ohne Lücke; `buildOptions` liefert Höhe als Funktion.
    - Config.lua: `targetStyle`/`focusStyle` ('wall'/'classic', `C.BAR_STYLES`), je Fenster `<key>Classic{MinRows,MaxRows,Alpha,Scale,RowHeight,Threat,Lead,Pets}`, Position/Breite in `db.classicPos`; Spalten Ziel/Fokus per `barColumn` erzeugt; `C.CLASSIC`.
    - Leiste.lua: `ns.barWanted(key)` (an + Kampf/Gruppe, für beide Darstellungen), Mauer nur bei 'wall'; `ns.roleAtlas` öffentlich.
    - **Klassik.lua (neu, TOC → Spielneustart nötig):** zwei Fenster im Listen-Design; Kopf „Ziel/Fokus“ + Schlachtzugsymbol + Gegnername; Zeilen nur für Einheiten auf der Bedrohungsliste (`ns.groupUnits()` inkl. Schlachtzug, Begleiter pet/partypetN/raidpetN); Balken = skalierte Aggro (Halter rot + Goldrahmen, sonst grau), Rollensymbol, Name in Klassenfarbe, rechts Aggro-% bzw. beim Halter Vorsprung. Sortierung: Halter, dann alle lesbar → nach Aggro, sonst nach Stufe, dann Tank/Heiler/DD. Verschieben/Breite wie Liste, „Alles fixieren“ gilt; Deckkraft der Spalte gilt fürs ganze Fenster.
    - Texte DE/EN/ES/FR (20 neue Schlüssel).
    - Nachtrag 2026-11-06 (Nutzer): Reihenfolge in Ziel/Fokus wie bei der Liste – Checkboxen (an, Darstellung, Kampf, Gruppe, Aggro-%, Vorsprung, Begleiter), darunter die Schieberegler (Deckkraft, Min./Max. Zeilen, Hintergrund, Skalierung, Zeilenhöhe), zuletzt **Checkbox „Testzeilen“** je Fenster (`ns.state.<key>ClassicTest`, nicht gespeichert; Beispielzeilen `C.CLASSIC.TEST_ROWS` bis Max. Zeilen, Fenster sichtbar auch ohne Kampf/Gruppe).
    - Nachtrag 2026-11-06 (Nutzer): **Zeilenhöhe bei Ziel/Fokus entfernt** (Fenster nutzen `db.rowHeight` der Liste); Hintergrund-Regler heißt wie bei der Liste „Deckkraft“ (`MENU_BACKGROUND`). Liste: „Liste anzeigen“ → **„Liste aktivieren“** (4 Sprachen) + Leerzeile (`type = 'spacer'`), damit „Nur im Kampf“ in allen drei Spalten gleich hoch steht.
    - Nachtrag 2026-11-06 (Nutzer): Bei „Klassisch“ nur noch **ein** Regler „Deckkraft“ (Fensterhintergrund); die Deckkraft der Mauer (`<key>BarAlpha`) erscheint nur bei „Mauer“ und wirkt nicht mehr aufs Klassik-Fenster. Leerzeile vor „Min. Zeilen“ (nur Klassisch), damit der Regler auf der Höhe von „Min. Zeilen“ der Liste steht.
    - **Einstellungen optisch vom Nutzer abgenommen 2026-11-06** („sieht erst mal ok aus“).
    - **Solo-Funktionstest 2026-11-06 bestanden:** Testzeilen mit Halter oben; Verschieben + Breite bleiben nach /reload; Regler (Zeilen, Deckkraft, Skalierung, Begleiter); eigene Zeile im Kampf; Umschalten zurück auf Mauer.
    - Nachtrag 2026-11-06 (Nutzer): Beschriftung „Ziel-/Fokus-Mauer aktivieren“ → **„Ziel aktivieren“ / „Fokus aktivieren“** (EN Enable target/focus, ES Activar objetivo/foco, FR Activer la cible/le focus). Tooltips beschreiben weiter die Mauer.
    - Offen: Gruppen-/Boss-/Instanztest.
- **Einstellungen, Reiter Ansicht:** in den Spalten **Ziel** und **Fokus** je eine Checkbox **„Klassik-Liste“** direkt unter der Mauer-Checkbox, Standard **aus**.
- **Ist die Checkbox gesetzt, tauchen darunter auf:** ein **Schieberegler Anzahl Zeilen 0–15** und eine Checkbox **„Begleiter auflisten“** (Pet als eigene Zeile). Ohne Haken sind beide ausgeblendet (Einstellungs-Baukasten braucht dafür abhängige Zeilen).
- **„Nur im Kampf“, „Nur in Gruppe“ und „Deckkraft“** der Spalte gelten **gemeinsam** für Mauer und Klassik-Liste.
- **Fenster im alten Stil:** ein Gegner (Ziel bzw. Fokus), darunter pro Gruppenmitglied eine Zeile: Rolle/Klasse, Name in Klassenfarbe, Balken mit Aggro, Aggro-%; Aggro-Halter oben und markiert. Kopf: Name des Gegners, Schlachtzugsymbol. Optik wie das TWF-Fenster. Einzeln verschiebbar/fixierbar, Position gespeichert. Unabhängig von der Mauer.
- **Sortierung:** Mitspieler-Werte sind vermutlich geheim (Mauer nutzt den Balken-Trick) → vorher in der Gruppe testen, ob sie über `target`/`focus` lesbar sind (siehe I14, Test 1). Lesbar = echte Sortierung; sonst grob nach lesbarem Status (hält Aggro > drüber > hoch > niedrig), innerhalb fest (Tank, Heiler, DDs).
- Offen: Was bedeutet Anzahl **0** (nur Kopf/Halter? oder Mindestwert 1)?
- **Konzeptphase (Nutzer 2026-10-20).** Erkenntnisse aus fremdem Code (nur gelesen, nichts übernommen):
  - **Forever Threat 1.23:** Halter oben (`UnitIsUnit(einheit, mob.."target")`, lesbar), dann lesbare Zeilen nach Bedrohung, gesperrte Zeilen am Ende alphabetisch nach Einheit. Kein Sync.
  - **NKThreat 2.17.1:** sortiert nur, wenn **alle** Zeilen lesbar sind, sonst Gruppenreihenfolge. Kein Sync (Addon-Nachrichten nur für Versionsprüfung). Nutzt **`C_Secrets.ShouldUnitThreatValuesBeSecret(unit, mob)`** / **`ShouldUnitThreatStateBeSecret`** (vorab fragen, ob gesperrt) und **`UnitThreatLeadSituation(unit, mob)`** (Tank-Vorsprung als Stufe 0–3). Laut Kommentar: Status von Spieler/Pet/Mitspielern meist lesbar; **Zahlen lesbar gegen normales Ziel (kein Boss)**; Nameplate, die nicht Ziel ist → nur Status; `targettarget` gesperrt.
  - Folge, falls bestätigt: für das Ziel **echte Sortierung**, nur bei Bossen grob nach Status (Weg C), `C_Secrets` als Weiche.
  - **Gruppen-Sync** (I14 Stufe 2) wäre im Instanzkampf vermutlich gesperrt → Test unten.

# Teil 3 — Ideen (keine Anforderungen)

## Ideen I1 – I15 und weitere
**Alles hier ist nur besprochen** (Nutzer, 2026-10-13: „alles, was wir gerade reden, ist Ideen“). Eine Idee wird erst zur Anforderung, wenn der Nutzer das ausdrücklich sagt. Einiges muss vorher im Spiel getestet werden.

- ~~**I1 Farbverlauf des Lebensbalkens nach Bedrohung**~~ — ❌ **verworfen (Nutzer, 2026-10-17): anders gelöst** (Aggro-% live im Balken + Farbe/Aggro-%-Farbe pro Zustand, Anforderungen P/V). (Idee des Nutzers, 2026-10-13; **keine Anforderung**, erst testen): Statt der festen Ampelstufen ein Verlauf grün → gelb/orange → rot nach dem Bedrohungs-Prozentwert (den zeigt Blizzards Tooltip am Gegner). Rechnen mit geheimen Werten ist verboten; möglicher Weg: **Farbkurve** (`C_CurveUtil.CreateColorCurve`, Punkte 0/50/100 %), das Spiel wertet den geheimen Wert aus (`K:Evaluate(prozent):GetRGB()`), TWF reicht nur die Farbe an den Balken. Braucht eine neutrale, einfärbbare Füllung (wie heute Blau/Grau). Vorher im Kampf testen (Zeilen stehen im Chat-Verlauf vom 2026-10-13 und hier):
  1. `/run S=function(v)return issecretvalue and issecretvalue(v)and"GEHEIM"or tostring(v)end print("S bereit")`
  2. `/run local a,b,c,d,e=UnitDetailedThreatSituation("player","target")print("tankt",S(a),"status",S(b),"prozent",S(c),"roh%",S(d),"wert",S(e))` → „prozent“ GEHEIM/Zahl = weiter, nil = Idee tot
  3. `/run print("Kurve:",C_CurveUtil and C_CurveUtil.CreateColorCurve and"JA"or"nein")`
  4. `/run K=C_CurveUtil.CreateColorCurve()K:AddPoint(0,CreateColor(0,1,0))K:AddPoint(50,CreateColor(1,.8,0))K:AddPoint(100,CreateColor(1,0,0))Q=Q or UIParent:CreateTexture()Q:SetSize(40,40)Q:SetPoint("CENTER",0,120)Q:SetColorTexture(1,1,1)print("bereit")`
  5. `/run local _,_,p=UnitDetailedThreatSituation("player","target")print("Ergebnis:",pcall(function()Q:SetVertexColor(K:Evaluate(p):GetRGB())end))` → true + Quadrat ändert die Farbe = machbar

- **I2 Fremde Gegner erkennbar machen** — ✅ **zur Anforderung U geworden (2026-10-16, dunkelgrau)**. (Idee des Nutzers für den nächsten Fix, 2026-10-13; **noch keine Anforderung**): Im Blizzard-Original sieht man an der Nameplate, ob ein kämpfender Gegner der eigenen Gruppe „gehört“ (EP/Beute) oder jemand anderem; fremde Gegner sind dort meist **grau**. Bei den TWF-Nameplates fehlt diese Information. Technik-Idee: `UnitIsTapDenied(unit)` (wahr = gehört anderen); vorher im Kampf testen, ob der Wert über `nameplateN` lesbar oder geheim ist. Zu klären: TWF nutzt Grau heute für „dein Ziel außerhalb des Kampfs“ und Blau für „kämpft, aber nicht mit dir“ → Farbbelegung neu ordnen.
  - **Getestet 2026-10-16 (draußen):** `UnitIsTapDenied` ist über `target` **und über den Nameplate-Token lesbar**, auch wenn du selbst im Kampf bist (Ausgabe `true`/`false`, nicht geheim). Hinweis: Die Nameplate hat evtl. kein `namePlateUnitToken`, Token über `UnitFrame.unit` holen. Ausweichweg falls später geheim: Blizzards Balkenfarbe (grau 0.9/0.9/0.9) lesen, wie ForeverThreatPlate.
  - Alte Testzeile (fremden Gegner im Kampf anvisieren): `/run S=function(v)return issecretvalue and issecretvalue(v)and"GEHEIM"or tostring(v)end print("fremd (target):",S(UnitIsTapDenied("target")))` und für alle Nameplates: `/run for _,p in ipairs(C_NamePlate.GetNamePlates())do local u=p.namePlateUnitToken print(u,S(UnitIsTapDenied(u)))end`

- ~~**I3 Weitere Sprachen**~~ — ❌ **geschlossen (Nutzer, 2026-10-17): vier Sprachen reichen fürs Erste; weitere Sprachen können Spieler selbst über GitHub beitragen (Anforderung Y).** (Idee des Nutzers, 2026-10-13; **keine Anforderung**, Details werden erst geklärt, wenn es umgesetzt wird): Spielertexte zusätzlich auf **Spanisch, Französisch, Russisch und Chinesisch**. Umschaltung wie bisher über die Spielsprache, Englisch bleibt der Rückfall, Debug-Texte bleiben Deutsch. — **Spanisch und Französisch umgesetzt in 0.3 (2026-10-17)**; Russisch und Chinesisch weiter Idee.

- **I4 Drei Fenster: Problem-Liste, Fokus-Liste, Ziel-Liste** — ✅ **zur Anforderung AI geworden (2026-10-20, Klassik-Liste, Version 0.6)**. (Idee des Nutzers, 2026-10-13):
  - **Fenster 1, wie heute:** das TWF-Fenster mit den Problem-Gegnern. Bleibt unverändert.
  - **Fenster 2, Fokus (neu, per Option einschaltbar):** klassische Bedrohungsliste für das **Fokus-Ziel**. Das Fokus-Ziel wird dafür als Quelle aufgenommen.
  - **Fenster 3, Ziel (neu, per Option einschaltbar):** klassische Bedrohungsliste für das **aktuelle Ziel**, ein Single-Target-Fenster analog Omen.
  - „Klassische Liste“ = pro Gruppenmitglied eine Zeile bzw. ein Balken für **einen** Gegner, sortiert nach Bedrohung.
  - Beide neuen Fenster sind **einzeln schaltbar**, Standard: aus.
  - Zu klären mit dem Nutzer: Was steht in einer Zeile (Name in Klassenfarbe, Balken, Prozent, Kennzeichen für den Tank)? Wie viele Zeilen (z. B. Top 5/10 im Schlachtzug)? Gleicher Look wie das TWF-Fenster? Jedes Fenster einzeln verschiebbar/skalierbar/fixierbar, mit eigener gespeicherter Position? Was zeigt ein Fenster, wenn es kein Fokus bzw. kein Ziel gibt (ausblenden)? Gelten „Nur im Kampf“ / „Nur in Gruppe“ auch für die neuen Fenster?
  - Vorher testen: Welche Werte gibt der Client über `focus` und `target` für die **einzelnen Gruppenmitglieder** heraus? Über `target` war „tankt ja/nein“ lesbar, über `nameplateN` nur die einfache Stufe. Sind **Bedrohungs-Prozent** der Gruppenmitglieder lesbar oder geheim? (Die Mitbewerber melden, dass Werte z. B. bei Bossen geheim sind und die Liste dann unsortiert bleibt.) Geheime Werte lassen sich evtl. direkt an Balken/Text weiterreichen (wie beim Leben), dann aber ohne Sortierung.
  - **Test 2026-10-18 (allein, draußen, Nutzer als Tank):** `UnitDetailedThreatSituation('player', X)` über `target` **komplett lesbar** (true 3 100 255 277), über `focus` ebenfalls (true 3 100 255 221), auch wenn der Fokus-Mob **nicht** das Ziel ist (true 3 100 255 49). → Für den eigenen Spieler sortierbar. Widerspricht der I14-Notiz vom 17.10. (dort über target % und Roh-% GEHEIM; Ort nicht notiert, vermutlich Gruppe/Instanz). **Offen:** Werte der Gruppenmitglieder (`partyN`) über target/focus, Instanz, Boss.
  - **Fokus-Rennbahn (besprochen 2026-10-18, Skizze des Nutzers; noch keine Anforderung):** statt Omen-Liste für den Fokus eine Linie: **Tank fest an einem Ende**, die anderen als Rollensymbole auf der Linie, Abstand zum Tank = wie knapp es ist; Namen am Symbol (waagerecht: senkrecht geschrieben), **eigenes Symbol hervorgehoben**. Wünsche des Nutzers: Ausrichtung **waagerecht oder senkrecht** + Tank-Seite einstellbar; **% als Checkbox**; **alle Fokus-Einstellungen in eigenem Reiter**; **Ziehgrenze dynamisch** (Nahkampf 110 %, Fernkampf 130 %, Schurke anders als Magier); Linie **stylisch** (Vorschläge in der Vorschau: Glutspur, Burgmauer, schlanke Spur); **Sichtbarkeit: im Kampf / immer / aus**. Vorschau als Widget im Chat gebaut.
  - Ziehgrenze, Vorschlag Claude: Position aus dem **skalierten %** (`UnitDetailedThreatSituation`, 100 % = zieht) – das Spiel rechnet Nah-/Fernkampf-Abstand schon ein (auch Jäger im Nahkampf), dann ist der Tank selbst die Ziehgrenze. Alternative: Roh-% + Grenze pro Klasse (`UnitClass`, lesbar), bei Hybridklassen ungenau.
  - **Entscheidungen Nutzer 2026-10-18:** Ziehgrenze über **skaliertes %** („3 klingt gut“); Linien-Stil vorerst **nur Burgmauer**. Status weiter: Idee, Anforderung noch nicht ausgesprochen; Lesbarkeit für Mitspieler (Gruppentest) offen.
  - **Optik-Test im Spiel (2026-10-18, Test-Addon `TWFRennbahnTest`, Demo):** Standard **senkrecht** als **Turm** (liegende Ziegel im Verband, Zinnen oben); oben **Rollensymbol des Aggro-Halters** (egal welche Rolle), darunter nur **Vorsprung-%** (ohne Text), dann der Turm; **kein Rahmen um den Tank**. Kompakt: **keine % und keine Namen** an den Symbolen, Name als **Tooltip**; auf dem Turm wahlweise Klassen- oder Rollensymbole (Klassenwappen ~75 % Größe) → **Checkbox „Rolle/Klasse“ im Reiter Fokus**. Fenster skalierbar über Griff unten rechts. Rollensymbole gefallen dem Nutzer.
  - **Weitere Optik-Entscheidungen (2026-10-18):** Standard **Rollensymbole**; Fenster **eng** um den Turm (1-px-Rand, ~2 px breiter als die Mauer, Titel „Fokus“ zentriert, Skalier-Griff klein außen an der Ecke); **eigenes Symbol**: dünner **goldener Ring** (1–3 px, Rolle) bzw. eckiger goldener Schein (Klasse), immer **vorn**; bei **Alarm (≥ 85 %) blinkt er rot**; Warn-Blinken der anderen nur bei Klassenwappen (bei Rollensymbolen störte es); unbekannte Befehle abfangen.
  - **DESIGN FESTGELEGT (Nutzer 2026-10-18: „merk dir diesen Stand, das soll das Design der Leiste sein“):** Referenz-Code = `prototyp/TWFRennbahnTest/` (Kopie des Test-Addons, Stand 18.10., nicht im Paket). Umsetzung in TWF als **ein Modul „Leiste“**, mehrfach verwendbar mit Quelle `focus` bzw. `target` → z. B. **zwei Leisten** (Fokus + Ziel), jede eigen ein-/ausschaltbar, beide andockbar (zweite Leiste dockt an die erste bzw. an die Seitenleiste). Demo-Daten im Prototyp; echte Werte über Balken-Trick (geheime Werte) bzw. lesbare target/focus-Werte. Status: Design fest, Anforderung zum Bauen noch nicht ausgesprochen.
  - **Fenster als „Leiste“ (2026-10-18, im Spiel getestet, Nutzer: „sieht gut aus“):** Größe von den Seitenleisten-Knöpfen abgelesen (Breite = Knopf, Höhe = Knopf 1 bis 12; beim Nutzer 44 × 562), Rahmen = Knopf-Rand-Grafik (Atlas `UI-HUD-ActionBar-IconFrame-AddRow`) per `SetTextureSliceMargins` auf Fenstergröße gezogen und wie am Knopf versetzt, kein eigener Hintergrund; Inhalt −3 px Versatz (Grafik rechts dicker); Turm symmetrischer Verband (Ziegelbreite ungerade, 2 Ziegel + Fuge), endet auf ganzer Reihe, gleicher Abstand zum Rahmen; Symbole aus Turmbreite gerechnet, **alle gleich groß** (eigenes nur am Goldring erkennbar); Fenster erst nach Messung (1 s) sichtbar. **Magnetisches Andocken:** links an die linke sichtbare Seitenleiste (Abstand wie zwischen den Leisten), wandert mit; frei wegziehbar, bis 15 px wieder einrasten; gespeichert; neu messen bei Leiste ein/aus, Bearbeitungsmodus, UI-Skalierung. Kein Skalier-Griff mehr.
  - **Technik-Erkenntnisse:** Masken-Texturen (`AddMaskTexture`) hinken beim Verschieben ein Bild hinterher → Ring stattdessen aus `TempPortraitAlphaMask` **als normale Textur** (weißer Kreis, einfärbbar). Rollensymbol-Atlas: sichtbarer Kreis ≈ 74 % des Feldes (Rest durchsichtig) → Ringgröße daran ausrichten. Positionen auf ganze Pixel runden + gerade Ringgröße gegen Flackern.
  - **Mauer-Ansicht für das TWF-Fenster (Idee Nutzer 2026-10-18; vom Nutzer als Zukunftsidee zurückgestellt, Test-Fenster wieder entfernt):** pro Problem-Mob ein Turm nebeneinander (Mauer wird mit jedem Mob breiter, Min/Max wie Zeilen), darauf wandern nur Klassensymbole. Offen: ersetzt die Liste oder zweite Ansicht? Mob-Kennung über dem Turm (Name/Schlachtzugsymbol)?
  - **Durchbruch Balken-Trick (getestet 2026-10-18, draußen, allein, Test-Addon `TWFRennbahnTest` → Fenster „Mauer-Test“):** Symbol an die Füllung (`GetStatusBarTexture()`, Anker TOP) eines **unsichtbaren senkrechten StatusBar** hängen und den **geheimen** Wert per `SetValue` geben → **das Spiel positioniert das Symbol selbst**, ohne dass das Addon den Wert liest. Bedrohung über `nameplateN` für `player`: GEHEIM, `SetValue` angenommen. Leben (`UnitHealthMax`→`SetMinMaxValues`, `UnitHealth`→`SetValue`, geheim): Totenkopf wanderte sichtbar mit dem Leben nach unten. Eigenes Klassensymbol stand allein korrekt oben (100 %). → Fließende Positionen auf **jedem** Mob möglich, nicht nur Ziel/Fokus. Offen: Mitspieler-Werte (`partyN` über Nameplate) in der Gruppe, Instanz.
  - Aufbau: **ein** Modul für die klassische Liste (z. B. `ThreatList.lua`), das zweimal verwendet wird (Quelle `focus` bzw. `target`), kein doppelter Code (Regel 2). Fenster-Rahmen vom bestehenden TWF-Fenster wiederverwenden. Werte in `Config.lua`, Texte in allen Sprachen, abgeschaltete Fenster kosten keine Leistung.

- **I5 Eigene Balkenfarbe, wenn ein anderer Tank den Mob hält** — ✅ **zur Anforderung T geworden (2026-10-16, Farbe braun)**. (Idee aus der Konkurrenzanalyse, vom Nutzer als „sehr gute Idee“ bewertet, 2026-10-13; **keine Anforderung**):
  - Heute ist ein Mob im Tank-Modus **rot**, sobald du ihn nicht hältst, auch wenn ihn der zweite Tank sicher hat. Das ist ein Fehlalarm, vor allem in Schlachtzügen mit zwei Tanks.
  - Neu: Hält ein **anderer Spieler mit der Rolle Tank** den Mob, bekommt der Balken eine eigene Farbe (Vorschlag: Lila, wie bei „Forever: Threat (Plates & Bar)“).
  - Technik ist vorhanden: `ns.aggroHolder` + `UnitGroupRolesAssigned` (wie beim Aggro-Ziel). Eine Quelle für Liste und Nameplate.
  - Zu klären: genaue Farbe; ob der Mob dann in der **Liste** überhaupt erscheint (kein Problem → eher nicht, außer bei „Alle Kämpfe zeigen“); ob der Warnton ausbleibt; Verhalten im DD/Heal-Modus (dort ist „Tank hält ihn“ schon grün); Füllung im Zauberbalken-Stil (lila gibt es nicht als Atlas → entsättigt + getönt wie Blau/Grau).

- **I6 Schlachtzugsymbol auch in der Liste anzeigen** — ✅ **umgesetzt in Anforderung AG (2026-10-18, Balken-Trick)**. (Idee des Nutzers, 2026-10-13; **keine Anforderung**): An der TWF-Nameplate ist das Symbol jetzt sichtbar, in der Liste fehlt es noch (dort per `C.ROW.SHOW_RAID_MARK = false` abgeschaltet).
  - **DURCHBRUCH 2026-10-18 (Test-Addon `TWFRennbahnTest`, Fokus, Nutzer):** Symbol-Nummer `GetRaidTargetIndex('focus')` war GEHEIM (Chat zeigte es auch nach dem Kampf geheim). Vergleich: V1 eigene Rechnung → Fehler „arithmetic on secret“; V2 `SetRaidTargetIconTexture` → kein Fehler, zeichnet nichts; V3 Dateiname aus Nummer → Fehler „Cannot set texture to a secret string“; **V4 Balken-Trick → zeichnet korrekt, auch im Kampf**. V4 = acht Einzelsymbole (`UI-RaidTargetingIcon_1..8`) als Streifen in einem Guckloch (`SetClipsChildren`), unsichtbarer StatusBar 0–8 mit `SetReverseFill`, Streifen an der Füllung verankert, `SetValue(geheimeNummer)` → das Spiel schiebt das richtige Symbol ins Guckloch. **Symbolwechsel im Kampf: wechselt sofort mit** (Mauer, V4, Fokus; Nutzer 2026-10-18). Damit lösbar: I6 (Symbol in der Liste), Symbol in der Fokus-/Ziel-Leiste. **Über `nameplateN` (für die Liste) ebenfalls getestet 2026-10-18: richtige Symbole außer und im Kampf, Wechsel im Kampf ok**; mit Symbol geheim, ohne Symbol lesbar nil (TWF erkennt also, ob markiert). Nameplates gibt es nur für Gegner auf dem Bildschirm → in der Liste den letzten Wert behalten (der Balken hält ihn), beim Wiedersehen auffrischen. Offen: Instanz. Prototyp aufgeräumt (Testreihen raus, Symbol in der Mauer bleibt).
  - Hürde: An der Nameplate zeichnet **Blizzard** das Symbol selbst (`UnitFrame.RaidTargetFrame`), dort muss TWF nichts lesen. Für die Liste braucht TWF die **Symbol-Nummer** (`GetRaidTargetIndex`), und die war im Kampf geheim (forever-bugs#166, Stand 13.10. offen). Blizzards Element lässt sich nicht einfach in die Liste kopieren.
  - Wege zum Testen: (1) erneut prüfen, ob die Nummer inzwischen lesbar ist; (2) Nummer **merken, solange sie lesbar ist** (außerhalb des Kampfs bzw. beim Ereignis `RAID_TARGET_UPDATE`) und im Kampf aus dem Merkzettel anzeigen, Zuordnung über GUID bzw. Token (in Instanzen ist die Gegner-GUID geheim → dort evtl. nur über den Token); (3) prüfen, ob sich ein geheimer Index direkt an eine Textur weiterreichen lässt (bisher nein, siehe `Marks.lua`).

- **I7 Schalter „Balken auch außerhalb des Kampfs zeigen“** — ✅ **zur Anforderung Q geworden (2026-10-16)**. (Wunsch eines Spielers, vom Nutzer als „gute Idee, zum Einschalten“ bewertet, 2026-10-16; **keine Anforderung**): Heute zeigt TWF bei Mobs außerhalb des Kampfs nur den Namen (Anforderung N), auch wenn die Blizzard-Nameplate schon sichtbar ist. Mit dem Schalter bekämen diese Mobs schon vorher einen Balken.
  - Gedacht als Einstellung, **Standard aus**; dann ändert sich für bisherige Nutzer nichts.
  - Offene Punkte (erst klären, wenn es umgesetzt wird): Farbe des Balkens vor dem Kampf (neutral grau wie beim Ziel?), Verhalten hinter Wänden (wie Anforderung O).
  - Verwandt: Die **Reichweite** der Nameplates bestimmt allein Blizzard (`nameplateMaxDistance`, Classic Era Standard 20 m, max. 41 m); ob WoW Forever mehr zulässt, ist noch ungetestet. TWF prüft selbst keine Entfernung.

- ~~**I8 Vorschau im Einstellungsfenster**~~ — ❌ **vorerst verworfen (Nutzer, 2026-10-17).** (Idee des Nutzers, 2026-10-16; **keine Anforderung**): Beispiel-Balken mit festen Testwerten (Ziel grün, anderer Gegner rot mit Blinkrahmen, hinter Wand gelb, anderer Tank braun, außerhalb des Kampfs grau), die sich sofort mit Reglern und Checkboxen ändern (Deckkraft, Aggro-%, Blinkrahmen, graue Balken, Rolle).
  - Aufbau: Bau-Code des TWF-Balkens aus `Nameplates.lua` in eine gemeinsame Funktion ziehen, die auch die Vorschau nutzt (kein doppelter Code). Liest keine Spielwerte.
  - Zu klären, wenn es umgesetzt wird: im Fenster (300 px breit, wird länger), weniger Balken, oder eigenes kleines Fenster daneben; Deckkraft wirkt auf dem dunklen Fensterhintergrund anders als vor der Spielwelt.

- ~~**I9 Leuchtender bzw. pulsierender Rahmen statt Blinken**~~ — ❌ **vorerst verworfen (Nutzer, 2026-10-17)**; Testerkenntnisse bleiben unten stehen. (Idee des Nutzers, 2026-10-17; **keine Anforderung**, „haut mich noch nicht um“): In der Tabelle statt Checkbox „Blinken“ eine Auswahl „Rahmen: aus / leuchten / pulsieren / blinken“ (evtl. „laufende Punkte“ wie LibCustomGlow).
  - Getestet 2026-10-17: Atlanten `UI-HUD-ActionBar-Proc-Loop-Flipbook`, `UI-HUD-ActionBar-IconFrame-Flash`, `bags-glow-white` vorhanden, `Nameplates-SelectionHighlight` nicht. `bags-glow-white` gestreckt um den Balken gefiel nicht.
  - Besser: weicher Schein aus vier Verlaufsstreifen (`SetGradient`, Farbe → transparent nach außen) + runde Ecken aus Vierteln von `Interface\GLUES\MODELS\UI_Draenei\GenericGlow64` (`SetTexCoord`). Ecken wirkten kleiner als die Streifen → Streifenbreite/Eckengröße/Zuschnitt abstimmen.
  - **Wichtig:** Alpha-Animation direkt auf Verlaufs-Texturen macht sie weiß → Schein in einen eigenen Rahmen legen und nur den Rahmen pulsieren lassen.
  - Testskripte (Probebalken, Regler `G(Streifen, Zuschnitt, Ecke, Helligkeit)`) stehen im Chatverlauf vom 2026-10-17.

- **I10 Warnungen pro Zustand: Warnton, Kanal, Bildschirmrand** — ✅ **abgeschlossen 2026-11-08: umgesetzt als AJ (Warnton wählbar), AK (Bildschirmrand), AL (nur in Gruppe), Version 0.7; Ton pro Zustand entfällt.** (Idee des Nutzers + Konkurrenzanalyse, 2026-10-17; **keine Anforderung**):
  - Heute: ein fester Warnton (Sound-ID 8959) über den **Master-Kanal** (`C.ALERT_CHANNEL = 'Master'`) – genau das wurde bei Omen3 bemängelt (zu laut, folgt nicht der Effekt-Lautstärke).
  - **Tabelle im Reiter Nameplates** bekommt pro Zustand zwei Zeilen: **„Warnton“** (Auswahl aus 6–10 Blizzard-Tönen oder „aus“, mit **Probehören**) und **„Bildschirmrand“** (Checkbox; Rand leuchtet/pulsiert in einer Farbe, wenn ein Mob in diesen Zustand wechselt). Beispiel: „Problem“ = Alarm + roter Rand, „Knapp“ = kein Ton.
  - **Lautstärke:** Addons können keine Lautstärke pro Ton setzen → stattdessen Auswahl **„Kanal“** (Master/Effekte/Musik/Umgebung/Dialog), Standard **Effekte**; die Lautstärke regelt der Spiel-Regler des Kanals. Trick über kurzzeitiges Umstellen der Spiel-Lautstärke: nicht empfohlen.
  - **Bildschirmrand:** Vollbild-Textur, nur der Rand leuchtet; Farbe pro Zustand, Stärke/Deckkraft, einmal aufblitzen oder pulsieren solange das Problem besteht. Blizzard-Grafik dafür vorher auf Forever testen.
  - **„Warnton nur in Gruppe“** (bei ThreatMaster bemängelt: Ton auch solo, obwohl das Fenster auf „nur in Gruppe“ steht) – vom Nutzer zum Anschauen zusammen mit I10 (2026-10-17). Vorschlag: Checkbox, oder einfacher: Warnton nur, wenn auch das Fenster sichtbar ist. Vorher prüfen, ob der Ton heute bei verstecktem Fenster kommt.
  - Später evtl.: eigene Sounddateien.
  - Vor dem Bauen: Test im Spiel, welche Töne es auf Forever gibt und wie der Bildschirmrand aussieht.
  - **Test 2026-11-08:** `PlaySound(8959/8960/12867,"SFX")` gehen. `SOUNDKIT`-Suche (WARN/ALERT/ALARM/READY/GONG/BELL/HORN) liefert 15 Töne: 8959 RAID_WARNING, 8960 READY_CHECK, 12867 ALARM_CLOCK_WARNING_2, 18871 ALARM_CLOCK_WARNING_1, 12889 ALARM_CLOCK_WARNING_3, 12197 RAID_BOSS_EMOTE_WARNING, 37666 UI_RAID_BOSS_WHISPER_WARNING, 15273 GM_CHAT_WARNING, 44292 UI_GARRISON_TOAST_INVASION_ALERT, 188250 BEHAVIORAL_NOTIFICATION_WARNING, 139828 QUEST_SESSION_READY_CHECK, 28814 UI_PET_BATTLES_TRAP_READY, 73280/73281 UI_ORDERHALL_TALENT_READY_TOAST/CHECK, 315306 HOUSING_HOUSE_UPGRADES_UPGRADE_READY_TOAST. Weitere Töne (Spieldateien per `PlaySoundFile`, eigene .ogg, LibSharedMedia) noch ungetestet.
  - **Favoriten des Nutzers (2026-11-08, mit einem Test-Addon, danach gelöscht, „die sind schon mal gut“):** 8959 RAID_WARNING, 12867 ALARM_CLOCK_WARNING_2, 12889 ALARM_CLOCK_WARNING_3, 12197 RAID_BOSS_EMOTE_WARNING, 15273 GM_CHAT_WARNING, 44292 UI_GARRISON_TOAST_INVASION_ALERT, 73280 UI_ORDERHALL_TALENT_READY_TOAST, 73281 UI_ORDERHALL_TALENT_READY_CHECK → Kandidaten für die Tonauswahl in I10.
  - **Bildschirmrand, Test 2026-11-08 (Test-Addon „TWF Rand-Test“, nur im Spielordner):** Arten Blizzard „Wenig Leben“ / „Kontrollverlust“ (eingefärbt), **eigener Rand** (4 Farbverläufe an den Kanten, 120 px), Text Mitte (RaidNotice); Blinken einmal / 3x / pulsieren / dauer; Stärke 40/70/100 %. Nutzer: **„eigener Rand ist cool“**, Wunsch: **jede Farbe** wählbar (Farbwähler wie bei den Nameplate-Farben).
  - **Entscheidung Nutzer 2026-11-08 („ok wir übernehmen …“):** nur **eigener Rand**; Einstellungen: **Ein/Aus**, **Farbe per Farbwähler**, **Deckkraft per Regler**, Blinken als Auswahl **„Einmal | Pulsieren“** (3x und Dauer entfallen). Noch offen: Wann genau (Gelb und Rot oder nur Rot?), eine Farbe oder je Zustand, wie lange Pulsieren läuft, Platz in den Einstellungen.
  - Sprachausgabe (`C_VoiceChat.SpeakText`): alte Schreibweise mit `Enum.VoiceTtsDestination` gibt es auf Forever nicht (Fehler 2026-11-08); neue Schreibweise ungetestet.

- **I11 Fenster nur in Instanzen** — ✅ **zur Anforderung AM geworden (2026-11-08, Version 0.7)**. (aus der Konkurrenzanalyse – bei Forever Threat gewünscht und eingebaut; vom Nutzer auf die Ideenliste gesetzt 2026-10-17; **keine Anforderung**): Weitere Checkbox **„Nur in Instanzen“** unter Allgemein → Anzeige (Dungeons/Schlachtzüge, evtl. Schlachtfelder), kombinierbar mit „nur im Kampf“ und „nur in Gruppe“. Technik: `IsInInstance()` ist offen lesbar. Aufwand klein. Offene Frage: nur das Fenster (Vorschlag) oder auch die Nameplates?

- **I12 Spott-Hinweis** (aus der Konkurrenzanalyse – ForeverThreat erkennt Spott/Tank-Wechsel; vom Nutzer zum Anschauen vorgemerkt 2026-10-17; **keine Anforderung**):
  - Spottet ein Gruppenmitglied, erscheint kurz über dem Mob bzw. in der Liste ein Hinweis wie **„Spott: Name“**, evtl. mit Ton (passt zu I10). Optional: Hinweis, wenn **du** spottest und der Mob nicht wechselt.
  - Technik: Kampflog ist auf Forever gesperrt → wie ForeverThreat über das Ereignis `UNIT_SPELLCAST_SUCCEEDED` (Mitspieler hat einen Zauber gewirkt) und eine Liste der Spott-Zauber-IDs (Krieger: Spott/Spöttischer Schlag/Herausforderungsruf, Druide: Knurren/Herausforderndes Gebrüll, Paladin falls vorhanden, Begleiter). Ob ein Spott **widerstanden** wurde, ist ohne Kampflog kaum erkennbar.
  - **Vorher testen:** Sind Zauber-ID und Ziel des Mitspielers auf Forever lesbar oder geheim (draußen und in Instanzen)?
  - Aufwand mittel; Nutzen vor allem für Tanks (Schlachtzug, Tank-Wechsel).
  - **Wege (besprochen 2026-10-18):** **A** Spott über Zauber erkennen (`UNIT_SPELLCAST_SUCCEEDED` + Spott-ID-Liste, Mob über Ziel des Mitspielers bzw. `UnitIsUnit`); **B** Tank-Wechsel über Aggro-Halter (vorhandene Erkennung wie Zustand „anderer Tank“, kein Test nötig, Ursache unbekannt); **C** Kombination B + A, dazu eigener Spott ohne Wechsel nach ~0,5 s → „Spott widerstanden?“. Empfehlung C, bei geheimer Zauber-ID nur B. Offen: Darstellung (Text über Mob, Liste blinkt, Ton → I10).
  - **Test 1 (offen, braucht Gruppe; Nutzer macht ihn später):** `/run local f=CreateFrame("Frame")f:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")f:SetScript("OnEvent",function(_,_,u,_,i)if u=="player" or u:find("^party")then print(u,issecretvalue(i) and "GEHEIM" or i)end end)` – Zauber-ID für player/partyN lesbar oder GEHEIM? Draußen + Instanz.

- **I13 Begleiter-Bedrohung (Pet)** (aus der Konkurrenzanalyse – Hunter Threat, ForeverThreat, BlizzThreatPlates; vom Nutzer zur gesonderten Betrachtung vorgemerkt 2026-10-17, **ggf. zusammen mit den Fenstern (I4)**; **keine Anforderung**):
  - Heute zeigt TWF nur **deine** Bedrohung. Jäger/Hexenmeister, deren Begleiter tankt, sehen dann Rot, obwohl alles in Ordnung ist.
  - Möglich: Option „Begleiter zählt mit“ – hält dein Pet den Mob, ist das kein Problem (eigener Zustand oder grün; Technik wie beim zweiten Tank, `UnitThreatSituation('pet', mob)`); evtl. Pet-Bedrohung in % im Balken/in der Liste; bei I4 (Fokus-/Ziel-Liste) das Pet als eigene Zeile.
  - Vorher prüfen: Werte für `pet` über Nameplates lesbar/geheim?

- **I14 Abstand zum Zweiten (Threat Differential), ggf. mit Gruppen-Sync** — ✅ **abgehakt 2026-11-08 (Nutzer): umgesetzt über Anforderung Z (Vorsprung in Liste `listLead` und Nameplates `plateLead`), Mauer (Halter mit Vorsprung, 0.5) und Klassik-Fenster (Vorsprung beim Halter, AI). Sync (Stufe 2) überflüssig; DD-Abstand steckt in den skalierten Aggro-%. Rest-Idee „Warnung Vorsprung unter X %“ nicht übernommen.** (Top-Wunsch der Community – NKThreat, ThreatDiff, alte WeakAura; vom Nutzer „sollten wir uns wirklich noch mal anschauen“, 2026-10-17; **keine Anforderung**):
  - **Stufe 1 – ohne Sync, eigenes Ziel:** Über `target` sind die Bedrohungswerte **aller Gruppenmitglieder** lesbar (andere Addons zeigen so eine Ziel-Liste) → TWF rechnet den Abstand selbst: Tank „+25 % Vorsprung“, DD „noch 22 % bis Aggro“.
  - **Stufe 2 – Sync für andere Mobs:** Bei nicht anvisierten Mobs ist der eigene Wert geheim → selbst mit dem Wert von Platz 1 nicht rechenbar. Lösung: **wer den Mob im Ziel hat** (meist der Tank), liest dort alle Werte, rechnet die Rangliste und schickt sie per Addon-Nachricht (unsichtbar, Gruppe/Schlachtzug) an alle; Empfänger ordnen „Ziel von Spieler X“ per `UnitIsUnit(nameplateN, 'partyXtarget')` ihrer Nameplate zu (GUID in Instanzen geheim). Kein Anfragen nötig – jeder TWF-Nutzer verteilt regelmäßig die Rangliste seines Ziels (alle 0,5–1 s, Nachrichten sind gedrosselt).
  - Grenzen: nur TWF-Nutzer liefern Daten (Tank sollte TWF haben); geheime Werte lassen sich nicht verschicken.
  - **Vorher testen:** (1) Prozent/Rohwerte aller Gruppenmitglieder über `target` lesbar? (2) Dürfen Addons auf Forever **im Kampf in Instanzen** Nachrichten schicken (Retail/Midnight schränkt das ein)? (3) `UnitIsUnit(Nameplate, 'party1target')` lesbar?
  - **Durchbruch 2026-10-17 – Vorsprung fertig vom Spiel:** Ein Spieler (der Nutzer als Tank) sah im Blizzard-Tooltip **400 %**, auf der TWF-Nameplate **100 %**. Beides stimmt: TWF zeigt den skalierten Wert (100 % = du hast die Aggro), der Tooltip den **Vorsprung vor Platz 2** (400 % = 4× so viel Bedrohung wie der Nächste). Das Spiel liefert den Vorsprung **fertig ausgerechnet**: `UnitThreatPercentageOfLead('player', mob)` – TWF muss nicht rechnen, kein Sync nötig.
    - Getestet: über `target` **lesbar** (671 %, damit sogar Vergleiche/Warnschwellen möglich); über den **Nameplate-Token GEHEIM** → auf allen Nameplates und in der Liste **anzeigbar** (wie die Aggro-%), aber nicht vergleichbar. Skaliertes % und Roh-% waren über `target` dabei GEHEIM. Ort (draußen/Instanz) nicht notiert.
    - Vorschlag: Im **Tank-Modus** statt „100 %“ den **Vorsprung** zeigen, solange du die Aggro hast (Nameplate + Liste); DD/Heal weiter Aggro-%. Evtl. Warnung „Vorsprung unter X %“ am eigenen Ziel (dort lesbar).
    - Damit wird Stufe 2 (Sync) für den Tank-Vorsprung überflüssig.
    - Sichttest 2026-10-17 (Zahl links neben der Ziel-Nameplate): läuft mit. **Allein = 0 %** (kein Platz 2 auf der Bedrohungsliste) → beim Einbau dann nicht „0 %“ zeigen, sondern „–“ oder weiter 100 %.
  - **Erkenntnis 2026-10-17 (Beschreibung NKThreat):** „Addon chat is locked in instance combat“ – auf Forever sind **Addon-Nachrichten im Kampf in Instanzen gesperrt**. Stufe 2 (Sync) ginge damit nur draußen bzw. außerhalb des Kampfs → in Instanzen nur Stufe 1 sinnvoll. Außerdem laut NKThreat: Boss-Bedrohung in Instanzen geheim (Prozente sichtbar, aber nicht sortierbar).
  - Wäre ein Alleinstellungsmerkmal (kein Konkurrent synct auf Forever). Sync-Erfahrung aus CrittersBoard und GuildAchievements vorhanden.

- **I15 TWF-Rolle und Gruppenrolle synchron** — ✅ **zur Anforderung AB geworden (2026-10-17, Richtung Gruppe → TWF)**. (Idee des Nutzers, 2026-10-17; **keine Anforderung**):
  - Klick auf den TWF-Rollen-Knopf (Tank → DD → Heal) stellt auch die **Rolle in der Gruppe** um (`UnitSetRole('player', 'TANK'|'DAMAGER'|'HEALER')`), wie Rechtsklick aufs Porträt → Rolle. Und umgekehrt: Rolle im Spiel geändert (Porträt, Gruppensuche) → TWF schaltet mit (`UnitGroupRolesAssigned`, Ereignis bei Rollenwechsel).
  - Solo (keine Gruppenrolle): nur TWF schaltet um. Im Kampf evtl. nicht erlaubt → nach dem Kampf nachziehen.
  - Verwandt (besprochen, nicht beschlossen): Knopf „Auto“ – Rolle aus Gruppenrolle, sonst aus Haltung/Form (Krieger Verteidigung, Druide Bär, Paladin Zorn der Gerechtigkeit).
  - **Vom Nutzer präzisiert (2026-10-17, weiter Idee):** Ändert man die Rolle im Spiel, schaltet TWF (Fenster/Liste) automatisch mit. Dafür unter **Allgemein eine Checkbox „Rolle mit Gruppenrolle synchronisieren“ (an/aus)**.
  - Weitere Testergebnisse 2026-10-17: Gruppenrolle lesbar (`UnitGroupRolesAssigned` = TANK). Zorn der Gerechtigkeit: `C_UnitAuras.GetPlayerAuraBySpellID(25780)` liefert auf Forever **nil**, das Durchgehen der Buffs (`GetAuraDataByIndex`) zeigt ihn mit ID **25780** (für „Auto“ per Haltung). Offen: Buffs im Kampf lesbar? Kommt beim Rollenwechsel ein Ereignis (`PLAYER_ROLES_ASSIGNED`)? – erster Versuch ohne Ergebnis, ggf. nach /reload wiederholen.
  - **Erkenntnis 2026-10-17 (Beschreibung NKThreat):** „Buffs are unreadable in combat inside instances“ → „Auto“ per Haltung/Buff (Zorn der Gerechtigkeit) ginge in Instanzen im Kampf nicht; Gruppenrolle bleibt der verlässliche Weg.
  - **Getestet 2026-10-17:** `UnitSetRole` ist auf Forever für Addons **gesperrt** (Meldung „Aktion aufgrund eines AddOns fehlgeschlagen“). **TWF → Gruppe geht also nicht.** Möglich bleibt nur **Gruppe → TWF**: Rolle im Spiel (Porträt/Gruppensuche) setzen, TWF schaltet automatisch mit; ggf. Knopf „Auto“.

- **I16 Versionsprüfung im Hintergrund** — ✅ **zur Anforderung AH geworden (2026-10-18, Version 0.5)**. (Idee des Nutzers, 2026-10-18):
  - Beim Einloggen schickt TWF **einmal** seine Version als unsichtbare Addon-Nachricht an die **Gilde**, beim Beitritt zu **Gruppe/Schlachtzug** einmal dorthin. Jedes TWF vergleicht; ist die gehörte Version neuer, **einmal pro Sitzung** Chat-Hinweis „Threat Wall Forever X ist verfügbar – du hast Y. Update über CurseForge.“
  - Damit auch Ältere davon erfahren: ein neueres TWF antwortet einmal (gedrosselt, Zufallsverzögerung) auf eine ältere Version.
  - **Weg gewählt (Nutzer):** Gilde + Gruppe + Schlachtzug. Realm-weiter eigener Chat-Kanal **verworfen** (belegt einen der 10 Kanalplätze, in der Kanalliste sichtbar, jeder kann beitreten, Beitritt auf Forever evtl. gesperrt).
  - Vorher testen: kommen Addon-Nachrichten (`C_ChatInfo.SendAddonMessage`, Präfix registrieren) an Gilde/Gruppe auf Forever an? Braucht zwei Spieler mit TWF. Laut NKThreat in Instanzen im Kampf gesperrt – beim Einloggen/Gruppenbeitritt meist kein Kampf.

- **I17 Einstellungsprofile** (aus der Konkurrenzanalyse 2026-10-18; Nutzer „noch unschlüssig, als Idee aufnehmen“; **keine Anforderung**):
  - **Stufe 1:** benannte Profile für den Account, Auswahl pro Charakter (bisherige Einstellungen → Profil „Standard“); Anlegen, Kopieren von, Umbenennen, Löschen, Zurücksetzen; Schalter „Dieses Profil überall nutzen“ (aus = jeder Charakter wieder sein Profil). Eigener Reiter „Profile“.
  - **Stufe 2:** Rolle wählt Profil (Tank/DD/Heal) – Nutzen klein, da Farben schon pro Rolle (Tabelle „Farben gleich“ aus) und vieles rollenabhängig ist; nur für Hybride, die übrige Schalter je Rolle anders wollen. Erst bei Spielerwunsch.
  - **Stufe 3:** Export/Import als Text (nur Zahlen, Texte, Farben, Ja/Nein; unvollständige/fehlerhafte Texte ablehnen).
  - Positionen von Fenster und Leisten bleiben pro Charakter, nicht im Export.
  - Vorbild **ForeverThreat** (laut Beschreibung): Account-Profile mit Auswahl pro Charakter, anlegen/umbenennen/löschen, Export/Import mit Prüfung, „Profil überall nutzen“, Position pro Charakter, keine Rollen-Profile.

- **I18 Konflikt mit anderen Nameplate-Addons erkennen** (Nutzer 2026-10-18: „als Idee, wir beobachten das“; **keine Anforderung**):
  - **Weg 1:** beim Einloggen bekannte Nameplate-Addons prüfen (Plater, Threat Plates, KuiNameplates, Platynator, NeatPlates, Sexy Nameplates; Liste in Config). Aktiv + TWF-Nameplates an → einmal Hinweis „X verändert ebenfalls die Nameplates – TWF-Nameplates ausschalten oder X deaktivieren“, Knopf „Nicht mehr anzeigen“. Liste, Mauern, Schlachtzugsymbole sind nicht betroffen.
  - **Weg 2:** Konflikt im Spiel bemerken (Blizzard-Optik wird immer wieder sichtbar gesetzt bzw. fremde Rahmen an der Nameplate) – unsicherer, braucht Test mit echtem zweitem Addon.
  - Nicht automatisch abschalten (Spieler wundern sich sonst), nur Hinweis. Anlass: Spieler-Meldungen auf CurseForge beobachten.

- ~~**I19 Leisten im Blizzard-Bearbeitungsmodus**~~ — ❌ **vom Nutzer abgelehnt 2026-10-19 („lassen wir, wie es ist“)**: blaue Fläche + Ziehen der Leisten während Blizzards Bearbeitungsmodus (Addons können sich dort nicht offiziell anmelden; LibEditMode als Fremd-Bibliothek nicht gewollt). Verschieben weiter direkt an der Leiste.
- **I22 Kompatibilität mit anderen WoW-Versionen (Classic Era/Anniversary/SoD, evtl. MoP Classic, Retail)** (Nutzer 2026-10-24: „als Idee“; **keine Anforderung**; I20/I21 sind für „Zeit bis zum Ziehen“ und „Übersetzen über CurseForge“ vorgesehen, noch nicht eingetragen):
  - **Weiche „welches Spiel?“** an einer Stelle (Config/Utils), z. B. über `WOW_PROJECT_ID` (Forever = `WOW_PROJECT_CAMELOT`); eigene TOC je Version (`_Vanilla.toc` usw.) bzw. mehrere Interface-Nummern; CurseForge-Spielversionen ergänzen; Name „…Forever“ für Classic überdenken.
  - **Fokus fehlt in Classic Era** → Fokus-Mauer/Fokus-Quelle dort ausblenden.
  - **Grafiken (Atlas) fehlen** in Classic: Rollen-Symbole (`groupfinder-icon-role-…`, `ui-lfg-roleicon-…`), Knopf-Rahmen der Mauern (`UI-HUD-ActionBar-…`), Zauberbalken (`ui-castingbar-…`), `ui-damagemeters-header-bar` → Ersatzgrafiken (größter Brocken, Design hängt daran).
  - **Funktionen prüfen:** `UnitThreatPercentageOfLead` (vermutlich nicht in Era → Vorsprung selbst rechnen, Werte dort lesbar), `SetTextureSliceMargins`, `UnitGroupRolesAssigned` (Rollen kaum → Erkennung über Haltung/Gestalt/Zorn der Gerechtigkeit wie ThreatClassic2), kein Bearbeitungsmodus (Seitenleisten fest).
  - **Keine gesperrten Werte in Classic** → echte Sortierung, Rechnen, Alarm überall möglich; Tricks (Balken, Schlachtzugsymbol) laufen weiter; `ns.IsSecret` muss fehlendes `issecretvalue` abfangen.
  - **Erst testen (Machbarkeit, ca. 1 Abend):** liefert Classic Bedrohung für Gegner, die **niemand im Ziel** hat (nur Nameplate)? Davon hängt die Problem-Liste ab. Laut NKThreat schickt der Classic-Server Werte unregelmäßig (bis ~1 s).
  - Nameplate-Aufbau etwas anders, Sichtweite kürzer.
  - Grobe Einschätzung volle Version: 2–4 Sitzungen.
  - **Machbarkeitstest Classic Era 1.15.9 (Interface 11509) am 2026-10-25, Charakter Nays (Lakeshire), solo, nur TWF 0.5.2-dev aktiv (Kopie mit `## Interface: 11509`, Repo unverändert):**
    - Keine Lua-Fehler beim Laden.
    - Funktionen: `UnitDetailedThreatSituation`, **`UnitThreatPercentageOfLead`**, `UnitGroupRolesAssigned`, **`issecretvalue`** alle vorhanden (Annahme „Lead fehlt in Era“ war falsch).
    - Grafiken: Rollen-Symbole, Mauer-Rahmen `UI-HUD-ActionBar-IconFrame-AddRow`, `ui-castingbar-frame` vorhanden; **`ui-damagemeters-header-bar` fehlt** (Ersatzfläche greift). Nicht geprüft: `damagemeters-background`, `damagemeters-scalehandle`, `common-dropdown-a-button-settings-shadowless`, `ui-questtrackerbutton-red-highlight`, `ui-castingbar-filling-standard`.
    - **Kerntest bestanden:** Nameplate-Mob **nicht im Ziel** liefert lesbare Werte (`true 3 100 255 59121`), Ziel ebenso. Keine gesperrten Werte; Rohwert ×100 skaliert.
    - **Fokus:** `UnitExists("focus")` = false nach `/focus` → kein Fokus in Era.
    - **Im Addon (Screenshot):** Liste mit Schlachtzugsymbol/%/Balken ok; TWF-Nameplate (Symbol, Aggro %, Leben %) ok; Mauern docken an Seitenleisten an.
    - **Design-Punkte für Classic:** (1) beide Mauern oben ca. ein Drittel lachsrot gefüllt, darunter dunkle Ziegel – auch die Fokus-Mauer ohne Fokus → Grafik/Füllung prüfen (Nutzer fragen, ob in Forever anders); (2) Mauer-Kopf zeigt statt Rollen-Symbol nur winzigen Punkt; (3) Fokus-Mauer ausblenden; (4) Kopfleisten-Grafik der Liste ersetzen.
    - **Noch offen:** Grafik-Prüfung der restlichen Atlas-Namen, flüssige Aggro-% (unregelmäßige Server-Updates?), Gruppentests in Era (Mitspieler auf Mauer, Halter, anderer Tank, Heiler-Fall, Rollen-Symbole ohne Rollen).
    - Nebenbei: Addon „ThreatWall“ (Nays–Lakeshire, Feb 2026, Classic Era, Nameplate-Bedrohung) liegt im Era-Ordner – vermutlich früher Versuch des Nutzers.
    - Era-Addons des Nutzers danach zurückgesetzt (Sicherung `X:\Claude Workspace\addon-analyse\addons-backup-classic-era-2026-10-25\`); **TWF in Era deaktiviert** (Ordner bleibt liegen).

- **I23 Eigene Debuffs auf TWF-Nameplates** (Nutzer 2026-11-05: „erst mal nur eine Idee, um zu schauen“; **keine Anforderung**):
  - Anlass: TWF blendet Blizzards UnitFrame mit `SetAlpha(0)` aus → Blizzards Debuff-Symbole sind mit TWF-Nameplates weg (Nebenwirkung aus Idee B).
  - Entwurf: Checkbox im Reiter Nameplates „Eigene Debuffs anzeigen“ (Standard aus); nur Gegner im Kampf (TWF-Balken); nur selbst gewirkte Debuffs; Symbolreihe über dem Balken mit Restzeit-Swipe; evtl. Größe/Position (über/unter Balken).
  - **Weg 1 (bevorzugt):** Blizzards Debuff-Leiste der Nameplate per `SetIgnoreParentAlpha(true)` sichtbar lassen (wie Zauberleiste) und an den TWF-Balken setzen – nichts Geheimes lesen, Blizzard filtert selbst (normalerweise nur eigene).
  - **Weg 2:** eigene Symbole durch Auslesen der Auren an `nameplateN` – nur wenn im Kampf lesbar (laut NKThreat Buffs im Kampf in Instanzen nicht lesbar → riskant).
  - **Erst Machbarkeitstest:** Name des Debuff-Frames an der Forever-Nameplate; bleibt er bei ausgeblendetem UnitFrame sichtbar; zeigt er nur eigene Debuffs; geht das in Instanzen.
    - **Test 1 (2026-11-06, draußen, Ziel mit eigenem Debuff):** Suche nach Feldern mit „uff“/„ura“ im UnitFrame liefert nur **`AurasFrame`** (kein BuffFrame) → Debuff-Leiste heißt `UnitFrame.AurasFrame`.
    - **Test 2a (2026-11-06):** `AurasFrame:IsShown()` = true, 4 Kinder. Felder: `BuffListFrame`, `DebuffListFrame`, `CrowdControlListFrame`, `LossOfControlFrame`, `auraItemFramePool`, `buffList`, `debuffList`, `crowdControlList` (Aufbau wie Retail-Midnight-Nameplates: getrennte Listen für Buffs, Debuffs, Kontrolleffekte). Für I23 relevant: `DebuffListFrame` (evtl. auch `CrowdControlListFrame` für eigene Betäubungen o. Ä.).
    - **Test 2b (2026-11-06): bestanden** – `AurasFrame:SetIgnoreParentAlpha(true)` macht die Debuff-Symbole trotz ausgeblendetem UnitFrame an der TWF-Plakette sichtbar (Weg 1 grundsätzlich machbar).
    - **Test 3 (2026-11-06): bestanden** – im Kampf bleiben die Symbole sichtbar, Restzeit/Swipe laufen.
    - Offen: Test 4 nur eigene (Gruppe), Test 5 Instanz, Position/Überschneidung mit Name/Balken (Screenshot), Wechsel der Nameplate.
  - **Umfang (Nutzer 2026-11-05):** alle Symbole am Gegner, die man selbst verursacht – z. B. Rüstung zerreißen, Siegel-/Richturteil-Effekte, Flüche usw.; keine von Mitspielern.
  - **Einstellung (Nutzer 2026-11-06):** Reiter Nameplates, Punkt **„Debuffleiste“** als Auswahl im Stil der Rollen-Knöpfe (statt Dropdown): **Aus** (Standard) / **Nur eigene** / **Alle**. Nutzer: „einbauen, soweit möglich, ich teste“.
  - **Eingebaut in 0.6-dev (2026-11-06, ungetestet, nicht committet):** `db.plateDebuffs` ('off'/'mine'/'all', `C.DEBUFF_MODES`), neuer Einstellungs-Baustein `type = 'choice'` (Settings.lua `buildChoice`), Nameplates.lua `setAuras` = `AurasFrame:SetIgnoreParentAlpha` nur bei TWF-Balken (nicht im Nur-Namen-Zustand, zurück bei Ausblenden/Wechsel/Modus aus). Position = Blizzards eigene (nicht umgesetzt). **„Nur eigene“ und „Alle“ wirken vorerst gleich** (Blizzard filtert) – nach Gruppentest (Test 4) unterscheiden. Texte DE/EN/ES/FR.
    - Nachbesserung 2026-11-06: DE-Knopf „Eigene“ statt „Nur eigene“, Knöpfe `C.SETTINGS.CHOICE_SHIFT` = 8 px weiter rechts. **Im Spiel getestet 2026-11-06: Optik i. O., „Eigene“ zeigt die Debuffs i. O.** „Aus“ blendet sie sofort wieder aus i. O. **Gruppe + Instanz getestet 2026-11-06: „Eigene“ geht i. O.** (Nutzer: „eigen anzeigen geht in der instanz in gruppe“). Offen: „Alle“ unterscheidet sich noch nicht von „Eigene“ (Blizzard filtert die Liste). **Bestätigt 2026-11-06:** auf „Alle“ sieht der Nutzer nur seine eigenen Debuffs. **Entscheidung Nutzer 2026-11-06: nur noch Aus/An** („keine 3 Auswahl“). `C.DEBUFF_MODES` = 'off'/'on', Knöpfe Aus/An (EN Off/On, ES No/Sí, FR Non/Oui), Tooltip nennt „deine eigenen Effekte“; alte Werte 'mine'/'all' werden beim Laden zu 'on' (Core.lua `upgradeDB`). Test 6 entfällt. **Im Spiel getestet 2026-11-06: „sieht gut aus“** (An markiert, Debuffs sichtbar).

- **I24 Hinweis, wenn „Zorn der Gerechtigkeit“ ausläuft (Paladin)** — ✅ **zur Anforderung AN geworden (2026-11-08, Version 0.7); Segen der Rettung entfällt (auf Forever entfernt).** (Nutzer 2026-11-08: „Idee … schreib das mal bei TWF rein“; **keine Anforderung**):
  - Anlass: Als Paladin-Tank merkt man das Auslaufen von Zorn der Gerechtigkeit leicht zu spät – ohne den Buff fehlt die Bedrohung, Aggro geht verloren.
  - Grobentwurf *(Vorschlag Claude, offen)*: Meldung, sobald der Buff fehlt oder bald ausläuft – nur als Paladin, nur in Tank-Rolle (TWF-Rolle) und evtl. nur im Kampf/in der Gruppe; Form (Bildschirmtext, Chat, Warnton, Hinweis an Liste/Mauer), Vorwarnzeit und Ein/Aus im Reiter Allgemein.
  - **Erst Machbarkeitstest:** Sind die eigenen Buffs im Forever-Client lesbar (`C_UnitAuras` am `player`, auch im Kampf/in der Instanz), oder geheim? Gibt es Restzeit, oder nur „da / weg“? Ereignis `UNIT_AURA` für `player` nutzbar?
  - **Machbarkeitstest (Befehl: `C_UnitAuras.GetAuraDataByIndex('player', i, 'HELPFUL')`, Felder name/spellId/expirationTime in pcall):**
    - **Test 1 (2026-11-08, draußen, ohne Kampf): lesbar.** Zorn der Gerechtigkeit = **spellId 25780**, Restzeit **1798 s** (30 Min. Dauer) → Vorwarnung möglich. Auren ohne Ablauf (Aura der Hingabe 643, Lagerfeuer) haben `expirationTime` 0 (negativ gerechnet). Segen der Könige 20217 (Restzeit 3589 s).
    - **Test 2 (2026-11-08, draußen, im Kampf): GESPERRT.** `GetAuraDataByIndex(): Auras cannot be accessed when secret while tainted by *** ForceTaint_Strong ***` → im Kampf sind die eigenen Auren für Addons/Skripte geheim (gilt auch für TWF-Code). Direkter Weg (Buff im Kampf lesen) scheidet damit aus; Test 3 (Instanz) erübrigt sich vermutlich.
    - **Test a (2026-11-08): `C_UnitAuras.GetPlayerAuraBySpellID(25780)`** – außerhalb des Kampfs Tabelle; **im Kampf `nil`, obwohl Zorn aktiv war** → im Kampf nicht unterscheidbar zwischen „fehlt“ und „gesperrt“, damit unbrauchbar.
    - **Idee Nutzer 2026-11-08: Prüfen beim Verlassen des Kampfs** (`PLAYER_REGEN_ENABLED`) – dann sind die Auren wieder lesbar. Ergänzung Claude: außerhalb des Kampfs zusätzlich regelmäßig prüfen (z. B. alle paar Sekunden), damit die Warnung **vor dem Pull** kommt; Ablaufzeit dabei merken → im Kampf ohne Lesen weiterzählbar (Warnung, wenn die gemerkte Zeit abläuft). Segen der Rettung so ebenfalls prüfbar (außerhalb des Kampfs).
    - **Vorgabe Nutzer 2026-11-08 (Zorn):** beim Verlassen des Kampfs prüfen; sind es nur noch **≤ 5 Min.**, **Textwarnung in der Bildschirmmitte** mit Zaubername und Restzeit; danach **jede Minute** eine Meldung (5, 4, 3, 2, 1), jede Minute nur **einmal**; wird **neu gebufft**, Zähler zurücksetzen. **Ergänzung Nutzer:** Meldungen bei **20, 10, 5, 4, 3, 2, 1 Min.** Noch offen: Bauplan-Freigabe (Stichpunkte), Detailfragen.
    - Mögliche Umwege *(Vorschlag Claude, offen)*: (a) `C_UnitAuras.GetPlayerAuraBySpellID(25780)` im Kampf testen; (b) Funktionen von `C_Secrets` auflisten (gibt es eine Abfrage für Auren?); (c) Restzeit **außerhalb des Kampfs merken** und im Kampf weiterzählen + Neu-Wirken über `UNIT_SPELLCAST_SUCCEEDED` (player, spellId 25780) erkennen – vorher testen, ob die Zauber-ID im Kampf lesbar ist. Segen der Rettung im Kampf wäre damit nicht erkennbar (fremder Zauber), nur außerhalb des Kampfs.
  - **Segen der Rettung auf dem Tank (Nutzer 2026-11-08: „können wir mal mit aufnehmen“):** Hinweis, wenn man als Tank (TWF-Rolle) Segen der Rettung trägt – der senkt die eigene Bedrohung, Tank soll ihn entfernen. Gilt für jede Tank-Klasse. Machbarkeit wie oben (Buff am `player` lesbar?); prüfen, ob Forever den Segen anders umsetzt als Classic.
  - *(Vorschlag Claude, offen, vom Nutzer nicht übernommen):* Krieger ohne Verteidigungshaltung bzw. Druide ohne Bärengestalt als Tank; DD-Gegenstück „dir fehlt Segen der Rettung“.
  - Zu klären: Gehört das in TWF (Aggro-Bezug) oder besser in das Paladin-Addon SealTimersForever? (Segen der Rettung spricht für TWF, weil er alle Tank-Klassen betrifft.)

- **I25 Debuffleiste: Position und Größe** (Spieler-Anfrage, vom Nutzer weitergegeben 2026-11-08; **noch keine Anforderung**):
  - Wunsch: Debuffleiste an den TWF-Nameplates wahlweise **über** (heute) oder **unter** dem Lebensbalken; **Skalierung** der Symbole einstellbar.
  - Technik: es ist Blizzards `AurasFrame.DebuffListFrame` (I23) – Verschieben/Skalieren per `ClearAllPoints`/`SetPoint`/`SetScale`. Vorher testen: hält Blizzard die Position (setzt sie beim nächsten Debuff/Nameplate-Wechsel evtl. zurück)? Fehler/Taint?
  - **Test 2026-11-08:** (1) `DebuffListFrame:SetScale(1.5)` **geht**, Symbole größer. (2) `GetPoint()` **gesperrt** („Can't measure restricted regions“) → alte Position nicht auslesbar; nächster Test: ohne Auslesen neu anhängen (`ClearAllPoints` + `SetPoint` an die Nameplate). (3) `ClearAllPoints` + `SetPoint('TOP', plate, 'BOTTOM', 0, -2)` **geht** – Leiste mittig unter dem Balken. (4) **Nach dem Kampf setzt Blizzard sie zurück** (oben Mitte = Blizzards Standardplatz) – **Größe ebenso** (Nutzer) → TWF muss Position und Größe laufend neu setzen.
  - **Dazu (Nutzer 2026-11-08):** die **Vorschau im Reiter Nameplates** zeigt die Debuffleiste mit (Beispiel-Symbole, z. B. Rüstung zerreißen/Siegel), solange „Debuffleiste“ an ist, und passt Position und Größe **live** an.
  - **Gebaut 2026-11-08 (Nutzer: „bau's mal mit ein, ich schau's mir an“), im Spiel ungetestet:** Reiter Nameplates unter „Debuffleiste“: **Position Über | Unter** (`plateDebuffPos`, Standard Über) und Regler **Größe der Debuffs 50–200 %** (`plateDebuffScale`, Standard 100 %). TWF setzt Position/Größe in jedem Takt neu (Nameplates.lua `placeDebuffs`); bei Über + 100 % bleibt Blizzards Leiste unberührt. Unter = unter dem TWF-Balken, Über (nach Verschieben) = über dem Namen, beides **linksbündig** am Balken (Nutzer: „links bündig, nicht mittig, wie vorher, nur oben/unten“; Vorschau getestet: Umschalten geht). Vorschau zeigt 3 Beispiel-Debuffs live, Balken und Zustandsname rücken mit. **„Unter“ 8 px tiefer** (erst 16, Nutzer: 8 px höher) – **Nutzer 2026-11-08: „das sieht gut aus“.** (`C.DEBUFF_BAR.BELOW_Y`), weil sonst die Zauberleiste des Gegners die Debuffs überdeckt (Nutzer 2026-11-08).

- **I26 Andocken an Blizzards Schadensmesser** (aus dem Konkurrenzabgleich 2026-11-08 – ThreatMeter rastet seine Fenster am Schadensmesser ein, Forever Threat/NKThreat passen ihren Look daran an; Nutzer: „Idee“; **keine Anforderung**):
  - Liste (und evtl. Klassik-Fenster) rastet beim Ziehen an Blizzards eingebautem Schadensmesser ein (oben/unten/seitlich, gleiche Breite), so wie die Mauern an den Aktionsleisten (Leiste.lua).
  - Evtl. Look angleichen (Hintergrund/Deckkraft wie der Schadensmesser).
  - Vorher testen: Name/Frame des Schadensmessers im Forever-Client, Größe/Position lesbar (Bearbeitungsmodus-Frame?), bleibt es nach /reload und Umbauen im Bearbeitungsmodus stimmig.

- **I27 Wünsche und Ideen per Ingame-Post** (Nutzer 2026-11-10: „ist eine Idee“; **keine Anforderung**):
  - Anlass: Im Neuigkeiten-Fenster sitzt seit 0.7 oben das Info-Symbol (i). Sein Tooltip verweist auf CurseForge („Wünsche und Ideen gern bei CurseForge in den Kommentaren“).
  - Idee: Zusatztext im Info-Bereich, dass Wünsche und Ideen auch per Ingame-Post im Spiel an den Entwickler geschickt werden können – ohne CurseForge-Konto.
  - Zu klären: Empfänger-Charakter (noch offen, bewusst nicht im Dokument festgelegt); ob automatisch etwas mitgeschickt wird (z. B. Version, Spielsprache) – nur mit Zustimmung des Absenders; Tooltip-Text in 4 Sprachen.
  - Vorher testen: Lässt sich aus dem Addon eine Post verschicken (`SendMail`, evtl. nur am Briefkasten erlaubt)? Wird sie beim Empfänger zugestellt?

- **I28 Paladin im DD-/Heal-Modus: Warnung, wenn Zorn der Gerechtigkeit an ist** (Nutzer 2026-11-14: „Feature“; **noch keine Anforderung**, Details offen):
  - Heute (AN, 0.7): Erinnerung an Zorn der Gerechtigkeit nur im **Tank-Modus** (läuft aus / fehlt).
  - Neu: Im **DD- und Heal-Modus** ist ein aktiver Zorn der Gerechtigkeit **schlecht** (mehr Bedrohung, zieht Aggro) → TWF meldet das als **negative Warnung**, z. B. „Zorn der Gerechtigkeit ist an – als DD/Heiler besser ausschalten“.
  - Zu klären: wann melden (beim Rollenwechsel, beim Kampfbeginn, regelmäßig?), wie (Bildschirmmitte wie AN, Warnton, Bildschirmrand?), eigener Schalter oder Teil von „Paladin“ (`paladinRF`); Buff-Abfrage im Kampf in Instanzen evtl. nicht lesbar (siehe Client-Erkenntnisse) → vorher testen. Alle Texte 4 Sprachen.

- **I29 Neuigkeiten-Popup umbauen, Patchnotes ins Handbuch** (Nutzer 2026-11-14; Plan, **noch keine Anforderung**, Details offen):
  - Die Patchnotes wandern als Kapitel „Patchnotes“ ins Handbuch (Prototyp TWFBuchTest: Kapitel IX, Texte aus `NEWS_*` + `C.NEWS.VERSIONS` per `patchnotes-uebernehmen.py`, automatischer Seitenumbruch).
  - Das Popup „Was ist neu?“ (News.lua, AF) wird später umgebaut und bekommt **andere Hinweise** – welche, ist noch offen.

- **I30 Minimap-Rechtsklick öffnet ggf. das Handbuch** — ✅ **entschieden 2026-11-20 (AP): Linksklick = Kompendium, Rechtsklick = Einstellungen.** (Nutzer 2026-11-14: „Notiz“):
  - Heute: Rechtsklick auf den TWF-Minimap-Knopf öffnet die Einstellungen (seit 0.4).
  - Idee: Rechtsklick öffnet stattdessen das Handbuch (Kompendium). Offen: wie man dann an die Einstellungen kommt (Zahnrad im Fenster, Knopf im Handbuch, Umschalt+Klick …) und ob Tooltip/Handbuch-Texte („Rechtsklick auf den Minimap-Knopf“) angepasst werden müssen.

- **I36 Freundliche Nameplates im TWF-Stil** (Nutzer 2026-11-20: „könnten wir die freundlichen Nameplates auch sinnvoll bei uns einbauen zum Customizen?“; **keine Anforderung**, erst B10 mit Original gelöst):
  - Ideen (Claude): Zahl der Gegner, die einen Mitspieler angreifen; Rollensymbol über Mitspielern; schlanker TWF-Balken in Klassenfarbe.
  - Haken: in Dungeons/Schlachtzügen sind freundliche Nameplates für Addons gesperrt (`IsForbidden`, TESTS-MACHBARKEIT.md:128) → nur draußen nutzbar. Vorher testen, was draußen (auch im Kampf) erlaubt/lesbar ist.

### Spieler-Feedback CurseForge 2026-11-14 (Krieger-Tank, 5 Tage im Einsatz; Nutzer: „merk dir das, wir schauen uns das alles an“; I31–I34 **keine Anforderungen**)
Lob: Design und Lesbarkeit der Nameplates „awesome“, „very neat and concise for tanks“.

- **I31 Zaubernde Mobs nach vorn holen** (Wunsch 1): Nameplates von Mobs, die gerade zaubern, in den Vordergrund (Frame-Level/Strata) → leichter anklicken und unterbrechen (Kick). Am besten als Schalter.
  - Stand Code: TWF wertet heute **keine Zauber** aus (kein `UnitCastingInfo`/`UNIT_SPELLCAST_*`). Zu prüfen: ob Frame-Level der TWF-Plate reicht oder die Blizzard-Nameplate selbst (Klickfläche!) nach vorn muss; Nameplates sind im Kampf evtl. geschützt.
- **I32 Mobs mit Aggro-Problem nach vorn holen** (Wunsch 2): wie I31, aber für Mobs, die gerade Aggro verlieren oder schon verloren haben (Tank-Sicht: gelb/rot) → schnell sehen und anklicken.
- **I33 Eigene Balkenfarbe für zaubernde/heilende Mobs** (Wunsch 3): Auch wenn die Bedrohung „gut“ (grün) ist, sollen zaubernde bzw. heilende Mobs eine andere Farbe bekommen, damit man sie beachtet. Offen: nur während des Zaubers oder dauerhaft für „Zauberer-Mobs“ (Heiler-Erkennung schwierig); Vorrang gegenüber der Ampel; einstellbar im Reiter Nameplates (V).
- **I34 Gegnerische PvP-Spieler in Klassenfarbe** (Randbemerkung): Nameplates feindlicher Spieler in ihrer Klassenfarbe statt Ampel. Stand Code: TWF unterscheidet heute nicht zwischen feindlichen Spielern und Mobs (nur `UnitCanAttack`).

- **I35 Paladin: Meldung, wenn der Buff „Eid des Lichts“ fehlt** (Nutzer 2026-11-17: „neue Idee … Meldung, dass Pala-Buff Eid des Lichts nicht hat“; **keine Anforderung**, Details offen):
  - Vorbild: AN (Zorn der Gerechtigkeit fehlt/läuft aus) – Meldung in der Bildschirmmitte, ggf. mit Ton, unter „Klassenfähigkeiten → Paladin“.
  - Zu klären: Welcher Zauber genau ist „Eid des Lichts“ (Forever-eigener Buff? spellId, Dauer)? Nur Tank-Modus oder alle Rollen? Nur „fehlt“ oder auch Vorwarnung beim Auslaufen? Eigener Schalter oder Teil von `paladinRF`? Wann melden (Kampfende/Kampfbeginn wie AN)? Buff im Kampf in Instanzen evtl. nicht lesbar → vorher testen (Auren lesen wie Test 1 bei I24). Alle Texte 4 Sprachen.

- **I37 Fenster: Aggro des zweiten Tanks** (Nutzer 2026-11-20: „ein weiteres Fenster für Second-Tank-Aggro, also ich sehe dort die Aggro-Liste des zweiten Tanks“; **keine Anforderung**, Details offen):
  - Idee: eine Liste wie die eigene im Tank-Modus, aber aus Sicht des anderen Tanks – welche Gegner verliert er gerade oder drohen ihm zu entwischen.
  - Technik (Claude): für alle Gegner mit Nameplate den Zustand des anderen Tanks abfragen (`UnitThreatSituation`/`UnitDetailedThreatSituation(tank, mob)`), wie im Klassik-Fenster, nur für viele Gegner und einen Spieler.
  - Zu klären: Wer ist der zweite Tank (automatisch über Gruppenrolle Tank, von Hand gewählt)? Nur seine Problemfälle oder alle Gegner? Eigenes Fenster oder Umschalter in der Liste? Ein-/Ausschalter, Texte 4 Sprachen.
  - **Erst Machbarkeitstest** (Gruppe mit zweitem Tank, er kämpft, du visierst einen anderen Gegner an): `/run for i=1,4 do local u="party"..i if UnitExists(u) and UnitGroupRolesAssigned(u)=="TANK" then print(UnitName(u), UnitThreatSituation(u,"target"), UnitDetailedThreatSituation(u,"target")) end end` → Zahlen 0–3 bzw. true/false = machbar, `nil` = in Forever gesperrt.

- **I38 Zahl oben im Listenfenster: wie viele in der Gruppe TWF haben** (Nutzer 2026-11-22: „im TWF-Fenster oben die Zahl austauschen, dort soll die Zahl stehen, wie viele Gruppen- oder Raidmitglieder TWF installiert haben“; **keine Anforderung**, Details offen):
  - Heute: Die Zahl oben rechts in der Liste (`ns.ui.subText`, List.lua) ist die Zahl der Gegner in der Liste.
  - Technik (Claude): baut auf dem Versionscheck (AH, Versionscheck.lua) auf. Heute antwortet ein TWF nur, wenn der andere eine **ältere** Version hat, und Entwicklungsstände (-dev) senden nie → zum Zählen bräuchte es ein „Hallo“, auf das **jedes** TWF in der Gruppe einmal antwortet (gedrosselt, Zufallsverzögerung, nicht im Kampf). Liste der Namen beim Verlassen der Gruppe/Roster-Wechsel bereinigen.
  - Nebeneffekt: hilft bei B5 (Versionshinweis kommt nicht an) – man sähe sofort, ob die Nachrichten der anderen ankommen.
  - Zu klären: Gegnerzahl ganz ersetzen oder beides (z. B. „5 | 3/5 TWF“, Tooltip mit Namen und Versionen)? Nur in Gruppe/Raid, solo die Gegnerzahl? Auch im Klassik-Fenster? Texte 4 Sprachen.

- **I39 Mana-Gegner hervorheben** (Nutzer 2026-11-28: „Mana-Klassen hervorheben, z. B. Symbol drüber oder Farbe, nimm als Idee auf“; **keine Anforderung**, Details offen):
  - Anlass: Konkurrenzabgleich/Kommentare 2026-11-28 – Spieler-Wunsch bei NKThreat („Mana-Gegner vor dem Pull blau färben, dann weiß man, wer Zauberer ist und nicht zu einem läuft“), NKThreat hat es seit 2.19 als Option (blau, nur solange man keine Bedrohung hat, als Faustregel – manche Nahkampf-Mobs haben auch Mana). Verwandt: I33 (Farbe für zaubernde/heilende Mobs), I31.
  - Wege: **A Symbol** über/neben dem Namen (z. B. kleines Mana-/Zauber-Symbol per `|A:atlas|a`), **B eigene Farbe** (Balken oder Name), beides wählbar.
  - Technik (Claude): `UnitPowerType(einheit)` = 0 (Mana) bzw. `UnitPowerMax(einheit, 0) > 0` über `nameplateN` – Lesbarkeit auf Forever vorher testen (evtl. geheim, dann nur anzeigen statt vergleichen).
  - Zu klären: nur vor dem Pull/ohne Bedrohung (wie NKThreat) oder dauerhaft? Vorrang gegenüber der Ampel (bei Farbe) – deshalb evtl. Symbol besser, weil die Ampel unberührt bleibt? Auch feindliche Spieler (Mana-Klassen) oder nur Mobs? Auch in Liste/Mauer? Schalter im Reiter Nameplates, Texte 4 Sprachen.
  - **Erst Machbarkeitstest** (Mob mit Nameplate, nicht im Ziel, draußen und in der Instanz): `/run for i=1,20 do local u="nameplate"..i if UnitExists(u) then local p=UnitPowerType(u) print(i,p,issecretvalue and issecretvalue(p)) end end` → Zahl + `false` = lesbar.

- **I40 Tank-Vorsprung als Stufe (`UnitThreatLeadSituation`)** (Nutzer 2026-11-28: „nimm UnitThreatLeadSituation mal mit als Idee auf, wir schauen uns das an“; **keine Anforderung**):
  - Heute: Farbe kommt nur aus `UnitThreatSituation` (0–3, `ns.classify`, Detection.lua). Im Tank-Modus bleibt Grün grün, egal ob 400 % oder 105 % Vorsprung; Gelb erst, wenn dich schon jemand überholt hat. Vorsprung-Zahl (Z) über `UnitThreatPercentageOfLead`, über Nameplates geheim, nur angezeigt. `UnitThreatLeadSituation` wird nirgends genutzt.
  - Idee: Vorsprung-Stufe 0–3 (0 bequem … 3 gleich weg) auswerten → „grün, aber Vorsprung schmilzt“ als eigene Farbe/Blinken/Warnung an Nameplates, Liste, Mauer-Kopf, bevor der Mob wegläuft. Laut Code-Analyse 2026-10-20 (NKThreat) **lesbar auch bei gesperrten Zahlen** → man könnte damit rechnen (Farbe, Warnton).
  - Anlass: Konkurrenzabgleich 2026-11-28 – Warnung „Tank-Vorsprung schmilzt“ jetzt bei ForeverThreat, NKThreat, Threat Display (dort nur Ziel/Fokus); Forum-Hauptklage: Tank sieht auf Nicht-Ziel-Mobs nicht, wie weit er vorn ist. Laut Forum zeigt `UnitThreatPercentageOfLead` über Nameplates immer 100 % (passt zu unserer Beobachtung 17.10.: TWF 100 % vs. Tooltip 400 %) → die Stufe wäre dann die einzige brauchbare Vorsprung-Angabe auf allen Mobs = möglicher Alleinstellungspunkt.
  - Zu klären: eigene Farbe (vierter Zustand in PlateStates/V) oder nur Blinken/Rahmen? Ab welcher Stufe? Auch als Warnton (AJ) und Bildschirmrand (AK)? Nur Tank-Modus? Lohnt sich die Vorsprung-Zahl (Z) an Nameplates noch, wenn sie immer 100 % zeigt?
  - **Erst Machbarkeitstest** (Tank-Modus, Gruppe, mehrere Mobs, einer im Ziel, andere nicht): `/run for i=1,20 do local u="nameplate"..i if UnitExists(u) then local s=UnitThreatLeadSituation("player",u) print(i,UnitThreatSituation("player",u),s,issecretvalue(s)) end end` → Stufe 0–3 + `false` = lesbar; dazu prüfen, ob die Stufe sich ändert, wenn ein DD aufholt. Außerdem `UnitThreatPercentageOfLead` über Nameplate gegen Tooltip vergleichen (wirklich immer 100 %?).

- **I41 Heiler-Sicht: Wer wird von wie vielen Mobs geschlagen?** (Nutzer 2026-11-28: „Heiler-Sicht … auch gute Idee, mit aufnehmen“; **keine Anforderung**, Details offen):
  - Idee: pro Gruppenmitglied eine Zahl, wie viele Gegner gerade auf ihm sind, z. B. „Maxmuster ← 3“ – Heiler sehen sofort, wer gleich viel Schaden bekommt; Tanks sehen, wen sie retten müssen.
  - Anlass: Konkurrenzabgleich 2026-11-28 – gibt es bisher nur als eigenes Addon (Foofi „Who's Targeted: Enemy Counts“, Zahl am Gruppenfenster), in keinem Threat-Addon; Threat Display zählt nur „Lose: 2 Mobs“ für den Tank. Auf Forever herrscht laut Forum Heilermangel → Heiler als Zielgruppe.
  - Technik (Claude): TWF kennt den Halter je Gegner schon (`ns.aggroHolder`, Detection.lua: `UnitDetailedThreatSituation`/`UnitThreatSituation(gruppeneinheit, mob)` über alle Nameplates) → nur zählen je Einheit. Keine neue Spielabfrage nötig, nur Zählung im Takt.
  - Wo anzeigen (offen): **A** Zahl/Symbol am Blizzard-Gruppenfenster (`CompactPartyFrameMemberN`; vgl. verworfene erste Symbol-Markierung `archiv/twf-symbole-v1`), **B** an den Rollensymbolen der Mauer, **C** eigenes kleines Fenster „Heiler-Sicht“, **D** in der Liste (Tooltip). Evtl. Farbe je Anzahl (1 gelb, 2+ rot) oder Hervorhebung, wenn ein Nicht-Tank getroffen wird.
  - Zu klären: Nur im Heiler-Modus oder für alle? Tank selbst mitzählen oder ausblenden? Schlachtzug (raid1–40)? Was, wenn Gegner nicht als Nameplate sichtbar sind (Sichtweite, Nameplates aus → Hint)? Texte 4 Sprachen.
  - **Erweiterung (Nutzer 2026-11-28): eingehender Schaden** – nicht nur „wie viele Mobs“, sondern „wie viel DPS prügelt gerade auf ihn ein“. Prüfen, ob ermittelbar:
    - Kampflog ist für Addons auf Forever gesperrt → eigener Zähler unmöglich. `UnitHealth` geheim → aus Lebensänderung rechnen geht nicht.
    - **Weg: Blizzards Schadensmesser-Daten (`C_DamageMeter`)**. Forever Meter (Dldvlpr) zeigt damit u. a. „Damage taken“ je Spieler, auch im Kampf → Daten gibt es. Offen: Ist „pro Sekunde“ dabei und laufend aktuell (oder nur Kampfsumme)? Sind die Werte im Kampf geheim? Geheim = nur anzeigen (Text, Balken-Trick), aber nicht vergleichen/färben/Schwellen.
    - Test 1 (Typen der Schadensmesser-API auflisten): `/run for k,v in pairs(Enum.DamageMeterType or {}) do print(k,v) end` → ist ein „DamageTaken“ dabei?
    - Test 2 (erst nach Test 1, Namen ggf. anpassen; im Kampf mit Gruppe): `/run local s=C_DamageMeter.GetCombatSessionFromType(Enum.DamageMeterSessionType.Current,Enum.DamageMeterType.DamageTaken) for _,c in ipairs(s and s.combatSources or {}) do print(c.name,c.amountPerSecond,issecretvalue(c.amountPerSecond)) end` → Werte je Spieler + ob geheim. Funktions-/Feldnamen sind aus Retail übernommen und **nicht geprüft** – bei Fehler zuerst `/dump C_DamageMeter` ansehen.
    - Darstellung später zusammen mit den Varianten A–C (Zahl „3 Mobs · 1,2K/s“ am Gruppenfenster, Balken an der Mauer, Zeile im Heiler-Fenster).
  - **Erst Machbarkeitstest (I41)** (Gruppe, Instanz, Kampf mit mehreren Mobs): prüfen, ob `UnitThreatSituation("partyN", "nameplateM")` in Instanzen lesbar bleibt (draußen ja, Grundlage der Liste) und ob am Gruppenfenster in Instanzen etwas angehängt werden darf (freundliche Nameplates sind dort gesperrt, Gruppenfenster vermutlich nicht).

- **I42 Zaubernde Mobs + Aggro zusammen: Unterbrechen mit Vorrang** (Nutzer 2026-11-28: „mit zaubernden auch aufnehmen, wir müssen aber eine **gute Darstellung** finden“; **keine Anforderung**; fasst I31 + I33 zusammen und baut sie aus, Spieler-Wunsch Krieger-Tank 14.11.):
  - Idee: Mobs, die gerade zaubern, deutlich hervorheben – und zwar mit Vorrang nach Aggro-Lage: zaubert ein Mob, der auf einem Heiler/DD ist (Aggro-Problem), ist er am wichtigsten; zaubert ein Mob auf dem Tank, weniger. Kein Konkurrent verbindet Zauber und Aggro so (NKThreat färbt nur Mana-Gegner, vgl. I39).
  - **Darstellung = Hauptaufgabe** (Nutzer). Grundsatz: Die Ampel (Aggro-Farbe) darf nicht verloren gehen, Zauber muss trotzdem sofort ins Auge springen. Kandidaten zum Vergleichen (per Prototyp/Bildvorschau, nichts entschieden):
    - **A Eigener Rahmen/Leuchten** um die TWF-Plate (z. B. blau/violett pulsierend), Balkenfarbe bleibt Ampel.
    - **B Symbol** (Unterbrechen-/Zauber-Symbol) groß links vor dem Balken oder über dem Namen, evtl. mit Rollensymbol des Opfers.
    - **C Größer/Vordergrund** (I31): zaubernde Plate wächst kurz (Skalierung) bzw. liegt oben – Frame-Level im Kampf evtl. gesperrt (vgl. „Vordergrund“ in 0.8 verworfen) → Skalierung testen.
    - **D Blizzards Zauberleiste betonen** (wird heute schon gezeigt, `CastBarsContainer`): dicker/heller, Farbe je Vorrang.
    - **E Liste/Mauer**: zaubernde Mobs in der Liste nach oben + Symbol in der Zeile.
    - Kombination z. B. A + B: Rahmen = „zaubert“, Farbe des Rahmens = Vorrang (auf Heiler/DD rot-violett, auf Tank blau).
  - Technik (Claude): `UnitCastingInfo` ist geheim → eigene Zauberleiste unmöglich (bekannt). Prüfen, ob trotzdem **lesbar ist, dass gezaubert wird**: Ereignisse `UNIT_SPELLCAST_START/STOP/CHANNEL_START` für `nameplateN` (Ereignis kommt evtl. auch bei geheimen Inhalten), oder `UnitFrame.CastBarsContainer.castBar:IsShown()`. Unterbrechbar (`notInterruptible`) vermutlich geheim. Opfer des Zaubers: Ziel des Mobs in Instanzen geheim → Ersatz: Aggro-Halter (`ns.aggroHolder`). Heiler-Mobs erkennen (I33) schwierig → evtl. Mana (I39) als Hinweis.
  - Zu klären: nur Tank-Modus oder alle (DD mit Kick auch)? Schalter im Reiter Nameplates, Farben über PlateStates/V? Ton? Texte 4 Sprachen.
  - **Erst Machbarkeitstest (I42)** (Mob zaubert, nicht im Ziel, draußen und Instanz): `/run local f=CreateFrame("Frame") f:RegisterEvent("UNIT_SPELLCAST_START") f:SetScript("OnEvent",function(_,_,u) if u:find("nameplate") then local n=UnitCastingInfo(u) print(u,"zaubert",issecretvalue(n)) end end)` → Meldung je Zauberbeginn = Erkennung möglich.

- **I44 Raidleiter-Fenster: Spieler, die gleich Aggro ziehen** (Nutzer 2026-11-28: „Idee dazu: Raidleiter bekommen ein eigenes Fenster, in dem die Spieler auftauchen, die gleich Aggro haben“; **keine Anforderung**; aus der Raidleiter-Recherche 2026-11-28, Punkt 2 „Raid-Gefahr über alle Mobs“):
  - Idee: eigenes Fenster nur mit den **Spielern** (nicht Mobs), die auf **irgendeinem** Gegner kurz davor sind, dem Tank die Aggro abzunehmen (oder sie schon haben). Der Raidleiter sieht, wen er bremsen muss. Gegenstück zur Problem-Liste (dort Mobs, hier Spieler).
  - Abgrenzung: ForeverThreat „Tanks + Gefahr“ und die anderen Raid-Ansichten schauen nur aufs Ziel/den Fokus; TWF würde alle Nameplates auswerten → exklusiv.
  - Technik (Claude): je Raid-Mitglied × Gegner-Nameplate `UnitThreatSituation(einheit, mob)` (lesbar, Grundlage der Liste): Stufe 1 = „mehr Bedrohung als der Tank, hat aber noch nicht“ = gleich Aggro, Stufe 2/3 bei Nicht-Tank = hat schon. Prozent über Nameplate geheim → nur als Text anzeigen, Sortierung nach Stufe. Aufwand: bis 40 × 20 Abfragen je Durchlauf → gedrosselt (Raid-Tempo wie ForeverThreat 0,35 s, aus Code-Analyse 2026-10-20). Mob-Name in Instanzen geheim → Schlachtzugsymbol per Balken-Trick (AG) oder Name nur anzeigen.
  - Zeile z. B.: Rollensymbol · Name in Klassenfarbe · „bei 2 Mobs“ · Schlachtzugsymbol des schlimmsten · % (geheim angezeigt).
  - Zu klären: Nur für Raidleiter/Assistenten (automatisch über `UnitIsGroupLeader`/`UnitIsGroupAssistant`) oder Schalter für alle? Auch in 5er-Gruppen? Tanks ausblenden? Wie lange bleibt ein Spieler stehen (Nachlauf)? Klick auf Zeile → Flüstern/Raidwarnung (Chat im Kampf erst testen)? Texte 4 Sprachen.
  - **Erst Machbarkeitstest** (Schlachtzug/Gruppe, Instanz, Kampf): ob `UnitThreatSituation("raidN","nameplateM")` für fremde Spieler in Instanzen lesbar bleibt, auch gegen Bosse; Leistung bei vielen Nameplates.

### Darstellungsvarianten I39–I43 (Skizze im Chat 2026-11-28, Nutzer: „für jeden Punkt 3 Darstellungsmöglichkeiten“; nichts entschieden, *Empfehlung Claude*)
- **I39 Mana:** A Tropfen-Symbol vor dem Namen · B Name blau · C dünne blaue Linie unter dem Balken. *Empf. A* (Ampel und Namensfarbe bleiben).
- **I40 Vorsprung:** A vier Punkte rechts im Balken = Stufe · B Balken bleibt grün, Rahmen blinkt gelb · C Vorsprung-Leiste unter dem Balken schrumpft. *Empf. C, B als Zusatz bei kritisch.*
- **I41 Heiler-Sicht:** A Zahl am Blizzard-Gruppenfenster · B Zahl an den Rollensymbolen der Mauer · C eigenes Fenster „Wer wird getroffen“. *Empf. A, B für Mauer-Spieler.*
- **I42 Zauber:** A violetter Rahmen pulsiert (Balken bleibt Ampel) · B Kick-Symbol links + Symbol des Opfers · C Plate größer, Zauberleiste kräftig in Vorrangfarbe. *Empf. A + B* (C hängt an Skalierung im Kampf).
- **I43 Tank-Erkennung:** A einfacher Schalter · B Auswahl „Nur Rolle / + Haltung/Form / + Maintank“ · C Schalter + erkannter Tank am Symbol markiert („A“ = automatisch). *Empf. C.*

### Heiler-Ideen (Recherche 2026-11-28, Nutzer: „was für Exklusives für den Heiler-Modus … merk dir das alles“; **keine Anforderungen**)
Hintergrund: Heil-Bedrohung geht auf **alle** Mobs im Kampf → Heiler ziehen beim Pull ganze Gruppen (Foren-Klagen 2026). Heiler-Schutz gibt es nur als eigene Addons (RL HealerProtection, Project 724: Chat-Meldung bei Heiler-Aggro/wenig Mana; Fragile3: Gruppenfenster blinkt; NotGrid: Mana-/Aggro-Warnung). Konkurrenz-Threat-Addons: ForeverThreat Heiler-Modus mit früheren Schwellen 60/75/90 %, ThreatClassic2 Ziel-des-Ziels-Modus, Brentagon „Loose: > Name“, Threat Board DD/Heiler-Modus.
- **I45 Heil-Ampel „Kann ich jetzt heilen?“**: maßgeblich ist der Mob, bei dem man der Aggro am nächsten ist. Prozente geheim → **alle Mob-Balken übereinanderlegen**, der längste sichtbare zeigt den schlimmsten Wert, ohne ihn zu lesen (Balken-Trick). Dazu lesbare Stufe (irgendein Mob ≥ 1 → gelb). Exklusiv. *Claude: stärkste Heiler-Idee mit I46.*
- **I46 Pull-Schutz „Tank hat alles fest“**: nach dem Pull anzeigen, ob der Tank auf allen Mobs sicher vorn ist (`UnitThreatSituation(tank, mob)` = 3, ggf. Stufe aus I40) → erst dann „Heilen sicher“.
- **I47 Warnung „neuer Gegner im Kampf“**: kommt ein Add dazu, der noch nicht beim Tank ist → Hinweis an den Heiler (nächste Heilung zöge ihn).
- **I48 Heiler-Notruf**: läuft ein Mob auf den Heiler → wahlweise automatisch Gruppenchat („Aggro auf mir: {Totenschädel}“), beim Tank blinkt der Mob in Liste/Mauer. Vorher testen: Chat (`SendChatMessage`) im Instanzkampf erlaubt?
- I41 Heiler-Sicht (siehe oben) gehört dazu.
- **I49 Mana-Hinweis für den Tank**: Heiler mit wenig Mana am Symbol in der Mauer → Tank wartet mit dem nächsten Pull. Vorher testen: `UnitPower("partyN",0)` lesbar oder geheim?

### Raidleiter-Ideen (Recherche 2026-11-28, Nutzer: „merk dir das alles“; **keine Anforderungen**; siehe Teil 1 „Raid-Paket“; I44 oben)
- **I50 Aggro-Rückblick nach dem Kampf**: wer hat dem Tank wie oft auf welchem Mob wie lange die Aggro abgenommen; optional kurze Zusammenfassung im Raidchat. ForeverThreat zählt nur für sich selbst → für den ganzen Raid exklusiv.
- **I51 Bereitschaftscheck für Aggro**: beim Bereitschaftscheck prüfen: Tanks in Haltung/Form/Zorn, Paladine, die nicht tanken, mit Zorn (I28), Rollen vergeben, wer TWF in welcher Version hat (I38) → Ergebnis an den Raidleiter (Addon-Nachricht außerhalb des Kampfs).
- **I52 Tank-Zuordnung per Schlachtzugsymbol**: Raidleiter legt vor dem Pull fest „Totenkopf → Tank A, Kreuz → Tank B“, TWF verteilt das; im Kampf zeigt die Nameplate den Soll-Tank, Warnung, wenn ein Mob beim falschen Tank ist. Offen: Symbol-Nummer im Kampf geheim → vergleichen geht evtl. nur über vorher gemerkte Zuordnung; testen.
- **I53 Raidwarnung bei Aggro-Verlust**: „Maxmuster hat Aggro – {Totenkopf}“ als Raidwarnung/Chat. NKThreat hat Aggro-Ansagen, exklusiv wäre nur das Symbol. Chat im Kampf testen.
- **I54 Raidleiter-Mauer**: pro Tank ein Turm mit seinen Mobs und den Spielern, die ihm gefährlich nahe kommen (Ausbau von I37).
- **Spieler-Rückmeldungen nach 0.8 (CurseForge, gemerkt 2026-12-02; Nutzer: „merk dir das mal, schauen wir uns bei Gelegenheit an“; nichts beschlossen, nichts gebaut):**
  - **I55 Ziel-Mauer schwer abzuschalten** – Spieler fand keine Option für den „langen senkrechten Balken“. Option gibt es (Rechtsklick Minimap → View → Target → „Enable target“), ist aber versteckt. Idee: Hinweis „Rechtsklick → Einstellungen“ im Tooltip der Mauer o. Ä. Antwort an den Spieler wurde als Text vorbereitet.
  - **I56 Mob-Stufe an den TWF-Nameplates** (Spieler-Wunsch fürs Leveln). — **UMGESETZT in 0.9-dev (2026-12-04), vom Nutzer im Spiel abgenommen („passt so“):** Variante C = Kästchen rechts am Balken (`C.NAMEPLATES.LVL`), Zahl in `GetCreatureDifficultyColor`, Goldrahmen Elite/Weltboss, Silberrahmen selten, rotes „??“ bei Stufe −1/Weltboss; Stufe + Einstufung auch im Dungeon lesbar (Test 2026-12-04), geheim → weiß durchgereicht; Checkbox `plateLevel` (Standard an) + Vorschau (62 Elite), Texte 4 Sprachen, Kompendium, NEWS_0_9_NEW. Ursprünglicher Vorschlag: Vorschlag Claude: kleine Zahl rechts neben dem Balken (links sitzt das Schlachtzugsymbol), Farbe nach Schwierigkeit wie Blizzard, „+“ für Elite, „??“ rot bei Bossen; geheim → ungeprüft durchreichen, weiß; Checkbox „Mob-Stufe anzeigen“ im Reiter Nameplates (Standard an), Werte in `C.NAMEPLATES`, Texte DE/EN/ES/FR, Kompendium, Patchnotes mit Spieler-Nennung.
  - **I57 Zauberleisten bei allen Gegnern** (Spieler-Wunsch). — **UMGESETZT in 0.9-dev (2026-12-14, Nutzer: „setz das mal mit rein, ich schau im Spiel“), im Spiel UNGETESTET:** Schalter `castbarAll` (Standard aus) im Reiter Nameplates „Zauberleiste bei allen Gegnern“ → im Balken-Zustand `setCastbar(uf, isTarget or castbarAll)`; Nur-Name-Zustand und freundliche Einheiten weiter ohne. Texte 4 Sprachen, Kompendium, Neuigkeiten 0.9. Im Spiel prüfen: erscheint die Leiste an Nicht-Zielen überhaupt, Überlappung mit Debuffleiste/Stufen-Kästchen bei vielen Mobs. Ursprüngliche Notiz: Heute bewusst nur am Ziel (`setCastbar(uf, isTarget)` in Nameplates.lua). Vorschlag Claude: Auswahl „Zauberleiste: Nur Ziel / Alle Gegner“ (Standard Nur Ziel) → `setCastbar(uf, true)`. Vorher testen, ob Blizzard auf Forever an Nicht-Zielen überhaupt eine Zauberleiste zeichnet.
  - **I58 Stapeln bei Kamera senkrecht nach unten** – Nameplates überlappen wieder (Spieler-Test in Dungeons, große Pulls). Stapeln macht Blizzard (`nameplateStackingTypes`). Vermutung Claude (ungetestet): gestapelte Nameplates stoßen an den oberen Bildschirmrand (`nameplateOtherTopInset` 0.08 / `nameplateLargeTopInset` 0.1). Test: beide auf -1 setzen, großer Pull, Kamera nach unten; hilft es → in `C.PLATE_STACK_EXTRA` mitsetzen und beim Abwählen zurückstellen; sonst ehrliche Antwort an den Spieler.
- **I59 Gegner aus der Liste anvisieren: Zielhilfe + Fokus-Knopf** (Nutzer 2026-12-31: „merk dir die idee mal“; → **Anforderung AS**, gebaut 2026-12-31 in 1.0-dev):
  - Zeile überfahren → Linie zum TWF-Balken des Gegners, Balken größer, übrige blass; Klick auf die Zeile hält das fest (Vorrang vor Überfahren); Klick auf den Balken visiert an. Ersatz, falls die Linie nicht geht: gleiche Nummer in Zeile und Balken.
  - Dazu ein eigenständiger sicherer Knopf auf `focus` (im Kampf getestet 2026-10-03), nicht an Liste oder Fokus-Fenster gehängt. Beides einzeln abschaltbar.
  - Echter Klick auf jede Zeile geht nicht: `nameplateN` nicht anvisierbar (getestet 2026-10-03), Klickfläche in die Liste legen seit 03.11.2026 von Blizzard gesperrt.
  - Konzept, Alternativen und **3 offene Spieltests**: `X:\Claude Workspace\Team-Bob\Konzept-TWF-Anvisieren.md`. **Prototyp gebaut 2026-12-31** (Bob: „Ja, bauen“): Test-Addon `prototyp/TWFZielhilfeTest`, `/twfz`, liegt im Spielordner, im Spiel UNGETESTET; Protokoll in `TWFZielhilfeTestDB`. Einbau in TWF erst nach dem Test und Bobs Ja. **Tests 2026-12-31:** Anvisieren im Kampf draußen 5x richtig; **Linie nicht möglich** (Spiel lehnt beide Richtungen ab) → Nummer. Gegner außerhalb des Bildes fehlen, auch in der TWF-Liste; Abhilfe vermutlich CVar `nameplateShowOffscreen` = 1 (ab Werk 0), Kandidat für `C.GAME_OPTIONS` (M), Test offen.

### Noch abzuhaken (Hinweis Claude 2026-11-28)
- I23 (Debuffleiste, in 0.6 umgesetzt), I25 (Position/Größe, in 0.7) und I29 (Patchnotes im Kompendium seit 0.8, nur Popup-Umbau offen) sind umgesetzt, aber oben nicht als erledigt markiert – Nutzer hat noch nicht entschieden.

- **I43 Tank erkennen ohne Gruppenrolle – optional umschaltbar** (Nutzer 2026-11-28: „Tank erkennen ohne Gruppenrolle auch aufnehmen, aber als **optionale Umschaltung**“; **keine Anforderung**):
  - Heute: Tank = nur Gruppenrolle (`ns.groupRole` → `UnitGroupRolesAssigned`, Detection.lua). Genutzt für „anderer Tank hält den Mob“ (T, braun), Rollensymbole (Liste, Mauer, Aggro-Ziel am Mob) und den Rollen-Sync (AB, `syncRole` in Window.lua: Gruppenrolle → eigener TWF-Modus). Ohne vergebene Rollen (viele Gruppen in Forever) gilt ein Krieger in Verteidigungshaltung nicht als Tank → kein Braun, falsches Symbol.
  - Idee: **Schalter** (Vorschlag: Standard aus, wie vom Nutzer gewünscht optional) „Tank auch ohne Gruppenrolle erkennen“. Ist er an, gilt als Tank, wer keine Rolle hat und
    - die **Maintank-Markierung** im Schlachtzug trägt (`GetPartyAssignment("MAINTANK", einheit)`),
    - **Krieger in Verteidigungshaltung**, **Druide in Bär-/Terrorbärform**, **Paladin mit Zorn der Gerechtigkeit** (Buffs/Haltung; eigener Charakter über `GetShapeshiftForm`, AN liest Zorn schon).
    - Eine vergebene Gruppenrolle hat immer Vorrang; einmal erkannt bleibt er bis Kampfende Tank (gegen Flackern bei Haltungswechsel – wie Brentagon 2.8.3).
  - Anlass: Konkurrenzabgleich 2026-11-28 – Brentagon, ForeverThreat (iThomthi), ThreatClassic2 und NKThreat (Maintank) erkennen so; Kommentare bei Brentagon („mit 2 Tanks rote Plates, obwohl ich Tank war“).
  - Zu klären: Gilt die Erkennung auch für den **eigenen** Modus (automatisch Tank-Modus bei Verteidigungshaltung, Zusammenspiel mit AB-Sync) oder nur für die **anderen** in der Gruppe? Welche Haltungen/Formen genau auf Forever (spellIds prüfen)? Ein Schalter für alles oder je Weg? Texte 4 Sprachen, Kompendium-Seite Anpassung ergänzen.
  - **Erst Machbarkeitstest**: Buffs der Mitspieler im Kampf in Instanzen evtl. nicht lesbar (laut NKThreat) → in Gruppe + Instanz testen, z. B. `/run for i=1,4 do local u="party"..i if UnitExists(u) then print(UnitName(u),GetPartyAssignment("MAINTANK",u),C_UnitAuras.GetAuraDataByIndex(u,1,"HELPFUL") and "Buffs lesbar" or "keine/gesperrt") end end` (draußen und im Instanzkampf).

# Teil 4 — Bugs

## Bugs (offen)

- **B17 Nacharbeiten zu B16 aus der Codex-Prüfung (2027-01-01, Lauf …-8f7d, alle niedrig) — OFFEN, für 1.1, Einbau erst auf Ansage:** F04 Symbol fährt beim Zielruf nicht mit dem Balken mit (war in 1.0 auch so; `orig` um denselben Versatz mitführen); F01 bei „aus“/gestapelt Anker zurückgeben und Hooks ruhen lassen; F02 Questie-Symbol eindeutiger erkennen; F03 `orig:SetSize` absichern, Maße erst nach Erfolg merken; F05 `twfAggroLine` ausschließen, seltener suchen.
- **B16 Questie-Symbol an der Nameplate schwebt zu hoch (gemeldet 2027-01-01, Nutzer mit Bild) — ✅ VERÖFFENTLICHT mit 1.0.1 am 2027-01-01 (Nutzer: „Ja, beheben“), im Spiel bestätigt 2027-01-01 (Questie, Nutzer: „Ja, sitzt“):** `keepForeign`/`moveForeign` in Zielruf.lua. Erster Versuch im Spiel ohne Wirkung (2027-01-01): las `GetPoint`, das an Nameplates gesperrt ist. Zweiter Versuch: Anker beim `SetPoint` der anderen Addons merken, Questies ersten Anker aus dessen Einstellungen nehmen; im Nachbau mit gesperrtem `GetPoint` geprüft. Testfassung mit Messwerten wieder entfernt, im Spielordner liegt die Datei aus dem Repo. Grenze: nur Elemente, deren Elternrahmen die Nameplate ist; DBMs Nameplate-Symbole hängen an einem eigenen Rahmen und sind nicht erfasst.
  - Ursache am Code gefunden, im Spiel noch nicht gegengeprüft: Der Zielruf macht alle Nameplates dauerhaft höher (`updateRoom`, `callUp` + `HEADROOM`), auch ohne gerufenen Gegner. Questie hängt sein Symbol an `LEFT` (halbe Höhe) der Nameplate, es rutscht also um die halbe Zusatzhöhe nach oben: Standard 90 → 60, Nutzer 120 → 75 (im Bild rund 80). Betrifft jedes Addon, das an Mitte/Seite/Oberkante der Nameplate ankert; nicht bei „Gestapelt“.
  - Lösungsvorschlag: fremde Elemente, die direkt an der Nameplate ankern, auf einen eigenen Rahmen in Blizzards Originalmaß (unten an der Nameplate) umhängen; beim Ausschalten zurück. Questie selbst nicht ändern.
  - Gegenprobe: „Gegner aus der Liste rufen“ außerhalb des Kampfs aus → Symbol sitzt wieder am Balken.
- **B15 Zielruf: kleine Fehler aus der Codex-Prüfung (2027-01-01) — OFFEN, nächste Version, Einbau erst auf Ansage:**
  - F05 nachgestellt: Maus auf Zeile B, während A gerufen ist; läuft A ab, bleibt B klein. Eintrag in `shapes` auch für `hovered` behalten.
  - F02 nachgestellt: „Nach oben“ im Kampf verstellt, Kampf endet während des Rufs → Balken und Klickfläche auseinander. Nach `updateRoom` alle `shapes` mit `redo` neu setzen, `installHit` mit aktueller Verschiebung.
  - F01 am Code bestätigt: `t.plateUnit` in Detection.lua nur für Zeilen mit `seen[key]` übernehmen.
  - F06 nachgestellt: schlägt `SetNamePlateSize` fehl, gedrosselt neu versuchen (`wanted` zurücksetzen).
  - F03/F08: bei „aus“ Klickfläche zurückgeben und Takt früh verlassen. F04: verschobene Klickfläche nach dem Kampf sicherheitshalber zurücksetzen.
  - F07 (strengere Gegnerprüfung) abgelehnt: könnte den Zielruf in Dungeons ausschalten.
- **B14 Stufenfarbe an der Nameplate grau statt grün (gemeldet 2026-12-21, CurseForge) — ✅ UMGESETZT 2026-12-31 (1.0-dev, Nutzer: „Ja, beheben“), im Spiel ungetestet:** Neu `levelColor` in Nameplates.lua, Neuigkeiten-Text `NEWS_1_0_FIXED` (4 Sprachen). Befund: `paintLevel` in Nameplates.lua nutzt `GetCreatureDifficultyColor(level)`, Blizzards Zielrahmen `GetDifficultyColor(C_PlayerInfo.GetContentDifficultyCreatureForPlayer(unit))`. Gleiche Abfrage nehmen, bei unlesbarem Wert bisheriger Weg. Test: Gegner Stufe 54 in Düsterbruch, Farbe wie im Zielrahmen.
- **B13 Namensfarbe am Gegner bleibt auch mit Balken (Nutzer 2026-12-06: „kein Bug, wir haben es vergessen zu berücksichtigen, bau das ein“) — ✅ UMGESETZT 2026-12-06 (0.9-dev), im Spiel ungetestet:** Ohne Balken (Nur-Name) war der Name gelb/rot wie im Spiel, sobald der Balken kam (Ziel oder Zustand mit Balken) war er weiß. Jetzt `fillName(p, unit, true)` auch im Balken-Zweig von `update()` in Nameplates.lua (`UnitSelectionColor`, geheim → weiß wie bisher); Vorschau mit Balken nutzt ebenfalls `PLATE_TABLE.PREVIEW.NAME_COLOR` statt Weiß. Test: Gegner gelb und rot anvisieren und wieder abwählen, Name behält die Farbe; Vorschau im Reiter Nameplates.
- **B12 Debuffleiste verschwindet im Dungeon (gemeldet 2026-11-22, Spieler-Feedback CurseForge) — OFFEN, Ursache unklar:**
  - Meldung (EN, sinngemäß): Die Debuffs an der Nameplate verschwinden, sobald der Spieler in einen Dungeon geht; eine Option dafür findet er nicht. Version, Rolle und Einstellungen nicht genannt.
  - Stand: I23 (Debuffleiste An) wurde 2026-11-06 in Gruppe + Instanz getestet, damals **ohne** I25. **I25 (Position Unter / Größe ≠ 100 %) wurde nur draußen getestet** – in Instanzen nie.
  - Verdacht 1 (Claude): `placeDebuffs` (Nameplates.lua) macht `ClearAllPoints` und danach `SetPoint`. Sind Blizzards Nameplate-Teile in Instanzen gesperrt (vgl. `GetPoint` „restricted regions“, I25-Test), schlägt `SetPoint` evtl. fehl, **nachdem** die Leiste schon abgehängt wurde → sie hat keinen Ankerpunkt mehr und ist unsichtbar. Träfe nur Spieler mit „Unter“ oder Größe ≠ 100 %.
  - Verdacht 2: Der Spieler nutzt gar keine TWF-Nameplates bzw. die Debuffleiste ist auf Aus (dann zeigt nur Blizzard seine Debuffs, und das Verschwinden käme von Blizzard bzw. dem Forever-Client).
  - Verdacht 3: In Dungeons zeigt TWF bei manchen Zuständen nur den Namen (kein Balken → keine Debuffleiste), z. B. außerhalb des Kampfs.
  - **Nutzer 2026-11-22:** in der Instanz ist die Debuffleiste bei ihm immer da, bei Größe 50–200 % → Verdacht 1 (Verschieben scheitert) für die Größe unwahrscheinlich; „Unter“ noch offen.
  - Nächster Schritt: Nutzer testet im Dungeon mit 0.8 – (a) Über + 100 %, (b) Unter, (c) Größe 150 %, jeweils mit `/twf debug`-Meldung „Debuffleiste lässt sich nicht verschieben“; Spieler nach Version, TWF-Nameplates an/aus und Debuffleisten-Einstellung fragen.
- **B11 Tooltip „Deckkraft“ in der Farbtabelle nennt falschen Reiter (gefunden 2026-11-20 beim Abgleich mit dem Handbuch) — ✅ UMGESETZT 2026-11-20 (0.8-dev, im Spiel ungetestet):** `TIP_ROW_ALPHA` verwies für Ziel/hinter Wänden auf „Regler im Reiter Allgemein“, die Regler stehen aber im Reiter Nameplates, Abschnitt Deckkraft. Text in DE/EN/ES/FR korrigiert.
- **B10 Freundliche Nameplates verschwinden (gemeldet 2026-11-16, Spieler-Feedback CurseForge) — ✅ UMGESETZT 2026-11-20 (0.8-dev, Nutzer: „lass die originalen, bau es ein, schreib gleich Notes“), im Spiel ungetestet:** `Nameplates.lua` `update()` blendet Blizzard nur noch bei Gegnern aus (`hideBlizzard` nach der `UnitCanAttack`-Prüfung); freundliche Einheiten bekommen beim Wechsel einmal `showBlizzard` (+ Zauberleiste/Debuffs zurück); Merker `uf.twfEnemy` am (wiederverwendeten) Frame, der SetAlpha-Hook greift nur bei `twfEnemy`. Texte: `TIP_TWF_NAMEPLATES` und Buch `BOOK_OT_TWF_PLATES` (4 Sprachen), Patchnotes `NEWS_0_8_FIXED` (erster Punkt). Tests allein möglich (Stadt, Umschalt+V, Wechsel Freund/Feind, TWF-Nameplates aus/an); Duell nur mit Mitspieler. Antwort an den Spieler schon geschrieben (16.11.). Alter Text: Mit „TWF-Nameplates“ an sind Nameplates von Spielern und freundlichen NPCs in der Nähe komplett weg (kein Ersatz durch TWF) → Mitspieler/NPCs schwer anzuvisieren. Außerhalb von Instanzen, allein und in Gruppe; **in Dungeons alles normal**. Ursache (Code gelesen, nicht im Spiel geprüft): `Nameplates.lua` `update()` ruft `hideBlizzard(uf)` für **jede** Nameplate auf und prüft erst danach `UnitCanAttack`; freundliche Einheiten bekommen dann nur `hidePlate` → unsichtbar. In Instanzen sind freundliche Nameplates gesperrt (`IsForbidden`, TESTS-MACHBARKEIT.md:128), `hideBlizzard` greift dort nicht → sichtbar. Herkunft: Ausblenden der freundlichen Nameplates stammt aus altem L (Symbol über dem Kopf, J Zeile „und die freundlichen Nameplates (siehe L)“); L wurde 2026-10-12 zurückgenommen, das Ausblenden blieb. **Fix-Idee (nicht freigegeben):** nur Gegner-Nameplates ausblenden, freundliche im Original lassen (`showBlizzard`); SetAlpha-Hook nur greifen lassen, wenn der (wiederverwendete) Frame gerade einen Gegner zeigt (Merker am Frame statt nur `active()`); wird eine Einheit feindlich (Duell), bekommt sie wie bisher die TWF-Nameplate; Anforderung J anpassen. Antwort an den Spieler (EN) noch offen.
- **B9 Tank-Vorsprung: zwei Namen für dieselbe Funktion (gefunden 2026-11-14) — ✅ UMGESETZT 2026-11-20 (0.8-dev, im Spiel ungetestet): `OPT_LIST_LEAD` in DE/EN/ES/FR = Text von `OPT_PLATE_LEAD`, Tooltips passten schon.** `OPT_PLATE_LEAD` „Tank: Vorsprung statt Aggro-%“ (Reiter Nameplates) und `OPT_LIST_LEAD` „Tank: Vorsprung in der Liste“ (Reiter Ansicht, Abschnitt Liste) nutzen beide `ns.leadValue` mit denselben Bedingungen (Tank, Gruppe, du hältst den Mob). **Beschlossen (Nutzer 14.11.):** beide heißen gleich **„Tank: Vorsprung statt Aggro-%“** (DE/EN/ES/FR, nur `OPT_LIST_LEAD` ändern; Tooltips mitprüfen). Standardwerte (Liste an, Nameplates aus) bleiben – nicht entschieden. „Vorsprung beim Halter“ (Klassik) ist eine andere Funktion und bleibt. Im Buch bereits so benannt.
- **B8 Ziel-Rahmen in der Liste: obere Kante fehlt (gemeldet 2026-11-14, Screenshot 0.7) — ✅ UMGESETZT 2026-11-20 (0.8-dev, Nutzer: „B8 fix es“), **im Spiel getestet 2026-11-20 (Nutzer: „B8 ja“)**:** Rahmen (`row.glow`) liegt jetzt `LEVEL` = 3 Ebenen über dem Balken (`ROW.GLOW.LEVEL`, `K.HOLDER_GLOW.LEVEL`), in Liste und Klassik-Fenster (Ziel/Fokus). Patchnotes `NEWS_0_8_FIXED` (4 Sprachen) ergänzt. Alter Text: Beim eigenen Ziel ist der pulsierende Rahmen um die Listenzeile oben nicht zu sehen. Vermutete Ursache (Code gelesen, nicht im Spiel geprüft): `row.glow` (List.lua `ns.createGlow(row, ROW.GLOW)`) liegt mit `ROW.GLOW.INSET = 0` genau auf dem Zeilenrand (0–2 px), der Balken sitzt `BAR_INSET = 3` innen, sein Rahmen-Atlas `ui-castingbar-frame` ragt aber `BORDER_INSET = 2` nach außen (also 1–3 px) und liegt auf gleicher Frame-Ebene wie der Rahmen → überdeckt ihn; der Atlas ist oben offenbar kräftiger, daher fehlt vor allem die Oberkante. Bei den Nameplates ist das schon gelöst (`INSET = 5`, „Rahmen liegt außen um den Balkenrahmen“). Fix-Idee: Glow über den Balken legen (`SetFrameLevel(row.bar:GetFrameLevel() + 3)`) und/oder außen ansetzen (INSET ≥ 1, dann ggf. `ROW.SPACING` prüfen, damit Nachbarzeilen nicht überlappen). Erst nach Freigabe ändern.
  **Nachtrag 2026-11-14:** Gleicher Fehler im **Ziel-Fenster (Klassik.lua)** – der goldene Rahmen um die Zeile des Halters (`ns.createGlow(row, K.HOLDER_GLOW)`, `INSET = 0`, `EDGE = 2`) wird vom Balkenrahmen überdeckt, gleicher Aufbau (`ROW.BAR_INSET = 3`, `makeCastBar`). Fix für Liste und Klassik gemeinsam machen (betrifft dann auch das Fokus-Fenster in Klassik-Darstellung).
- **B7 Tooltip „Aggro-Ziel anzeigen“ beschreibt die Liste falsch (gefunden 2026-11-14) — ✅ UMGESETZT 2026-11-20 (0.8-dev, im Spiel ungetestet): `TIP_SYMBOL_MARKS` DE/EN/ES/FR neu: Liste nur Symbol; Nameplate Tank Symbol + Name, DD/Heal nur Symbol; greift er dich an bzw. Balken blau: nichts.** `TIP_SYMBOL_MARKS` (alle Sprachen) klingt so, als stünde im Tank-Modus auch in der Liste der Spielername („an der Nameplate des Mobs und in der Liste … Tank-Modus: Rollensymbol und Name“). Laut Code zeigt die Liste in jeder Rolle **nur das Rollensymbol** (`List.lua` Schritt 3), den Namen gibt es nur an der Nameplate im Tank-Modus (`Symbols.lua` showLine/showName). Fix: Tooltip-Text in DE/EN/ES/FR klarstellen (Liste = nur Symbol; Nameplate: Tank Symbol + Name, DD/Heal nur Symbol; greift er dich an: nichts). Nur Text, kein Code. Noch nicht umgesetzt.
- **B6 Linksklick aufs Minimap-Symbol blendet nur die Liste aus (gemeldet 2026-11-14) — ENTFÄLLT 2026-11-20: Linksklick öffnet jetzt das Kompendium, Ein-/Ausblenden über den Button gibt es nicht mehr (AP).** Linksklick auf das TWF-Minimap-Symbol blendet nur die Liste (TWF-Fenster) aus/ein, die Ziel- und Fokus-Fenster bzw. -Mauern bleiben stehen. Soll laut Nutzer: ein Klick blendet **alle** Fenster/Mauern gemeinsam aus bzw. wieder ein. Noch nicht untersucht, nichts geändert.
- **B5 Versionshinweis kommt nicht an (gemeldet 2026-11-08) — ✅ ERLEDIGT 2026-12-31 (Nutzer: „kannst abhaken, das kommt korrekt“; ohne Änderung am Code):** Alte Meldung: Nutzer mit 0.7 (CurseForge, Spiel neu gestartet), Mitspieler mit 0.6 in normaler Gruppe – Mitspieler bekam keinen Hinweis „neuere Version“. Manuelles Senden `C_ChatInfo.SendAddonMessage('TWF','V:0.7','PARTY')` → Ergebnis **0 (Erfolg)**, Mitspieler sah trotzdem nichts. Ausgeschlossen: Dev-Version, falscher Kanal (keine Gruppensuche). **Nächste Tests (mit Helfer):** A) beim Mitspieler Lauscher auf CHAT_MSG_ADDON (Präfix TWF), dann senden – kommt die Nachricht an? B) beim Mitspieler `GetAddOnMetadata(...,'Version')` + `IsAddOnLoaded`. Mögliche Verbesserungen danach: zusätzlich senden, wenn ein **neues Mitglied** der Gruppe beitritt; Rückgabewert von SendAddonMessage prüfen (bei Ablehnung nicht drosseln); bei Gruppensuche INSTANCE_CHAT.
- **B4 Bartender stört TWF (gesehen 2026-10-21 im Stress-Test, zufällig) — OFFEN, später anschauen:** Was genau passiert, ist noch nicht beschrieben (Lua-Fehler? Mauern falsch/unsichtbar/verzerrt? Liste?). Vermutung: Bartender ersetzt Blizzards Aktionsleisten → die Mauern (Leiste.lua) messen/docken an `MultiBarRight…`/`SKIN_SOURCES`, die Bartender ausblendet oder umbaut → Ersatz-Platz aus B3 greift evtl. nicht sauber. Nächste Schritte: vom Nutzer Screenshot/Fehlertext holen, Bartender-Leisten als Andock-/Maßquelle prüfen oder bei Bartender immer Ersatz-Platz nehmen (nur Idee).

## Bugs (behoben)
- **B3 Mauern unsichtbar/verschoben, wenn die Seitenleisten woanders stehen (gemeldet 2026-10-19 von einem Spieler mit 0.5) — ✅ BEHOBEN in 0.5.1:** TWF nahm Seitenleisten als Maß/Anker, sobald sichtbar – auch waagerecht oder mitten im Bild (Höhe Knopf 1→12 dann winzig/negativ, Anker irgendwo). Jetzt nur Seitenleisten, die **senkrecht am rechten Rand** stehen (`C.BAR.SIDE_EDGE_PX`, `SIDE_PAIR_PX`, `SIDE_COLUMN_PX`); sonst die Mauern selbst **am rechten Bildschirmrand** (`EDGE_X`), **mit gleichem Aussehen**: Knopfgröße und Knopf-Rahmen von einer beliebigen Aktionsleiste (`SKIN_SOURCES`), Höhe wie 12 Knöpfe senkrecht (Nutzer: Design soll gleich bleiben); senkrecht mittig, aber unterhalb der Minikarte (`MINIMAP_GAP`) und nicht unten aus dem Bild. Frei hingezogene Mauern bleiben, wo sie sind.

- **B2 Gegner doppelt in der Liste (gemeldet 2026-10-17, Instanz) — ✅ BEHOBEN 2026-10-17, in der Instanz getestet (Nutzer: kein Doppeleintrag mehr):** In Instanzen ist die GUID geheim; der Token war dann der Schlüssel, derselbe Mob stand als `target` und als `nameplateN` doppelt in der Liste. `UnitIsUnit` ist dort lesbar (getestet: Nameplate vs. target = true). Fix in `Detection.lua`: Schlüssel = Nameplate-Token desselben Mobs (`tokenKey`), weitere Token desselben Mobs (auch `partyNtarget` ohne Nameplate) werden per `UnitIsUnit` übersprungen; Ziel-Hervorhebung in der Liste über `UnitIsUnit(…, 'target')`. Debug-Code `MERGED` (023).

- **B1 Schlachtzugsymbole fehlen bei TWF-Nameplates (gemeldet 2026-10-04) — ✅ BEHOBEN 2026-10-13:** Blizzards Symbol wird zusätzlich umgesetzt (über dem Namen bzw. links vor dem Balken, `placeRaidIcon`). Blizzards `UnitFrame.RaidTargetFrame` bleibt per `SetIgnoreParentAlpha(true)` sichtbar (Symbol erscheint laut Nutzer wieder; Optik/Position noch zu beurteilen). Ursprüngliche Beschreibung: Sind die TWF-Nameplates an, sieht man Blizzards Schlachtzugsymbole (Totenkopf, Stern …) nicht mehr, sobald man nah dran ist. Ursache (vermutet): Nah dran zeigt Blizzard das Symbol an der Nameplate, deren Optik TWF ausblendet (aus der Ferne zeichnet das Spiel es selbst über dem Kopf). Lösungsidee: Blizzards Symbol-Element der Nameplate (vermutlich `UnitFrame.RaidTargetFrame`) per `SetIgnoreParentAlpha(true)` sichtbar lassen, wie bei der Zauberleiste (T5i), Position am TWF-Balken. Vorher testen: Feldname + ob es im Kampf und in Instanzen sichtbar bleibt.

# Teil 5 — Veröffentlichungen

## Regeln für jedes Release (Nutzer 2026-11-20, gelten ab dem Einbau des Handbuchs, AP)
1. **Patchnotes auch ins Handbuch:** Die neuen `NEWS_<Version>_*`-Texte erscheinen im Kapitel Patchnotes. Dabei prüfen:
   - Jede Version **beginnt auf einer neuen Seite**.
   - Die **Versionsliste** (Inhaltsverzeichnis des Kapitels) geht auf einer **neuen Seite weiter**, wenn es zu viele Einträge für eine Seite werden. *(Umgesetzt 2026-11-20 in Buch.lua: Versionen beginnen auf neuer Seite, die Versionsliste läuft automatisch auf die nächste Seite weiter.)*
2. **Addon mit dem Handbuch abgleichen:** Gibt es **neue Funktionen**, die im Buch nicht beschrieben sind? Verhält sich eine **Funktion anders**, als das Buch sagt? Fundstellen im Buch nachziehen (alle Sprachen), bevor das Paket gebaut wird.

## Veröffentlichung 1.0.1 — am 2027-01-01 um 18:32 hochgeladen (CurseForge-Datei 10802992)
- Inhalt: nur B16 (Questie-Symbol). Nutzer: „lad es hoch … 1.0.1“, erster Upload über `curseforge.py hochladen`. Codex-Prüfung …-8f7d ohne kritischen Fund, Nacharbeiten in B17. Spielordner = Paket. Commit + Tag `twf-v1.0.1` am 2027-01-01 auf GitHub (Nutzer: „die ganzen Commits machen“). TOC bleibt 1.0.1, bis die 1.1 beginnt (dann `1.1-dev`).

## Veröffentlichung 1.0 — vom Nutzer am 2027-01-01 bei CurseForge hochgeladen
- Inhalt: **AS** (Zielruf), Fix **B14**. Paket `release/ThreatWallForever-1.0.zip` (37 Dateien), `release/ThreatWallForever-1.0-patchnotes.html`, Changelog komplett. TOC im Repo und Spielordner `1.0`.
- **Spieltest 2027-01-01 (Nutzer):** Zielruf im Kampf, Einstellungen und `/reload` in Ordnung. Stufenfarbe mangels Gegner nicht getestet, Nutzer vertraut darauf.
- **Codex-Prüfung 2027-01-01** (Lauf …-f50a): F01, F02, F03, F05, F06, F08 bestätigt, F04 als Absicherung, F07 abgelehnt. Nutzer 2027-01-01: „können wir erst mal so lassen“ → 1.0 geht ohne Korrekturen raus, siehe B15.
- Allgemeiner Text über „Neu“ (Nutzer 2027-01-01): `NEWS_<Version>_INTRO`, Fenster + Kompendium + Changelog. Spielordner seit dem Upload gleich dem 1.0-Paket.
- Neujahrsgruß neben „NEU“ im Neuigkeiten-Fenster (Nutzer 2027-01-01): `NEWS_<Version>_GREET`, nur solange die Version neu ist; Paket danach neu gebaut.
- Hochladen macht der Nutzer selbst von Hand (2027-01-01). Commit 51da5c4d + Tag `twf-v1.0` am 2027-01-01 auf GitHub (nur TWF). TOC im Repo jetzt `1.1-dev`, im Spielordner `1.0`.

## Veröffentlichung 0.5.1 — fertig gebaut 2026-10-19 (Fix B3)
- Paket `release/ThreatWallForever-0.5.1.zip`, Changelog `release/ThreatWallForever-0.5.1-patchnotes.html` (4 Sprachen), Eintrag im Neuigkeiten-Fenster. Tag `twf-v0.5.1`. Danach (auf Ansage) TOC → `0.6-dev`.

## Veröffentlichung 0.5 — fertig gebaut 2026-10-19 (Upload bei CurseForge durch den Nutzer)
- Paket `release/ThreatWallForever-0.5.zip` (23 Dateien, identisch mit Spielordner), Changelog `release/ThreatWallForever-0.5-patchnotes.html` (DE/EN/ES/FR, mit Neustart-Hinweis), Gesamtprotokoll `PATCHNOTES.html`, CurseForge-Beschreibung aktualisiert (`CURSEFORGE-BESCHREIBUNG.html`), Kurzfassung im Neuigkeiten-Fenster abgeglichen. TOC `0.5`, Tag `twf-v0.5`. **Nächster Schritt (auf Ansage): TOC → `0.6-dev`.**
- **Name in sichtbaren Texten „Threat Wall Forever“** (getrennt geschrieben, Nutzer 2026-10-18): Addon-Liste (TOC-Titel), Chat-Präfix, alle Locale-Texte. Intern (Ordner, Variablen, Kommentare) bleibt „ThreatWallForever“. CurseForge-Beschreibung/Patchnotes beim Abschluss ebenso.
- **Aufgeräumt vor 0.5 (2026-10-18):** Menu.lua samt `C.MENU` entfernt (Minimap-Menü seit 0.4 ungenutzt), Marks.lua + `/twf mark` entfernt (AG), Baustein „text“ in Settings entfernt, `SYMBOL_LAYOUT.LIST_GAP` und `hex()` in Leiste.lua entfernt; Prüfung auf ungenutzte Funktionen, Konstanten, Standardwerte und Texte: sonst nichts gefunden.
- **Tests 2026-10-18 (allein, Nutzer: „scheint alles i. O., ohne Lua-Fehler“):** Farben gleich aus/an + Fensterhöhe, Lebensfarbe am Mob, „Alles fixieren“ (Fenster + Leisten), Leisten an/aus, Andocken + nach /reload, Fokus-Leiste, Tooltip Rollen-Sync ohne Viereck. **Weitere Einzeltests 2026-10-18 bestanden:** Leisten „Nur im Kampf sichtbar“, Deckkraft der Leisten, „Liste anzeigen“, Rahmenfarbe Ziel, Liste „Nur in einer Gruppe zeigen“ (Fenster verschwindet), Leisten „Nur in einer Gruppe sichtbar“, Aufteilung der Reiter. **Offen vor Upload:** Gruppe (Mitspieler auf dem Turm, Vorsprung, Aggro-Wechsel, Alarm ≥ 85 %, Tooltip live, Rollensymbol in der Liste) und Instanz.
- **Patchnotes erst zum Schluss** (Nutzer 2026-10-18): wenn 0.5 fertig ist, Stand 0.4 (Tag `twf-v0.4`) mit 0.5 abgleichen und daraus die Patchnotes schreiben; der Entwurf ist bis dahin nicht gepflegt.
- Bisher: **AD** (Einstellungen in drei Reitern). TOC steht schon auf 0.5, Patchnotes-Entwurf in `release/ThreatWallForever-0.5-patchnotes.html` und oben in `PATCHNOTES.html` (wird erweitert). Kein Paket, kein Tag.

## Veröffentlichung 0.4 — 2026-10-18 bei CurseForge veröffentlicht
- Inhalt: **Z** (Tank: Vorsprung statt Aggro-%, Balken + Liste getrennt), **AA** (Leben in % oder als Zahl), **AB** (Rollen-Sync Gruppe → TWF), breiteres Prozentfeld in der Liste.
- Tests 2026-10-17: Version/Einstellungen ✅, Leben als Zahl ✅, Liste dreistellig ✅, Rollen-Sync ✅, Tank-Vorsprung in der Gruppe ✅. Offen: Vorsprung allein (kein „0 %“), Instanz.
- Paket `release/ThreatWallForever-0.4.zip`, Changelog `release/ThreatWallForever-0.4-patchnotes.html` (DE/EN/ES/FR), Gesamtprotokoll `PATCHNOTES.html`.

## Veröffentlichung 0.3 — 2026-10-17 bei CurseForge veröffentlicht
- Inhalt: Anforderungen **V**, **W** (Fensterhöhe wächst mit, Min./Max. Zeilen), **X** (Live-Aggro-% in der Liste), Sprachen **Español/Français** (G/I3), Übersetzen über GitHub (**Y**) und Fix **B2** (doppelte Zeilen in Instanzen). V: (Reiter Allgemein/Nameplates, Tabelle pro Zustand mit Farbe, Deckkraft, Blinken, Rahmenfarbe, Balken zeigen; „Farben gleich“ oder je Tank/DD/Heal; Rolle dreiteilig). Tests 1–4 und Instanz-Test bestanden.
- Paket `release/ThreatWallForever-0.3.zip`, Changelog `release/ThreatWallForever-0.3-patchnotes.html`, Gesamtprotokoll `PATCHNOTES.html`.
- Achtung: neue Datei `PlateStates.lua` → TOC geändert, nach dem Update ist ein kompletter Neustart des Spiels nötig (steht in den Patchnotes).

## Veröffentlichung 0.2 — 2026-10-17 bei CurseForge veröffentlicht
- Inhalt: Anforderungen **P–U** (Aggro-% im Balken, graue Balken außerhalb des Kampfs, Deckkraft-Regler, rot blinkender Rahmen, zweiter Tank braun, fremde Mobs dunkelgrau). Allein und (T) in der Gruppe getestet; offen: Instanz-Test.
- Paket `release/ThreatWallForever-0.2.zip`, Changelog `release/ThreatWallForever-0.2-patchnotes.html` (nur 0.2), Gesamtprotokoll `PATCHNOTES.html`.
- Neues Logo „TWF als Burgmauer“ (`logo/twf-logo-mauer-*`, `release/logo-bauen.py`); das Schild-Logo war zu nah an ForeverThreatPlate.
- Offen: CurseForge-Beschreibung auf 0.2 bringen; Projektname/Kurzbeschreibung/Kategorien für die Suche (Vorschlag: „ThreatWall Forever – Aggro Warning & Threat Nameplates“). ✅ Screenshots bei CurseForge hochgeladen (Nutzer, 2026-10-17). Instanz-Test folgt.

## Veröffentlichung 0.1 — vorbereitet 2026-10-13
- ✅ Code bereinigt (eigener Commit): tote Variablen (`placePending`, `scroll`, `ns.ADDON`), ungenutzte Texte/Codes (`TT_CLICK`, `NO_NAMEPLATES`, `DEBUG_ON/OFF`), veraltete Kommentare; Debug-Texte komplett Deutsch (Dump, laufende Meldungen, `/twf mark`); Spieler-Hilfe ohne Entwickler-Befehle.
- ✅ TOC-Beschreibung (EN + DE) neu, ohne „Klick zum Zielwechsel“.
- ✅ `PATCHNOTES.html` (HTML, erst Deutsch, dann Englisch).
- ✅ `CURSEFORGE-BESCHREIBUNG.html` (erst Deutsch, dann Englisch), inkl. Bedeutung der Balkenfarben (Blau = noch nicht erfasst, aktiv eingreifen).
- ✅ Release-Paket `wow-addons/release/ThreatWallForever-0.1.zip` (nur Lua-Dateien, TOC, LICENSE; ohne Doku).
- ✅ Abschlusstest bestanden, `master` + Baseline-Tag gepusht, **Upload bei CurseForge durch den Nutzer am 2026-10-13** (wartet auf Freischaltung).
- ✅ Logo (`logo/`, gebaut mit `release/logo-bauen.py`; ab 0.2 neues Motiv „TWF als Burgmauer“ `twf-logo-mauer-*`, das Schild war zu nah an ForeverThreatPlate), Beschreibung und Patchnotes farbig gestaltet. KI-Hinweis: CurseForge verlangt keine Kennzeichnung von KI-Code (nur bei irreführenden Vorschaubildern); freiwilliger Satz in der Beschreibung wurde vorgeschlagen, Entscheidung offen.
- ✅ Entschieden: Der Knopf „Spiel-Optionen öffnen“ im Hinweis-Popup **bleibt** (`C.HINT.SHOW_OPTIONS_BUTTON = true`). Regel 5: Rechenschritte (`+ 0.5`, `/ 2`, `2 *`) sind erlaubt.

# Teil 6 — Archiv

Ersetzte bzw. zurückgenommene Anforderungen, alte ToDos und die frühen Ideen vom Oktober-Anfang (alle in späteren Anforderungen aufgegangen). Nur zum Nachlesen.

## L (alt, Version 1) — ZURÜCKGENOMMEN 2026-10-12
**Stand:** Version 1 war gebaut und teilgetestet, ist aber wieder aus `master` entfernt. Der Code liegt zur Ansicht im Git-Zweig `archiv/twf-symbole-v1` (Commit `d7687a8`). Alles Folgende beschreibt Version 1 und ist **keine gültige Anforderung mehr**, bis der Nutzer ein neues Konzept festlegt.
Erster Schritt zum Ausprobieren („anfangen und schauen, wie sich das macht“).
- **Szenario:** Ich tanke eine Gruppe Gegner und verliere bei einem Mob die Aggro.
  - Auf der **TWF-Nameplate dieses Mobs** erscheint das **Rollensymbol seines neuen Ziels**, z. B. das Heiler-Kreuz, wenn der Mob zum Heiler läuft.
  - **Gleichzeitig** bekommt der **Heiler dasselbe Symbol über den Kopf**.
- **Symbol über dem Kopf des Spielers** sitzt an seiner **freundlichen Nameplate** (die müssen an sein, siehe M). Ihre Optik hängt an der Checkbox „TWF-Nameplates“ (bestätigt):
  - **an:** Blizzards freundliche Nameplates sind **ausgeblendet**; über einem Spieler erscheint nur das Symbol, wenn ein Mob zu ihm wechselt.
  - **aus:** Die freundlichen Nameplates sind im Blizzard-Original sichtbar; das Symbol kommt zusätzlich darüber (sofern die Symbol-Markierung an ist).
- Das Symbol erscheint **auch in der TWF-Liste** vor dem Gegnernamen (bestätigt).
- Zwei Spieler mit derselben Rolle (z. B. zwei DDs) mit je einem Mob → beide Mobs zeigen dasselbe Symbol. **Für den Anfang okay** (bestätigt).
- **Optionen:** Die Symbol-Markierung ist im Einstellungsfenster **ein- und ausschaltbar** (Checkbox).
- Die Beschreibung oben gilt für den **Tank-Modus**.
- **DD/Heal-Modus** (vom Nutzer beschlossen 2026-10-04):
  - Normalerweise wird **kein Symbol** angezeigt (auch nicht bei Gelb, „kurz davor“).
  - Erst wenn **du selbst Aggro bekommst**, erhält **der Mob, der dich angreift**, ein Symbol auf seiner TWF-Nameplate.
  - Ist die Aggro wieder weg, verschwindet das Symbol.
  - Zweck: Du siehst sofort, **von welchem Mob** du die Aggro hast.
  - Du selbst bekommst im DD/Heal-Modus **kein** Symbol über den Kopf, nur der Mob (bestätigt).
  - Der Mob bekommt das **DD-Rollensymbol** (`ui-lfg-roleicon-dps`), unabhängig von deiner Rolle. (Ursprünglich Kampf-Symbol mit gekreuzten Schwertern; nach Test T8c als „hässlich“ verworfen, Nutzer-Entscheid 2026-10-04.)
    - Steht als eigener Eintrag im Symbolsatz in `Config.lua` (z. B. `AGGRO_SELF`), also genauso austauschbar.
- **Symbole: vorerst Rollensymbole (bestätigt), leicht austauschbar.**
  - Der Symbolsatz steht als **Tabelle in `Config.lua`** (Single Source): Rolle → Grafik, z. B. `TANK = "ui-lfg-roleicon-tank"`, `HEALER = "ui-lfg-roleicon-healer"`, `DAMAGER = "ui-lfg-roleicon-dps"`, plus `NONE` für „keine Rolle gesetzt“ = **DD-Rollensymbol** (statt Kampf-Symbol, nach T8c), also dieselbe Grafik wie `AGGRO_SELF`.
  - Jeder Eintrag darf zusätzlich einen **Bildausschnitt** (TexCoords) haben, für Dateien mit mehreren Symbolen in einem Bild.
  - Jede Grafik darf ein **Atlas-Name oder ein Dateipfad** sein (auch eigene `.tga`/`.blp` im Addon-Ordner); der Code erkennt das selbst (`C_Texture.GetAtlasInfo`). Gibt es einen Atlas nicht, wird automatisch das Ersatzsymbol genommen.
  - Größe, Versatz über der Nameplate bzw. dem Kopf stehen ebenfalls in `Config.lua`.
  - Austauschen = **nur** die Tabelle in `Config.lua` ändern, kein anderer Code. Später ggf. auch andere Sätze (Raid-Marker, Klassensymbole) als weitere Tabelle.
  - Quellen zum Aussuchen: https://wago.tools/db2/UiTextureAtlasMember?filter[CommittedName]=roleicon (Atlas-Namen), https://wago.tools/files (Dateien mit Vorschau). Auf Forever per Test prüfen, was davon existiert.
- Ermittlung des neuen Ziels: pro Gruppenmitglied `UnitDetailedThreatSituation(partyN/raidN, mob)` prüfen, wer `isTanking` ist (nicht geheim, weil Gruppen-Token).
- Offene Fragen:
  - **Instanzen:** Erlaubt Blizzard dort keine freundlichen Nameplates, kommt das Symbol stattdessen ans Gruppenfenster → testen.
  - **Rolle erkennen:** `UnitGroupRolesAssigned` liefert in Classic oft „NONE“, weil keiner eine Rolle gewählt hat. Dann wird das **DD-Rollensymbol** gezeigt (entschieden, nach T8c). Forever 1.60.1 hat laut API-Änderungen Rollenabfrage (Role Poll) eingebaut → testen, was `UnitGroupRolesAssigned` dort liefert.
- **Bekannte Grenze (Blizzard-Sperre, gemessen 2026-10-04):** In Instanzen sind freundliche Nameplates gesperrt (`IsForbidden`). Dort bleiben Mitspieler-Balken im Original sichtbar, und das Symbol über dem Kopf geht nicht. Ersatz: Symbol **immer zusätzlich am Gruppenfenster** (Nutzer-Entscheid „immer“), Modul `GroupFrames.lua`, kompakte Party-/Raidfenster.
- Tests dazu:
  - `UnitDetailedThreatSituation("partyN", mob)` im Kampf (Test 3 der alten Liste)
  - `UnitGroupRolesAssigned("partyN")`
  - Freundliche Nameplates + Symbol über dem Kopf, auch in einer Instanz

## Q. Graue Balken auch außerhalb des Kampfs + Leuchtrahmen am Ziel (vom Nutzer beschlossen 2026-10-16, war Idee I7) — **in 0.3 durch Anforderung V ersetzt** (Einstellungen jetzt in der Tabelle im Reiter Nameplates)
- **Checkbox „Balken auch außerhalb des Kampfs“** im Abschnitt Nameplates, Standard **aus** (`db.barsOutOfCombat`). An: Gegner außerhalb des Kampfs bekommen statt nur des Namens (Anforderung N) einen **grauen Balken** wie heute dein Ziel außerhalb des Kampfs. Aus: wie bisher.
- ~~**Dein Ziel außerhalb des Kampfs** (grauer Balken) bekommt einen **hellgelb leuchtenden, pulsierenden Rahmen** (`C.NAMEPLATES.GLOW`). Gleicher Rahmen-Code wie die Ziel-Zeile in der Liste (`ns.createGlow` in `Utils.lua`, aus `List.lua` herausgezogen).~~ **Vom Nutzer wieder herausgenommen (2026-10-16).** Der gemeinsame Rahmen-Code bleibt (Liste, Anforderungen S und T).
- Stand: ✅ gebaut 2026-10-16, getestet. In 0.3 durch V ersetzt („Balken zeigen“ bei „Außer Kampf“).

## R. Deckkraft der TWF-Balken als Regler (vom Nutzer beschlossen 2026-10-16) — **in 0.3 teilweise durch V ersetzt:** Regler „andere Gegner“ entfällt (Deckkraft pro Zustand); „Ziel“ und „hinter Wänden“ bleiben unter „Allgemein“
- Drei Schieberegler im Abschnitt Nameplates, 10-%-Schritte: **Ziel** (`alphaTarget`, Standard 100 %), **andere Gegner** (`alphaOther`, 60 %), **hinter Wänden** (`alphaOccluded`, 30 %).
- TWF setzt die Deckkraft selbst (`SetIgnoreParentAlpha(true)`), Blizzards Abdunkeln zählt für die Balken nicht mehr. Dein **Ziel** behält den Ziel-Wert auch **hinter Wänden** (Nutzer-Entscheid).
- Die Aggro-Ziel-Zeile über dem Mob (Anforderung L) übernimmt die Deckkraft des Balkens. Zauberleiste und Schlachtzugsymbol bleiben voll sichtbar. Nur-Name-Zustand unverändert (voll sichtbar, hinter Wänden ausgeblendet).
- Stand: ✅ gebaut 2026-10-16, getestet. In 0.3 teilweise durch V ersetzt; Ziel/Wand-Regler bleiben.

## S. Rot blinkender Rahmen bei Aggro-Problem (vom Nutzer beschlossen 2026-10-16) — **in 0.3 durch Anforderung V ersetzt** (Einstellungen jetzt in der Tabelle im Reiter Nameplates)
- **Gelbe und rote** TWF-Balken bekommen einen **rot blinkenden Rahmen** (`C.NAMEPLATES.ALARM`: rot, 3 px, 0,3 s, Deckkraft 1 → 0,1). Gleicher Rahmen-Code wie der Ziel-Rahmen (`ns.createGlow`).
- Gilt für **alle Mobs** (nicht nur das Ziel) und in **beiden Modi**: Tank = du verlierst die Aggro, DD/Heal = du ziehst Aggro.
- Checkbox **„Rot blinkender Rahmen“** im Abschnitt Nameplates, Standard **an** (`db.alarmFrame`).
- Der Rahmen erbt die Deckkraft des Balkens (Anforderung R), ist bei anderen Gegnern also etwas blasser als beim Ziel.
- Stand: ✅ gebaut 2026-10-16, getestet inkl. DD/Heal-Modus und in der Instanz (2026-10-17). In 0.3 durch V ersetzt.

## TODO (nächste Sitzung)
- ✅ Test 18 aus `TESTS-L-AGGROZIEL.md` (Debug-Zeilen) bestanden (2026-10-17). Keine offenen Tests mehr.
- ✅ Die Neuerungen vom 13.10. (Name außerhalb des Kampfs, Schlachtzugsymbol, Name hinter Wänden) wurden laut Nutzer **auch in der Instanz getestet** (bestätigt 2026-10-13).
- Siehe auch „TODO vor Veröffentlichung“.

## Weitere Anforderungen
- (hier sammeln)

## Frühe Ideen A – E (umgesetzt in J, K, L, B1)

Angeregt durch die Analyse von MiniMarkers (Verz, keine Lizenz → nur Ideen übernehmen, keinen Code). Wie das Ergebnis aussehen soll, ist noch offen.

### Grundprinzip
- Gegner-Nameplates bleiben im Spiel **an**, weil TWF die Daten braucht (sonst sieht TWF nur anvisierte Gegner).
- TWF liest **nichts Geheimes**. Es befestigt eigene Texturen an der Nameplate (`C_NamePlate.GetNamePlateForUnit(token)`) und vergibt Symbole selbst.

### Idee A. Ampel über dem Gegner
- Der Aggro-Status (rot/gelb/grün wie in der Liste) wird zusätzlich über dem Gegner angezeigt.
- Darstellung wählbar: Punkt / Rahmen oder Leuchten / Pfeil (nur bei Rot).
- Gleiche Logik wie die Liste: Tank- bzw. DD/Heal-Modus, nur Problem-Gegner, Grün nur mit „Alle Kämpfe zeigen“.
- Optionen: an/aus, Größe, Höhe (Versatz).
- Blizzards Lebensleiste nicht umfärben, weil das Spiel die Farbe zurücksetzt und die Leiste dann flackert.

### Idee B. Blizzard-Nameplates optisch ausblenden
- `UnitFrame:SetAlpha(0)`, sobald die Nameplate erscheint; der Basis-Rahmen bleibt (Position + Klickfläche).
- Die Ampel und die Symbole hängen am Basis-Rahmen und bleiben deshalb sichtbar.
- Option: immer / nur außerhalb von Instanzen / nie.
- Nebenwirkung: Leben, Zauberleiste und Debuffs sind weg; die unsichtbare Klickfläche über dem Kopf bleibt.

### Idee C. Lebensleiste gezielt wieder einblenden
- Weg 1 (bevorzugt): Blizzards UnitFrame für ausgewählte Mobs wieder auf `SetAlpha(1)` setzen. Dann ist das komplette Original zurück und es gibt kein Problem mit geheimen Werten.
- Weg 2 (optional): eigene Leiste. Nur möglich, wenn `UnitHealth` im Kampf nicht geheim ist.
- Auswahl: Problem-Gegner / aktuelles Ziel / alle im Kampf / keine.

### Idee D. Gleiche Symbole für Mob und Aggro-Spieler
- Bekommt ein Spieler (nicht der Tank) Aggro, vergibt TWF ihm ein Symbol (Raid-Grafiken `UI-RaidTargetingIcon_1..8`, selbst vergebene Nummer, also nicht geheim).
- Alle Mobs, die diesen Spieler schlagen, bekommen dasselbe Symbol. Wechselt der Mob das Ziel, wechselt auch das Symbol.
- Wenn der Spieler keine Aggro mehr hat, wird das Symbol nach ein paar Sekunden wieder frei.
- Wo die Symbole angezeigt werden:
  - TWF-Liste
  - über der Gegner-Nameplate
  - an Blizzards Gruppen- bzw. Raidfenster (eigener Frame, der dort angehängt wird)
- **Keine echten Raid-Marker** (`SetRaidTarget`): Die überschreiben die Marker des Tanks, brauchen Leiter-Rechte und springen ständig um.

### Idee E. Aggro-Halter in der Liste
- Klassen- oder Rollensymbol des Spielers mit Aggro vor dem Gegnernamen; Name im Tooltip; bei eigener Aggro „DU“.
- Option: Klasse / Rolle / aus.

### Gemeinsame Voraussetzung: Wen schlägt der Mob?
- Weg 1: `UnitDetailedThreatSituation(gruppenmitglied, mob)` für jedes Gruppenmitglied. Ist `isTanking` wahr, hat dieses Mitglied die Aggro. Klasse und Name stammen vom Gruppen-Token, sind also nicht geheim. Im Raid drosseln.
- Weg 2 (Fallback): `mobtarget` (z. B. `nameplate3target`), wahrscheinlich eher geheim.

## Weitere Dokumente
Alle Machbarkeitstests stehen vollständig in `TESTS-MACHBARKEIT.md` (T1–T11).
`TESTS-L-AGGROZIEL.md` (Aggro-Ziel), `PATCHNOTES.html`, `CURSEFORGE-BESCHREIBUNG.html`, `prototyp/TWFRennbahnTest/` (Design-Referenz der Leisten, AC).
