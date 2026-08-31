#!/usr/bin/env python3
"""Normalise the three raw Bible sources in assets/bibles/ into one SQLite file.

Sources (all complete 66-book Protestant canon, same order):
  * NIV_en.SQLite3.gz          - gzipped MyBible SQLite (book_number 10..730)
  * NKV.js                     - `exports.NKV = { "NKV": { "Genesis": { "Chapter 1": { "verse 1": ".." }}}}`
                                 (text is actually KJV wording -> public domain)
  * swahili-bible-edition.json - { "BIBLEBOOK": [ { book_number, book_name, CHAPTER:[..] } ] }

Output: assets/bibles/bibles.db
  translations(code TEXT PK, name TEXT, language TEXT, license_note TEXT)
  books(idx INT PK, name_en TEXT, name_sw TEXT, testament TEXT, chapters INT)
  verses(translation TEXT, book INT, chapter INT, verse INT, text TEXT,
         PRIMARY KEY(translation, book, chapter, verse))

Run from the repo root:  python tool/build_bible_db.py
"""
import gzip
import io
import json
import os
import re
import sqlite3
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRC = os.path.join(HERE, "bible_sources")   # raw inputs, not shipped
BIBLES = os.path.join(ROOT, "assets", "bibles")
OUT = os.path.join(BIBLES, "bibles.db")

# Canonical 66 books: (idx, english, swahili). Swahili names taken from the SUV source.
BOOKS = [
    (1, "Genesis", "Mwanzo"), (2, "Exodus", "Kutoka"),
    (3, "Leviticus", "Mambo ya Walawi"), (4, "Numbers", "Hesabu"),
    (5, "Deuteronomy", "Kumbukumbu la Torati"), (6, "Joshua", "Yoshua"),
    (7, "Judges", "Waamuzi"), (8, "Ruth", "Ruthu"),
    (9, "1 Samuel", "1 Samueli"), (10, "2 Samuel", "2 Samueli"),
    (11, "1 Kings", "1 Wafalme"), (12, "2 Kings", "2 Wafalme"),
    (13, "1 Chronicles", "1 Mambo ya Nyakati"), (14, "2 Chronicles", "2 Mambo ya Nyakati"),
    (15, "Ezra", "Ezra"), (16, "Nehemiah", "Nehemia"), (17, "Esther", "Esta"),
    (18, "Job", "Ayubu"), (19, "Psalms", "Zaburi"), (20, "Proverbs", "Mithali"),
    (21, "Ecclesiastes", "Mhubiri"), (22, "Song of Songs", "Wimbo Ulio Bora"),
    (23, "Isaiah", "Isaya"), (24, "Jeremiah", "Yeremia"), (25, "Lamentations", "Maombolezo"),
    (26, "Ezekiel", "Ezekieli"), (27, "Daniel", "Danieli"), (28, "Hosea", "Hosea"),
    (29, "Joel", "Yoeli"), (30, "Amos", "Amosi"), (31, "Obadiah", "Obadia"),
    (32, "Jonah", "Yona"), (33, "Micah", "Mika"), (34, "Nahum", "Nahumu"),
    (35, "Habakkuk", "Habakuki"), (36, "Zephaniah", "Sefania"), (37, "Haggai", "Hagai"),
    (38, "Zechariah", "Zekaria"), (39, "Malachi", "Malaki"),
    (40, "Matthew", "Mathayo"), (41, "Mark", "Marko"), (42, "Luke", "Luka"),
    (43, "John", "Yohana"), (44, "Acts", "Matendo ya Mitume"), (45, "Romans", "Warumi"),
    (46, "1 Corinthians", "1 Wakorintho"), (47, "2 Corinthians", "2 Wakorintho"),
    (48, "Galatians", "Wagalatia"), (49, "Ephesians", "Waefeso"),
    (50, "Philippians", "Wafilipi"), (51, "Colossians", "Wakolosai"),
    (52, "1 Thessalonians", "1 Wathesalonike"), (53, "2 Thessalonians", "2 Wathesalonike"),
    (54, "1 Timothy", "1 Timotheo"), (55, "2 Timothy", "2 Timotheo"),
    (56, "Titus", "Tito"), (57, "Philemon", "Filemoni"), (58, "Hebrews", "Waebrania"),
    (59, "James", "Yakobo"), (60, "1 Peter", "1 Petro"), (61, "2 Peter", "2 Petro"),
    (62, "1 John", "1 Yohana"), (63, "2 John", "2 Yohana"), (64, "3 John", "3 Yohana"),
    (65, "Jude", "Yuda"), (66, "Revelation", "Ufunuo wa Yohana"),
]

TAG_RE = re.compile(r"<[^>]+>")
WS_RE = re.compile(r"\s+")


def clean(text: str) -> str:
    text = TAG_RE.sub(" ", text or "")
    text = text.replace("¶", " ")  # pilcrow
    return WS_RE.sub(" ", text).strip()


def load_niv():
    """-> dict[(book_idx, chapter, verse)] = text"""
    path = os.path.join(SRC, "NIV_en.SQLite3.gz")
    with gzip.open(path, "rb") as fh:
        raw = fh.read()
    tmp = os.path.join(HERE, "_niv_tmp.sqlite")
    with open(tmp, "wb") as fh:
        fh.write(raw)
    try:
        con = sqlite3.connect(tmp)
        cur = con.cursor()
        cur.execute("SELECT book_number FROM books ORDER BY sorting_order")
        ordered = [r[0] for r in cur.fetchall()]
        assert len(ordered) == 66, f"NIV has {len(ordered)} books"
        num_to_idx = {num: i + 1 for i, num in enumerate(ordered)}
        out = {}
        cur.execute("SELECT book_number, chapter, verse, text FROM verses")
        for bn, ch, vs, txt in cur.fetchall():
            idx = num_to_idx.get(bn)
            if idx is None:
                continue
            out[(idx, int(ch), int(vs))] = clean(txt)
        con.close()
        return out
    finally:
        os.remove(tmp)


def load_nkv():
    path = os.path.join(SRC, "NKV.js")
    txt = open(path, encoding="utf-8", errors="replace").read()
    txt = txt.split("=", 1)[1].strip()
    if txt.endswith(";"):
        txt = txt[:-1]
    data = json.loads(txt)["NKV"]
    names = list(data.keys())
    assert len(names) == 66, f"NKV has {len(names)} books"
    out = {}
    for i, name in enumerate(names):
        idx = i + 1
        for ch_key, verses in data[name].items():
            ch = int(re.sub(r"\D", "", ch_key))
            for v_key, v_txt in verses.items():
                vs = int(re.sub(r"\D", "", v_key))
                out[(idx, ch, vs)] = clean(v_txt)
    return out


def _as_list(value):
    """XML->JSON converters collapse single-element arrays to objects."""
    if value is None:
        return []
    return value if isinstance(value, list) else [value]


def load_swahili():
    path = os.path.join(SRC, "swahili-bible-edition.json")
    data = json.load(open(path, encoding="utf-8"))["BIBLEBOOK"]
    assert len(data) == 66, f"Swahili has {len(data)} books"
    out = {}
    for book in data:
        idx = int(book["book_number"])
        for chap in _as_list(book["CHAPTER"]):
            ch = int(chap["chapter_number"])
            for verse in _as_list(chap["VERSES"]):
                vs = int(verse["verse_number"])
                out[(idx, ch, vs)] = clean(verse["verse_text"])
    return out


TRANSLATIONS = [
    ("NIV", "New International Version", "en",
     "The Holy Bible, New International Version (R) NIV (R) Copyright (c) 1973, 1978, 1984, 2011 by Biblica, Inc. Used by permission. All rights reserved worldwide."),
    ("SWA", "Swahili Union Version", "sw",
     "Swahili Union Version (Biblia Habari Njema). Text from the Bible Societies; used for non-commercial church use."),
    ("NKV", "New King Version (KJV text)", "en",
     "Text follows the King James Version wording, which is in the public domain."),
]

LOADERS = {"NIV": load_niv, "SWA": load_swahili, "NKV": load_nkv}


def main():
    if os.path.exists(OUT):
        os.remove(OUT)
    con = sqlite3.connect(OUT)
    cur = con.cursor()
    cur.executescript(
        """
        CREATE TABLE translations (code TEXT PRIMARY KEY, name TEXT, language TEXT, license_note TEXT);
        CREATE TABLE books (idx INTEGER PRIMARY KEY, name_en TEXT, name_sw TEXT, testament TEXT, chapters INTEGER);
        CREATE TABLE verses (translation TEXT, book INTEGER, chapter INTEGER, verse INTEGER, text TEXT,
            PRIMARY KEY (translation, book, chapter, verse));
        """
    )
    cur.executemany("INSERT INTO translations VALUES (?,?,?,?)", TRANSLATIONS)

    all_data = {}
    chapters_by_book = {i: 0 for i, *_ in BOOKS}
    for code, loader in LOADERS.items():
        print(f"loading {code} ...", flush=True)
        data = loader()
        all_data[code] = data
        for (bk, ch, _vs) in data:
            if ch > chapters_by_book[bk]:
                chapters_by_book[bk] = ch
        print(f"  {code}: {len(data)} verses", flush=True)

    for idx, en, sw in BOOKS:
        testament = "OT" if idx <= 39 else "NT"
        cur.execute(
            "INSERT INTO books VALUES (?,?,?,?,?)",
            (idx, en, sw, testament, chapters_by_book[idx]),
        )

    for code, data in all_data.items():
        rows = [(code, bk, ch, vs, txt) for (bk, ch, vs), txt in data.items() if txt]
        cur.executemany("INSERT INTO verses VALUES (?,?,?,?,?)", rows)
        print(f"  inserted {len(rows)} rows for {code}", flush=True)

    cur.executescript(
        "CREATE INDEX idx_verses_lookup ON verses (translation, book, chapter);"
        "CREATE INDEX idx_verses_search ON verses (translation, book);"
    )
    con.commit()

    # sanity
    for code in LOADERS:
        cur.execute("SELECT count(*) FROM verses WHERE translation=?", (code,))
        n = cur.fetchone()[0]
        cur.execute(
            "SELECT text FROM verses WHERE translation=? AND book=1 AND chapter=1 AND verse=1",
            (code,),
        )
        row = cur.fetchone()
        print(f"{code}: {n} verses; Gen 1:1 = {row[0][:70] if row else 'MISSING'!r}")
    con.execute("VACUUM")
    con.close()
    print(f"\nwrote {OUT} ({os.path.getsize(OUT)/1e6:.1f} MB)")

    credits = os.path.join(BIBLES, "CREDITS.md")
    with open(credits, "w", encoding="utf-8") as fh:
        fh.write("# Bible text credits\n\n")
        for code, name, lang, note in TRANSLATIONS:
            fh.write(f"## {code} - {name} ({lang})\n\n{note}\n\n")
        fh.write(
            "The NIV and Swahili Union Version texts are under copyright by their "
            "respective publishers (Biblica; the Bible Societies). They are bundled "
            "here for the church's own devotional use. Obtain written permission "
            "before distributing this app publicly, or replace those tables with a "
            "licensed or public-domain text.\n"
        )
    print(f"wrote {credits}")


if __name__ == "__main__":
    sys.exit(main())
