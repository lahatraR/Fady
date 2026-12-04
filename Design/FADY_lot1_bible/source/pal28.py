"""FADY — palette pixel art : 12 couleurs maîtresses + 16 ajoutées (28)."""
CORE = [
    ("encre", "#2A1A14"), ("laterite", "#7A2E1E"), ("terre", "#B5462A"), ("ocre", "#E9A23B"),
    ("creme", "#F3E6C8"), ("riz", "#8FB548"), ("foret", "#2E6B46"), ("profond", "#143A2C"),
    ("eau", "#2F8A9A"), ("nuit", "#1C2440"), ("fady", "#C42D3F"), ("cendre", "#8E8A80"),
]
ADDED = [
    ("peau1", "#3E241A", "Peau 1 (très foncée) ; aussi cheveux bruns-noirs"),
    ("peau2", "#5E3826", "Peau 2 ; ombre de peau 3"),
    ("peau3", "#8B5A3C", "Peau 3 ; ombre de peau 4"),
    ("peau4", "#B07A52", "Peau 4 (claire)"),
    ("blanc", "#F4F0E6", "Chemises, lamba blanc, murs chaulés"),
    ("gris", "#CFC8BA", "Cheveux blancs, béton, tarmac ; ombre du blanc"),
    ("tole", "#4F5F70", "Tôle, vitres, vestes sombres, pluie"),
    ("ciel", "#9DB8C6", "Ciel, hublot, reflets, écrans"),
    ("paille", "#C9A35E", "Chaume, sobika, chapeaux de paille"),
    ("bois", "#6B4226", "Charrettes, poteaux, meubles, cannes"),
    ("jean", "#2B3A66", "Jeans, uniformes, bâches"),
    ("taxi", "#D8C49A", "Vieux taxis beiges, ombre du crème"),
    ("jaune", "#E8C84A", "Bidons jaunes, parasols, lumières"),
    ("magenta", "#B03A6E", "Lambahoany, foulards, friperie"),
    ("jacaranda", "#7E5AA8", "Jacarandas, quelques tissus"),
    ("eucalyptus", "#7A9A86", "Eucalyptus, végétation sèche"),
]
P = {k: v for k, v in CORE}
P.update({k: v for k, v, _ in ADDED})

# ombre (lumière en haut à gauche) et lumière, toujours dans la palette
SHADE = {
    "peau4": "peau3", "peau3": "peau2", "peau2": "peau1", "peau1": "encre",
    "blanc": "gris", "gris": "cendre", "cendre": "tole", "tole": "nuit", "ciel": "tole",
    "creme": "taxi", "taxi": "paille", "paille": "bois", "jaune": "ocre", "ocre": "terre",
    "terre": "laterite", "laterite": "peau1", "fady": "laterite", "magenta": "laterite",
    "jacaranda": "nuit", "jean": "nuit", "nuit": "encre", "eau": "jean", "riz": "foret",
    "eucalyptus": "foret", "foret": "profond", "profond": "encre", "bois": "peau1", "encre": "encre",
}
LIGHT = {
    "peau1": "peau2", "peau2": "peau3", "peau3": "peau4", "peau4": "taxi",
    "gris": "blanc", "cendre": "gris", "tole": "cendre", "nuit": "jean", "jean": "tole",
    "taxi": "creme", "paille": "taxi", "bois": "paille", "ocre": "jaune", "terre": "ocre",
    "laterite": "terre", "fady": "magenta", "magenta": "fady", "jacaranda": "magenta",
    "eau": "ciel", "foret": "eucalyptus", "profond": "foret", "riz": "jaune", "eucalyptus": "riz",
    "blanc": "blanc", "creme": "blanc", "jaune": "creme", "ciel": "blanc", "encre": "peau1",
}


def hx(k):
    c = P[k].lstrip('#'); return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
