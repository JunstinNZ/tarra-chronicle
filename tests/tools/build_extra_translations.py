"""Build reviewed, versioned locale data without contacting external translators."""
import ast
import csv
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "docs/localization"
sources = json.loads((DATA / "source_keys_20261021.json").read_text(encoding="utf-8-sig"))
current = [ast.literal_eval(line[6:]) for line in (ROOT / "assets/localization/ko.po").read_text(encoding="utf-8-sig").splitlines() if line.startswith("msgid ")][1:]
assert current == sources, "Source keys changed: review the indexed translation table before building."
rows = list(csv.DictReader((DATA / "extra_languages_20261021.tsv").open(encoding="utf-8"), delimiter="\t"))
assert len(rows) == len(sources), (len(rows), len(sources))
assert [int(row["index"]) for row in rows] == list(range(len(sources)))
tokens = re.compile(r"%%|%(?:\d+)?(?:\.\d+)?[sdif]")
for locale in ["zh_TW", "es", "pt_BR"]:
    output = ['# Tarra Chronicle. English lookup keys remain unchanged.', 'msgid ""', 'msgstr ""', f'"Language: {locale}\\n"', '"Content-Type: text/plain; charset=UTF-8\\n"', '"Content-Transfer-Encoding: 8bit\\n"', '']
    for index, source in enumerate(sources):
        value = rows[index][locale].replace("\\n", "\n")
        assert value.strip(), (index, locale, "empty translation")
        assert tokens.findall(source) == tokens.findall(value), (index, locale, tokens.findall(source), tokens.findall(value))
        leading = re.match(r"^\s*", source).group()
        trailing = re.search(r"\s*$", source).group()
        value = leading + value.strip() + trailing
        output += ['msgid ' + json.dumps(source, ensure_ascii=False), 'msgstr ' + json.dumps(value, ensure_ascii=False), '']
    (ROOT / f"assets/localization/{locale}.po").write_text("\n".join(output), encoding="utf-8")
    print(f"{locale}: {len(sources)} nonempty translations, all format tokens preserved")
