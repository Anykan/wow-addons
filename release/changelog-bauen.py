"""Baut den kompletten Changelog für CurseForge: je Version ein Block (neueste oben), darin alle
Sprachen EN/DE/ES/FR – also 0.9 alle Sprachen, dann 0.8 alle Sprachen usw. (Nutzer 2026-12-14).

Quelle sind dieselben Texte wie im Neuigkeiten-Fenster im Spiel (Locales/*.lua:
NEWS_<Version>_NEW|CHANGED|FIXED, Punkte "Stichwort – Erklärung", Zeilen mit \\n getrennt)
und die Versionsliste C.NEWS.VERSIONS in Config.lua. Spiel und CurseForge sind so immer gleich.

Aufruf (im Repo-Ordner):  python release/changelog-bauen.py [Addon-Ordner]
Ergebnis: release/<Addon>-CHANGELOG.html  → bei CurseForge komplett als Changelog einsetzen.
"""
import os
import re
import sys

addon = sys.argv[1] if len(sys.argv) > 1 else 'ThreatWallForever'
NAME = 'Threat Wall Forever'
# Veröffentlichungsdatum je Version (für die Überschrift)
DATES = {'0.1': '13.10.2026', '0.2': '17.10.2026', '0.3': '17.10.2026', '0.4': '18.10.2026',
         '0.5': '19.10.2026', '0.5.1': '19.10.2026',
         '0.5.2': '05.11.2026', '0.6': '06.11.2026', '0.7': '08.11.2026',
         '0.8': '20.11.2026', '0.9': '14.12.2026', '1.0': '01.01.2027', '1.0.1': '01.01.2027'}
LANGS = [('enUS', '🇬🇧', 'English', 'en'), ('deDE', '🇩🇪', 'Deutsch', 'de'),
         ('esES', '🇪🇸', 'Español', 'es'), ('frFR', '🇫🇷', 'Français', 'fr')]
SECTIONS = [('NEW', '#5fd35f', '✨'), ('CHANGED', '#6cb6ff', '🔧'), ('FIXED', '#f0a040', '🐞')]
GOLD = '#f0c040'
DASH = ' – '

cfg = open(os.path.join(addon, 'Config.lua'), encoding='utf-8').read()
versions = re.findall(r"'([\d.]+)'", re.search(r'VERSIONS = \{([^}]*)\}', cfg).group(1))


def texts(code):
    t = open(os.path.join(addon, 'Locales', code + '.lua'), encoding='utf-8').read()
    return {k: v for k, v in re.findall(r'^L\["(\w+)"\] = "(.*)"$', t, re.M)}


def esc(s):
    return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')


# Aufbau (Nutzer 2026-12-14): je Version ein Block, darin alle Sprachen – neueste Version oben
out = [f'<h1 style="text-align:center;"><span style="color:{GOLD};">🛡️ {NAME} – Changelog</span></h1>',
       '<p style="text-align:center;"><span style="color:#5fd35f;">█████</span> <span style="color:#f0c040;">█████</span> '
       '<span style="color:#e8503f;">█████</span> <span style="color:#b07a3c;">█████</span> <span style="color:#5a9bff;">█████</span></p>']
en = texts('enUS')
locs = {code: texts(code) for code, _, _, _ in LANGS}
for v in versions:
    key = 'NEWS_' + v.replace('.', '_')
    date = DATES.get(v)
    out.append('<hr>')
    out.append(f'<h2 style="text-align:center;"><span style="color:{GOLD};">🛡️ {NAME} {v}</span>'
               + (f' <span style="color:#8a94a6;font-size:13px;">({date})</span>' if date else '') + '</h2>')
    for code, flag, lang, anchor in LANGS:
        L = locs[code]
        get = lambda k: L.get(k) or en.get(k)
        out.append(f'<h3><span style="color:{GOLD};">{flag} {lang}</span></h3>')
        note = get(f'{key}_NOTE')
        if note:  # z. B. "Spiel neu starten", wie im Neuigkeiten-Fenster
            out.append(f'<p><strong><span style="color:#ff7333;">⚠️ {esc(note)}</span></strong></p>')
        intro = get(f'{key}_INTRO')
        if intro:  # allgemeiner Text vor den Abschnitten
            out.append(f'<p>{esc(intro)}</p>')
        for sec, color, icon in SECTIONS:
            body = get(f'{key}_{sec}')
            if not body:
                continue
            out.append(f'<p><strong><span style="color:{color};">{icon} {esc(get("NEWS_SEC_" + sec))}</span></strong></p>')
            out.append('<ul>')
            for item in body.split('\\n'):
                # Stichwort fett, Erklärung normal – ohne feste Textfarbe, damit es auf hellem und
                # dunklem CurseForge-Hintergrund lesbar bleibt
                if DASH in item:
                    a, b = item.split(DASH, 1)
                    out.append(f'  <li><strong>{esc(a)}</strong>{DASH}{esc(b)}</li>')
                else:
                    out.append(f'  <li>{esc(item)}</li>')
            out.append('</ul>')

path = os.path.join('release', addon + '-CHANGELOG.html')
open(path, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
print(path, '–', len(versions), 'Versionen,', len(LANGS), 'Sprachen')
