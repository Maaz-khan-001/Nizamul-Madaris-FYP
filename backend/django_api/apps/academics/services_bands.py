"""Grade band services."""
from __future__ import annotations

from decimal import Decimal


BAND_STEP = Decimal("0.01")


MADRASA_DEFAULT_BANDS = [
    ("mumtaz", "Mumtaz", "ممتاز", "85.00", "100.00", "4.00", True),
    ("jayyid_jiddan", "Jayyid Jiddan", "جید جداً", "70.00", "84.99", "3.50", True),
    ("jayyid", "Jayyid", "جید", "60.00", "69.99", "3.00", True),
    ("maqbool", "Maqbool", "مقبول", "50.00", "59.99", "2.00", True),
    ("rasib", "Rasib (fail)", "راسب", "0.00", "49.99", "0.00", False),
]
SCHOOL_DEFAULT_BANDS = [
    ("A", "A (Distinction)", "اے", "80.00", "100.00", "4.00", True),
    ("B", "B (Good)", "بی", "65.00", "79.99", "3.00", True),
    ("C", "C (Satisfactory)", "سی", "50.00", "64.99", "2.00", True),
    ("D", "D (Pass)", "ڈی", "40.00", "49.99", "1.00", True),
    ("F", "F (Fail)", "ایف", "0.00", "39.99", "0.00", False),
]
