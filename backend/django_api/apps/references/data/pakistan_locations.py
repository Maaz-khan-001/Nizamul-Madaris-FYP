"""References pakistan locations."""

from __future__ import annotations


_PUNJAB = [
    "Attock", "Bahawalnagar", "Bahawalpur", "Bhakkar", "Chakwal", "Chiniot",
    "Dera Ghazi Khan", "Faisalabad", "Gujranwala", "Gujrat", "Hafizabad",
    "Jhang", "Jhelum", "Kasur", "Khanewal", "Khushab", "Lahore", "Layyah",
    "Lodhran", "Mandi Bahauddin", "Mianwali", "Multan", "Muzaffargarh",
    "Narowal", "Nankana Sahib", "Okara", "Pakpattan", "Rahim Yar Khan",
    "Rajanpur", "Rawalpindi", "Sahiwal", "Sargodha", "Sheikhupura", "Sialkot",
    "Toba Tek Singh", "Vehari",
]

_SINDH = [
    "Badin", "Dadu", "Ghotki", "Hyderabad", "Jacobabad", "Jamshoro",
    "Kashmore", "Khairpur", "Larkana", "Matiari", "Mirpur Khas",
    "Naushahro Feroze", "Qambar Shahdadkot", "Sanghar", "Shaheed Benazirabad",
    "Shikarpur", "Sujawal", "Sukkur", "Tando Allahyar", "Tando Muhammad Khan",
    "Tharparkar", "Thatta", "Umerkot",
]

_SINDH_KARACHI_DISTRICTS = [
    "Karachi Central", "Karachi East", "Karachi South", "Karachi West",
    "Keamari", "Korangi", "Malir",
]

_KPK = [
    "Abbottabad", "Bajaur", "Bannu", "Battagram", "Buner", "Charsadda",
    "Chitral Lower", "Chitral Upper", "Dera Ismail Khan", "Hangu", "Haripur",
    "Karak", "Khyber", "Kohat", "Kohistan Lower", "Kohistan Upper",
    "Kolai-Palas", "Kurram", "Lakki Marwat", "Lower Dir", "Malakand",
    "Mansehra", "Mardan", "Mohmand", "North Waziristan", "Nowshera", "Orakzai",
    "Peshawar", "Shangla", "South Waziristan", "Swabi", "Swat", "Tank",
    "Torghar", "Upper Dir",
]

_BALOCHISTAN = [
    "Awaran", "Barkhan", "Chagai", "Chaman", "Dera Bugti", "Duki", "Gwadar",
    "Harnai", "Hub", "Jafarabad", "Jhal Magsi", "Kachhi", "Kalat", "Kech",
    "Kharan", "Kohlu", "Khuzdar", "Lasbela", "Loralai", "Mastung", "Musakhel",
    "Nasirabad", "Nushki", "Panjgur", "Pishin", "Quetta", "Qila Abdullah",
    "Qila Saifullah", "Sherani", "Sibi", "Sohbatpur", "Surab", "Washuk",
    "Zhob", "Ziarat",
]

_GB = [
    "Astore", "Diamer", "Ghanche", "Ghizer", "Gilgit", "Hunza", "Nagar",
    "Shigar", "Skardu",
]

_AJK = [
    "Bagh", "Bhimber", "Hattian Bala", "Haveli", "Kotli", "Mirpur",
    "Muzaffarabad", "Neelum", "Poonch", "Sudhanoti",
]

_ICT = ["Islamabad"]

_EXTRA_CITIES = [
    ("KPK", "Swat", "Bar Swat"),
    ("Punjab", "Lahore", "Model Town"),
    ("Punjab", "Lahore", "Cantt"),
    ("Punjab", "Rawalpindi", "Murree"),
    ("Punjab", "Rawalpindi", "Taxila"),
    ("Punjab", "Faisalabad", "Jaranwala"),
    ("Sindh", "Hyderabad", "Latifabad"),
    ("Sindh", "Hyderabad", "Qasimabad"),
]


def iter_pakistan_locations() -> list[tuple[str, str, str, str]]:
    rows: list[tuple[str, str, str, str]] = []

    def add_province(province: str, districts: list[str]) -> None:
        for district in districts:
            rows.append(("PK", province, district, district))

    add_province("Punjab", _PUNJAB)
    add_province("Sindh", _SINDH)
    for district in _SINDH_KARACHI_DISTRICTS:
        rows.append(("PK", "Sindh", district, "Karachi"))
    add_province("KPK", _KPK)
    add_province("Balochistan", _BALOCHISTAN)
    add_province("Gilgit-Baltistan", _GB)
    add_province("Azad Jammu and Kashmir", _AJK)
    add_province("Islamabad Capital Territory", _ICT)

    for province, district, city in _EXTRA_CITIES:
        rows.append(("PK", province, district, city))

    return rows

PAKISTAN_LOCATIONS = iter_pakistan_locations()
