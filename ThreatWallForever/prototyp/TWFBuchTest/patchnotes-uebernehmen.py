# Übernimmt die Patchnotes aus TWF (Locales/<Sprache>.lua, Config.lua C.NEWS.VERSIONS)
# in die Sprachdateien des Buch-Tests. Der Block zwischen den AUTO-Markern wird jedes Mal
# komplett neu geschrieben, also nie von Hand darin ändern.
# Aufruf: python patchnotes-uebernehmen.py
import os, re

HERE = os.path.dirname(os.path.abspath(__file__))
TWF = os.path.normpath(os.path.join(HERE, '..', '..'))
START, END = '    -- AUTO-PATCHNOTES-START (patchnotes-uebernehmen.py)\n', '    -- AUTO-PATCHNOTES-END\n'
KEY = re.compile(r'^L\["(NEWS_(?:\d+(?:_\d+)*_(?:NOTE|NEW|CHANGED|FIXED)|VERSION|SEC_[A-Z]+))"\] = (".*")\s*$')

config = open(os.path.join(TWF, 'Config.lua'), encoding='utf-8').read()
versions = re.search(r"VERSIONS = \{([^}]*)\}", config.split('C.NEWS = {', 1)[1]).group(1)
versions = ','.join(re.findall(r"'([^']+)'", versions))

for lang in ('deDE', 'enUS', 'esES', 'frFR'):
    lines = []
    for line in open(os.path.join(TWF, 'Locales', lang + '.lua'), encoding='utf-8'):
        m = KEY.match(line.rstrip('\n'))
        if m:
            lines.append('    %s = %s,\n' % (m.group(1), m.group(2)))
    if lang == 'enUS':
        lines.insert(0, '    NEWS_VERSIONS = "%s",\n' % versions)
    block = START + ''.join(lines) + END
    path = os.path.join(HERE, 'Locales', lang + '.lua')
    s = open(path, encoding='utf-8').read()
    if START in s:
        s = s[:s.index(START)] + block + s[s.index(END) + len(END):]
    else:
        i = s.rstrip().rfind('}')
        s = s[:i] + block + s[i:]
    open(path, 'w', encoding='utf-8', newline='\n').write(s)
    print(lang, len(lines), 'Einträge')
