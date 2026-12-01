EN_TO_UR_MAP = {
    "hazrat": "حضرت",
    "allama": "علامہ",
    "maulana": "مولانا",
    "mufti": "مفتی",
    "hafiz": "حافظ",
    "qari": "قاری",
    "sheikh": "شیخ",
    "shaikh": "شیخ",
}

UR_TO_EN_MAP = {}
for en, ur in EN_TO_UR_MAP.items():
    if ur not in UR_TO_EN_MAP:
        UR_TO_EN_MAP[ur] = " ".join(w.capitalize() for w in en.split())

EN_DIGRAPHS = [
    ("sh", "ش"),
    ("kh", "خ"),
    ("gh", "غ"),
    ("ch", "چ"),
    ("th", "ت"),
    ("ph", "ف"),
    ("zh", "ژ"),
    ("aa", "ا"),
    ("ee", "ی"),
    ("oo", "و"),
    ("ai", "ے"),
    ("ei", "ی"),
]

EN_CHARS = {
    "a": "ا", "b": "ب", "c": "ک", "d": "د", "e": "ے",
    "f": "ف", "g": "گ", "h": "ہ", "i": "ی", "j": "ج",
    "k": "ک", "l": "ل", "m": "م", "n": "ن", "o": "و",
    "p": "پ", "q": "ق", "r": "ر", "s": "س", "t": "ٹ",
    "u": "و", "v": "و", "w": "و", "x": "کس", "y": "ی",
    "z": "ز",
}

UR_CHARS = {
    "ا": "a", "آ": "a", "ب": "b", "پ": "p", "ت": "t", "ٹ": "t",
    "ث": "s", "ج": "j", "چ": "ch", "ح": "h", "خ": "kh", "د": "d",
    "ڈ": "d", "ذ": "z", "ر": "r", "ڑ": "r", "ز": "z", "ژ": "zh",
    "س": "s", "ش": "sh", "ص": "s", "ض": "z", "ط": "t", "ظ": "z",
    "ع": "a", "غ": "gh", "ف": "f", "ق": "q", "ک": "k", "ك": "k",
    "گ": "g", "ل": "l", "م": "m", "ن": "n", "ں": "n", "و": "w",
    "ؤ": "o", "ہ": "h", "ھ": "h", "ء": "", "ی": "y", "ي": "y",
    "ے": "e", "ئ": "y", "ۃ": "h", "ة": "h",
}


def transliterate_to_urdu(text: str) -> str:
    return ""


def transliterate_to_english(text: str) -> str:
    return ""
