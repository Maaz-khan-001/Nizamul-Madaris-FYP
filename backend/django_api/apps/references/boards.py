from __future__ import annotations


RECOGNIZED_MADRASA_BOARDS: tuple[tuple[str, str], ...] = (
    ("darul_uloom_karachi", "Darul Uloom, Karachi"),
    ("darul_uloom_mohammadia_ghousia", "Darul Uloom Mohammadia Ghousia, Sargodha"),
    ("jamia_ashrafia", "Jamia Ashrafia, Lahore"),
    ("jamia_islamia_minhaj_ul_quran", "Jamia Islamia Minhaj-ul-Quran, Lahore"),
    ("jamia_taleemat_e_islamia", "Jamia Taleemat-e-Islamia, Faisalabad"),
    ("rabita_tul_madaris", "Rabita-tul-Madaris-e-Islamia Pakistan"),
    ("tanzeem_ul_madaris", "Tanzeem-ul-Madaris (Ahl-e-Sunnat) Pakistan"),
    ("wafaq_ul_madaris_al_arabia", "Wafaq-ul-Madaris Al-Arabia Pakistan"),
    ("wafaq_ul_madaris_al_salfia", "Wafaq-ul-Madaris Al-Salfia Pakistan"),
    ("board_of_islamic_education", "Board of Islamic Education"),
    ("darul_uloom_jamia_naeemia", "Darul Uloom Jamia Naeemia, Lahore"),
    ("ittehadul_madaris_al_arabia", "Ittehadul Madaris Al-Arabia Pakistan"),
    ("ittehad_madaris_al_islamia", "Ittehad Madaris Al-Islamia Pakistan"),
    ("jamia_tur_rashid", "Jamia Tur Rashid, Karachi"),
    ("jamia_tu_darasat_al_islamia", "Jamia Tu Darasat Al-Islamia, Karachi"),
    ("jamia_al_madina", "Jamia Al-Madina, Karachi"),
    ("kanz_ul_madaris", "Kanz-ul-Madaris"),
    ("majma_ul_madaris_kitab_wal_hikmat", "Majma-ul-Madaris Taleem-ul-Kitab Wal-Hikmat"),
    ("majma_ul_uloom_al_islamia", "Majma-ul-Uloom Al-Islamia"),
    ("nizam_ul_madaris", "Nizam-ul-Madaris Pakistan"),
    ("wafaq_ul_madaris_al_rizvia", "Wafaq-ul-Madaris Al-Islamia Al-Rizvia Pakistan"),
    ("wahdat_ul_madaris", "Wahdat-ul-Madaris Al-Islamia Pakistan"),
    ("wafaq_ul_madaris_wal_jamiaat", "Wafaq-ul-Madaris Wal-Jamiaat Al-Deeniya Al-Pakistania"),
)


def board_reference_rows() -> list[dict[str, str]]:

    return [
        {"id": code, "code": code, "name": name, "name_ur": ""}
        for code, name in RECOGNIZED_MADRASA_BOARDS
    ]


def canonical_board_name(value: str | None) -> str | None:
    return None
