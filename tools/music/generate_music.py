"""Générateur de la musique et des bruitages signature de FADY.

Usage (depuis la racine du dépôt) :
    python tools/music/generate_music.py                    # écrit les .ogg dans game/audio/
    python tools/music/generate_music.py --report DOSSIER   # + un rapport (niveaux, spectrogrammes)
    python tools/music/generate_music.py --only tale        # un seul morceau : day, night, tale,
                                                            # sfx (bruitages), whistle (sifflements)
                                                            # ambience (ambiances et oiseaux)
                                                            # life (pas dans l'eau, voix)
                                                            # ou combat (coups, lambo)

Tout est composé et synthétisé ici, à partir de règles de théorie musicale et de graines
fixes : relancer le script redonne exactement la même musique. Aucune mélodie existante
n'est reprise. Les morceaux s'inspirent seulement d'AMBIANCES (instruments, tempo, couleur
des accords) : piano scintillant et rêveur la nuit, petite mélodie pincée et détendue le jour,
et pour le conte (l'histoire et l'écran titre), une corde pincée lente dans l'esprit de la valiha.

Musique adaptative (GDD, section 13 : « la même mélodie se déforme quand le tody monte ») :
chaque morceau du monde existe en 3 humeurs (paix, malaise, colère), de même durée et de même
structure. Le jeu les joue toutes ensemble et ne change que leur volume, en fondu.

Un son numérique n'est qu'un tableau de nombres entre -1 et 1 (44 100 par seconde) :
tout ce fichier fabrique et additionne de tels tableaux avec numpy.
"""
from __future__ import annotations

import argparse
from dataclasses import dataclass
from pathlib import Path

import numpy as np
import soundfile as sf
from scipy import signal

SAMPLE_RATE = 44100
REPO_ROOT = Path(__file__).resolve().parents[2]
MUSIC_DIR = REPO_ROOT / "game" / "audio" / "music"
SFX_DIR = REPO_ROOT / "game" / "audio" / "generated"
AMBIENCE_DIR = REPO_ROOT / "game" / "audio" / "ambience"

# --- Théorie musicale -------------------------------------------------------------------

## Écarts en demi-tons de chaque degré de la gamme, depuis la tonique.
MAJOR = (0, 2, 4, 5, 7, 9, 11)
## Mineur naturel : les 3e, 6e et 7e degrés sont abaissés. Même mélodie, couleurs sombres.
MINOR = (0, 2, 3, 5, 7, 8, 10)


def note_frequency(midi_note: float) -> float:
    """Fréquence (Hz) d'une note MIDI : 69 = La 440 Hz, +12 = une octave plus haut."""
    return 440.0 * 2.0 ** ((midi_note - 69.0) / 12.0)


def degree_to_midi(degree: int, tonic: int, scale: tuple[int, ...]) -> int:
    """Degré de gamme (0 = tonique, 7 = tonique à l'octave, -1 = sensible en dessous) -> note MIDI."""
    return tonic + 12 * (degree // 7) + scale[degree % 7]


def chord_degrees(chord: int) -> list[int]:
    """Les 3 notes d'un accord de la gamme : on empile des tierces (I = degrés 0, 2, 4)."""
    root = chord - 1
    return [root, root + 2, root + 4]


@dataclass(frozen=True)
class Note:
    """Une note de la partition, indépendante de la gamme : c'est ce qui permet de passer la
    MÊME mélodie de majeur en mineur pour l'humeur « colère »."""

    beat: float  # début, en temps
    length: float  # durée, en temps
    degree: int  # degré dans la gamme
    velocity: float = 1.0  # force (0..1)


@dataclass(frozen=True)
class Mood:
    """Une humeur du monde. Les mêmes notes, jouées autrement."""

    name: str
    minor: bool  # gamme mineure au lieu de majeure
    detune_cents: float  # désaccord aléatoire de chaque note (100 cents = 1 demi-ton)
    vibrato_cents: float  # ondulation de la hauteur : la mélodie « se déforme »
    cutoff_hz: float  # filtre passe-bas : plus c'est bas, plus le son est étouffé
    sparkle: float  # densité des scintillements (0..1)
    percussion: float  # volume de la percussion (0..1)
    drone: float  # volume du bourdon grave inquiétant (0..1)
    wind: float  # volume du vent (0..1)
    reverb_wet: float  # part de réverbération (l'espace autour du son)


MOODS = (
    Mood("peace", False, 0.0, 0.0, 15000.0, 1.0, 1.0, 0.0, 0.0, 0.28),
    Mood("unease", False, 12.0, 8.0, 3200.0, 0.5, 0.55, 0.35, 0.0, 0.34),
    Mood("anger", True, 30.0, 20.0, 1400.0, 0.15, 0.25, 0.7, 0.5, 0.42),
)

# --- Instruments (synthèse) -------------------------------------------------------------


def time_axis(duration: float) -> np.ndarray:
    return np.arange(int(round(duration * SAMPLE_RATE))) / SAMPLE_RATE


def voice_phase(freq: float, t: np.ndarray, vibrato_cents: float = 0.0, rate: float = 5.0) -> np.ndarray:
    """Phase d'une onde de fréquence freq, avec un vibrato éventuel (la hauteur ondule de
    ± vibrato_cents, rate fois par seconde). La phase est l'intégrale de la fréquence."""
    if vibrato_cents == 0.0:
        return 2.0 * np.pi * freq * t
    depth = 2.0 ** (vibrato_cents / 1200.0) - 1.0
    return 2.0 * np.pi * freq * (t + depth * (1.0 - np.cos(2.0 * np.pi * rate * t)) / (2.0 * np.pi * rate))


def pluck(freq: float, length_s: float, vibrato: float = 0.0) -> np.ndarray:
    """Corde pincée, dans l'esprit d'une valiha : les harmoniques aigus s'éteignent plus vite
    que la note fondamentale, ce qui donne ce « plink » qui s'adoucit."""
    t = time_axis(length_s + 1.4)
    phase = voice_phase(freq, t, vibrato)
    out = np.zeros_like(t)
    for k in range(1, 9):
        if k * freq > SAMPLE_RATE / 2.2:
            break
        out += (1.0 / k**1.5) * np.sin(k * phase) * np.exp(-t * (2.4 + 1.2 * k))
    return out * np.minimum(t / 0.004, 1.0)


def piano(freq: float, length_s: float, vibrato: float = 0.0) -> np.ndarray:
    """Piano par synthèse additive : chaque harmonique est un peu plus aigu que prévu
    (inharmonicité des cordes) et s'éteint plus vite ; deux cordes légèrement désaccordées
    par note donnent la chaleur. Quand la touche est relâchée, l'étouffoir coupe le son."""
    t = time_axis(length_s + 1.6)
    out = np.zeros_like(t)
    for k in range(1, 11):
        partial = k * freq * np.sqrt(1.0 + 0.0004 * k * k)
        if partial > SAMPLE_RATE / 2.2:
            break
        decay = (0.7 + 0.45 * k) * (freq / 261.6) ** 0.35
        for cents in (-0.7, 0.7):
            detuned = partial * 2.0 ** (cents / 1200.0)
            out += 0.5 * (1.0 / k**1.4) * np.sin(voice_phase(detuned, t, vibrato)) * np.exp(-decay * t)
    damper = np.where(t < length_s, 1.0, np.exp(-(t - length_s) * 7.0))
    return out * damper * np.minimum(t / 0.003, 1.0)


def flute(freq: float, length_s: float, vibrato: float = 0.0) -> np.ndarray:
    """Flûte douce, presque une ocarina : une onde quasi pure, une attaque lente, et un
    vibrato qui n'arrive qu'après le début de la note, comme chez un vrai flûtiste."""
    t = time_axis(length_s + 0.3)
    rate = 5.2
    swing = freq * (2.0 ** ((7.0 + vibrato) / 1200.0) - 1.0) / rate
    phase = 2.0 * np.pi * freq * t + np.minimum(t / 0.4, 1.0) * swing * np.sin(2.0 * np.pi * rate * t)
    tone = np.sin(phase) + 0.18 * np.sin(2.0 * phase) + 0.06 * np.sin(3.0 * phase)
    envelope = np.minimum(t / 0.06, 1.0) * np.where(t < length_s, 1.0, np.exp(-(t - length_s) * 14.0))
    return tone * envelope


def bell(freq: float, length_s: float = 2.2) -> np.ndarray:
    """Clochette (synthèse FM) : une onde en module une autre, ce qui crée les harmoniques
    métalliques d'une cloche. Elles s'éteignent vite, la note pure reste : un scintillement."""
    t = time_axis(length_s)
    index = 1.6 * np.exp(-t * 3.0)
    out = np.sin(2.0 * np.pi * freq * t + index * np.sin(2.0 * np.pi * freq * 3.5 * t)) * np.exp(-t * 2.6)
    out += 0.2 * np.sin(2.0 * np.pi * freq * 2.0 * t) * np.exp(-t * 4.0)
    return out * np.minimum(t / 0.002, 1.0)


def pad(freqs: list[float], length_s: float, attack: float = 0.9, release: float = 1.4) -> np.ndarray:
    """Nappe douce : chaque note est jouée 3 fois très légèrement désaccordée (effet chorus),
    avec une attaque lente. Elle remplit l'espace sans attirer l'attention."""
    t = time_axis(length_s + release)
    out = np.zeros_like(t)
    for freq in freqs:
        for cents in (-7.0, 0.0, 7.0):
            f = freq * 2.0 ** (cents / 1200.0)
            out += np.sin(2 * np.pi * f * t) + 0.15 * np.sin(4 * np.pi * f * t) + 0.05 * np.sin(6 * np.pi * f * t)
    envelope = np.minimum(t / attack, 1.0) * np.where(t < length_s, 1.0, np.exp(-(t - length_s) * 3.0 / release))
    return out * envelope / (3.0 * len(freqs))


def bass(freq: float, length_s: float) -> np.ndarray:
    """Basse ronde : une sinusoïde et un peu de son octave, qui décroissent doucement."""
    t = time_axis(length_s + 0.4)
    out = np.sin(2 * np.pi * freq * t) + 0.35 * np.sin(4 * np.pi * freq * t) * np.exp(-t * 3.0)
    envelope = np.minimum(t / 0.01, 1.0) * np.exp(-t * 1.1) * np.where(t < length_s, 1.0, np.exp(-(t - length_s) * 12.0))
    return out * envelope


def kick() -> np.ndarray:
    """Grosse caisse très douce : une sinusoïde dont la hauteur chute en un éclair."""
    t = time_axis(0.35)
    freq = 45.0 + 70.0 * np.exp(-t * 30.0)
    return np.sin(2.0 * np.pi * np.cumsum(freq) / SAMPLE_RATE) * np.exp(-t * 11.0)


def shaker(rng: np.random.Generator) -> np.ndarray:
    """Petit « tss » : du bruit dont on ne garde que les aigus, très bref."""
    t = time_axis(0.1)
    noise = np.diff(rng.standard_normal(len(t)), prepend=0.0)
    return 0.25 * noise * np.exp(-t * 50.0)


def periodic(value: float, loop_s: float) -> float:
    """Arrondit une fréquence pour qu'elle fasse un nombre ENTIER de cycles sur la boucle :
    un son continu (bourdon, vent) se raccorde alors sans clic quand la musique reboucle."""
    return max(1.0, round(value * loop_s)) / loop_s


def drone(tonic_freq: float, loop_s: float) -> np.ndarray:
    """Bourdon grave et instable : la tonique et son triton (l'intervalle le plus tendu),
    qui battent lentement. Périodique sur la boucle."""
    t = time_axis(loop_s)
    f1, f2 = periodic(tonic_freq, loop_s), periodic(tonic_freq * 1.4142, loop_s)
    lfo = 0.65 + 0.35 * np.sin(2.0 * np.pi * periodic(0.09, loop_s) * t)
    return lfo * (np.sin(2 * np.pi * f1 * t) + 0.5 * np.sin(2 * np.pi * f2 * t) + 0.4 * np.sin(np.pi * f1 * t))


def wind(rng: np.random.Generator, loop_s: float) -> np.ndarray:
    """Vent : du bruit filtré (on garde les graves et les médiums), fabriqué directement par
    son spectre (FFT inverse), donc naturellement périodique sur la boucle. Il souffle par vagues."""
    n = int(round(loop_s * SAMPLE_RATE))
    freqs = np.fft.rfftfreq(n, 1.0 / SAMPLE_RATE)
    spectrum = (rng.standard_normal(len(freqs)) + 1j * rng.standard_normal(len(freqs))) / np.sqrt(1.0 + (freqs / 400.0) ** 4)
    spectrum[0] = 0.0
    noise = np.fft.irfft(spectrum, n)
    noise /= np.max(np.abs(noise)) + 1e-9
    t = np.arange(n) / SAMPLE_RATE
    swells = 0.55 + 0.45 * np.sin(2.0 * np.pi * periodic(0.07, loop_s) * t) ** 2
    return noise * swells


# --- Composition ------------------------------------------------------------------------


@dataclass(frozen=True)
class Song:
    """Un morceau : sa tonalité, son tempo, sa grille d'accords (un accord par mesure)."""

    name: str
    tonic: int  # note MIDI de la tonique dans l'octave de la mélodie
    bpm: float
    progression: tuple[int, ...]  # degré de l'accord de chaque mesure (1 = I, 6 = vi...)
    seed: int
    beats_per_bar: int = 4
    reverb_s: float = 1.6  # durée de l'écho de la pièce imaginaire (voir reverb)

    @property
    def beat_s(self) -> float:
        return 60.0 / self.bpm

    @property
    def loop_s(self) -> float:
        return len(self.progression) * self.beats_per_bar * self.beat_s


## Le jour : Fa majeur, 96 battements par minute, des accords simples et lumineux (I vi IV V).
DAY = Song("day", tonic=65, bpm=96.0, seed=11, progression=(1, 6, 4, 5, 1, 3, 4, 5, 6, 4, 1, 5, 4, 5, 1, 1))
## La nuit : Mi bémol majeur, plus lent ; la grille commence par IV V iii vi, un enchaînement
## très employé dans la pop japonaise pour son côté nostalgique.
NIGHT = Song("night", tonic=63, bpm=72.0, seed=23, progression=(4, 5, 3, 6, 4, 5, 1, 1, 4, 5, 3, 6, 2, 5, 1, 1), reverb_s=2.6)
## Le conte (l'histoire et l'écran titre) : Ré majeur, lent comme une voix qui raconte. La grille
## part de vi (un accord mineur, doux-amer : le retour au village pour un deuil) et finit sur I
## (l'espoir). Un seul morceau, une seule humeur : le conte ne change pas avec le tody.
TALE = Song("tale", tonic=62, bpm=66.0, seed=37, progression=(6, 4, 1, 5, 6, 4, 5, 1, 4, 5, 3, 6, 2, 5, 1, 1), reverb_s=3.0)
## L'humeur unique du conte : claire, un peu de vent de forêt, beaucoup d'espace autour.
TALE_MOOD = Mood("tale", False, 0.0, 0.0, 11000.0, 0.8, 0.0, 0.0, 0.35, 0.34)

## Rythmes possibles pour une mesure de mélodie (durées en temps, total = 4).
DAY_RHYTHMS = ((1, 1, 1, 1), (0.5, 0.5, 1, 1, 1), (1, 0.5, 0.5, 2), (1.5, 0.5, 1, 1), (0.5, 0.5, 0.5, 0.5, 2), (2, 1, 1))
DAY_CADENCES = ((2, 2), (1, 1, 2), (3, 1))
NIGHT_RHYTHMS = ((2, 1, 1), (1, 1, 2), (1.5, 0.5, 1, 1), (1, 1, 1, 1), (3, 1), (1.5, 0.5, 2))
NIGHT_CADENCES = ((4,), (2, 2), (3, 1))
## Le conte respire : des notes longues, peu de notes rapides.
TALE_RHYTHMS = ((2, 1, 1), (1, 1, 2), (1.5, 0.5, 2), (3, 1), (2, 2), (1, 1, 1, 1))
TALE_CADENCES = ((4,), (3, 1))
## Le jour, les notes de passage restent dans la gamme pentatonique (sans 4e ni 7e degré) :
## c'est ce qui donne ce côté simple, joyeux et sans tension.
DAY_PASSING = {0, 1, 2, 4, 5}


## Tessiture de la mélodie, en degrés : de la tonique à la tierce de l'octave au-dessus.
LOWEST, HIGHEST = 0, 9


def chord_tones_near(target: float, chord: int) -> list[int]:
    """Les notes de l'accord (dans toutes les octaves de la tessiture), de la plus proche
    de target à la plus lointaine."""
    candidates = [d + 7 * octave for d in chord_degrees(chord) for octave in (-1, 0, 1, 2)]
    candidates = [d for d in candidates if LOWEST <= d <= HIGHEST]
    return sorted(candidates, key=lambda d: abs(d - target))


def nearest_chord_tone(degree: int, chord: int, rng: np.random.Generator) -> int:
    """La note de l'accord la plus proche, avec un peu de hasard."""
    candidates = chord_tones_near(degree, chord)
    return candidates[0] if rng.random() < 0.7 else candidates[1]


def arch(progress: float, start: float, peak: float, end: float) -> float:
    """Contour d'une phrase : elle monte doucement de start jusqu'à son sommet (aux 3/5),
    puis redescend vers la note de cadence. Presque tous les airs qu'on chantonne ont
    cette forme d'arche : sans elle, une mélodie tourne en rond autour des mêmes notes."""
    summit = 0.6
    if progress <= summit:
        return start + (peak - start) * np.sin(progress / summit * np.pi / 2.0)
    return peak + (end - peak) * (progress - summit) / (1.0 - summit)


def compose_phrase(song: Song, rng: np.random.Generator, first_bar: int, cadence: int, peak: int,
                   rhythms: tuple, cadences: tuple, passing: set[int] | None) -> list[Note]:
    """Une phrase de 4 mesures qui suit une arche (voir arch). Les temps forts tombent sur
    des notes de l'accord (ça sonne juste), les autres avancent par petits pas vers la note
    suivante (ça chante). La dernière note est la « cadence » : elle dit si la phrase est
    une question (dominante) ou une réponse (tonique)."""
    # 1. Le rythme : un motif tiré au sort par mesure, le dernier est un motif de fin.
    onsets: list[tuple[float, float]] = []  # (début dans la phrase, durée), en temps
    for bar in range(4):
        pool = cadences if bar == 3 else rhythms
        beat = 0.0
        for length in pool[rng.integers(len(pool))]:
            onsets.append((bar * song.beats_per_bar + beat, float(length)))
            beat += length
    # 2. Les hauteurs, en suivant l'arche.
    phrase_beats = 4.0 * song.beats_per_bar
    start = int(rng.choice([2, 4]))  # on commence sur la tierce ou la quinte : moins « posé »
    notes: list[Note] = []
    previous = start
    for index, (beat, length) in enumerate(onsets):
        chord = song.progression[first_bar + int(beat // song.beats_per_bar)]
        strong = beat % song.beats_per_bar in (0.0, 2.0)
        target = arch(beat / phrase_beats, start, peak, cadence)
        if index == len(onsets) - 1:
            degree = cadence
        elif strong:
            candidates = chord_tones_near(target, chord)
            degree = candidates[0]
            # Répéter la même note sur deux temps forts rend la ligne immobile.
            if degree == previous and rng.random() < 0.7:
                degree = candidates[1]
        else:
            following = arch(onsets[index + 1][0] / phrase_beats, start, peak, cadence)
            direction = int(np.sign(round(following - previous))) or int(rng.choice([-1, 1]))
            degree = previous + direction * (1 if rng.random() < 0.75 else 2)
            if passing is not None and degree % 7 not in passing:
                degree += direction
        degree = int(np.clip(degree, LOWEST, HIGHEST))
        notes.append(Note(first_bar * song.beats_per_bar + beat, length, degree, 1.0 if strong else 0.8))
        previous = degree
    return notes


def adapt(notes: list[Note], song: Song, bar_shift: int, rng: np.random.Generator) -> list[Note]:
    """Recopie une phrase plus loin dans le morceau (la répétition rend une mélodie
    mémorable) en ajustant ses temps forts aux nouveaux accords."""
    adapted = []
    for note in notes:
        beat = note.beat + bar_shift * song.beats_per_bar
        degree = note.degree
        if beat % song.beats_per_bar in (0.0, 2.0):
            chord = song.progression[int(beat // song.beats_per_bar)]
            if degree % 7 not in [d % 7 for d in chord_degrees(chord)]:
                degree = nearest_chord_tone(degree, chord, rng)
        adapted.append(Note(beat, note.length, degree, note.velocity))
    return adapted


def compose_melody(song: Song, rhythms: tuple, cadences: tuple, passing: set[int] | None) -> list[Note]:
    """Forme A A' B A'' sur 16 mesures : on expose une idée, on la répète, on s'en échappe,
    on y revient. C'est la forme de la plupart des airs qu'on retient. La partie B monte
    plus haut : c'est le moment où l'air « s'envole » avant de revenir au thème."""
    rng = np.random.default_rng(song.seed)
    a = compose_phrase(song, rng, 0, 4, 7, rhythms, cadences, passing)
    a_answer = adapt(a[:-1], song, 4, rng) + [Note(a[-1].beat + 4 * song.beats_per_bar, a[-1].length, 7, 1.0)]
    b = compose_phrase(song, rng, 8, 4, 9, rhythms, cadences, passing)
    a_return = adapt(a_answer, song, 8, rng)
    return a + a_answer + b + a_return


# --- Rendu -----------------------------------------------------------------------------


class Mix:
    """Une table de mixage stéréo : on y pose des sons à un instant, avec un panoramique."""

    def __init__(self, length_s: float) -> None:
        self.left = np.zeros(int(round(length_s * SAMPLE_RATE)))
        self.right = np.zeros_like(self.left)

    def add(self, start_s: float, sound: np.ndarray, gain: float, pan: float = 0.0) -> None:
        start = int(round(start_s * SAMPLE_RATE))
        end = min(start + len(sound), len(self.left))
        if end <= start:
            return
        angle = (pan + 1.0) * np.pi / 4.0  # panoramique à puissance constante
        self.left[start:end] += gain * np.cos(angle) * sound[: end - start]
        self.right[start:end] += gain * np.sin(angle) * sound[: end - start]

    def stereo(self) -> np.ndarray:
        return np.stack([self.left, self.right])


def reverb(dry: np.ndarray, decay_s: float, wet: float, rng: np.random.Generator) -> np.ndarray:
    """Réverbération par convolution : on « fait sonner » le morceau dans une pièce imaginaire
    dont l'écho est un bruit qui s'éteint (un peu différent à gauche et à droite)."""
    t = time_axis(decay_s * 1.5)
    out = np.empty((2, dry.shape[1] + len(t) - 1))
    sos = signal.butter(2, 4500.0, "lowpass", fs=SAMPLE_RATE, output="sos")
    for channel in range(2):
        impulse = signal.sosfilt(sos, rng.standard_normal(len(t))) * np.exp(-t * 6.9 / decay_s)
        impulse /= np.sqrt(np.sum(impulse**2))
        out[channel] = signal.fftconvolve(dry[channel], impulse)
    out[:, : dry.shape[1]] += dry * (1.0 - wet) / max(wet, 1e-6)
    return out * wet


def fold(audio: np.ndarray, loop_samples: int) -> np.ndarray:
    """Rabat tout ce qui dépasse la fin de la boucle sur son début : la résonance des
    dernières notes et l'écho continuent ainsi au début de la boucle suivante, sans coupure."""
    total = int(np.ceil(audio.shape[1] / loop_samples)) * loop_samples
    padded = np.zeros((2, total))
    padded[:, : audio.shape[1]] = audio
    return padded.reshape(2, -1, loop_samples).sum(axis=1)


def master(audio: np.ndarray, target_rms_db: float, ceiling: float = 0.95) -> np.ndarray:
    """Met tous les morceaux au même volume moyen (RMS), pour qu'un fondu entre deux humeurs
    ne fasse pas de saut, puis arrondit doucement les crêtes trop fortes (sans saturer)."""
    rms = np.sqrt(np.mean(audio**2)) + 1e-12
    audio = audio * (10.0 ** (target_rms_db / 20.0) / rms)
    peak = np.max(np.abs(audio))
    if peak > ceiling:
        audio = ceiling * np.tanh(audio / ceiling)
    return audio


def render_song(song: Song, mood: Mood, melody: list[Note]) -> np.ndarray:
    scale = MINOR if mood.minor else MAJOR
    # Une humeur hors de MOODS (celle du conte) prend l'indice suivant : le jour et la nuit
    # gardent ainsi exactement les mêmes tirages, donc exactement la même musique.
    rng = np.random.default_rng(song.seed * 100 + (MOODS.index(mood) if mood in MOODS else len(MOODS)))
    tail_s = 4.0
    mix = Mix(song.loop_s + tail_s)
    beat_s = song.beat_s

    def detuned(midi_note: int) -> float:
        return note_frequency(midi_note + rng.uniform(-mood.detune_cents, mood.detune_cents) / 100.0)

    def chord_midis(bar: int, octave_shift: int) -> list[int]:
        return [degree_to_midi(d, song.tonic + 12 * octave_shift, scale) for d in chord_degrees(song.progression[bar])]

    if song is DAY:
        for note in melody:
            freq = detuned(degree_to_midi(note.degree, song.tonic, scale))
            length = note.length * beat_s
            mix.add(note.beat * beat_s, pluck(freq, length, mood.vibrato_cents), 0.55 * note.velocity, 0.15)
            # La flûte double la corde pincée : la corde donne l'attaque, la flûte tient la note.
            mix.add(note.beat * beat_s, flute(freq, length, mood.vibrato_cents), 0.2 * note.velocity, -0.15)
        for bar in range(len(song.progression)):
            start = bar * song.beats_per_bar
            chord = chord_midis(bar, -1)
            for offbeat in (0.5, 1.5, 2.5, 3.5):
                for i, midi_note in enumerate(chord):
                    mix.add((start + offbeat) * beat_s, pluck(detuned(midi_note), 0.4 * beat_s), 0.13 * rng.uniform(0.85, 1.0), -0.35 + 0.3 * i)
            root = degree_to_midi(song.progression[bar] - 1, song.tonic - 24, scale)
            fifth = degree_to_midi(song.progression[bar] + 3, song.tonic - 24, scale)
            for beat, midi_note, length in ((0.0, root, 1.5), (2.0, fifth, 1.0), (3.5, root + 12, 0.5)):
                mix.add((start + beat) * beat_s, bass(note_frequency(midi_note), length * beat_s), 0.5)
            mix.add(start * beat_s, pad([note_frequency(m) for m in chord_midis(bar, -1)], song.beats_per_bar * beat_s), 0.18, 0.0)
            for beat in (0.0, 2.0):
                mix.add((start + beat) * beat_s, kick(), 0.45 * mood.percussion)
            for i in range(8):
                mix.add((start + 0.5 * i) * beat_s, shaker(rng), (0.5 if i % 2 else 0.28) * mood.percussion, 0.3)
            if bar % 4 == 3 or rng.random() < 0.3 * mood.sparkle:
                if rng.random() < mood.sparkle:
                    mix.add((start + 3.5) * beat_s, bell(note_frequency(chord_midis(bar, 1)[rng.integers(3)])), 0.16, 0.5)
    elif song is TALE:
        # La mélodie à la corde pincée, dans l'esprit de la valiha (la cithare en bambou de
        # Madagascar), doublée tout doucement par la flûte qui tient les notes longues.
        for note in melody:
            freq = detuned(degree_to_midi(note.degree, song.tonic, scale))
            length = note.length * beat_s
            mix.add(note.beat * beat_s, pluck(freq, length), 0.5 * note.velocity, 0.1)
            mix.add(note.beat * beat_s, flute(freq, length), 0.16 * note.velocity, -0.1)
        for bar in range(len(song.progression)):
            start = bar * song.beats_per_bar
            root, third, fifth = chord_degrees(song.progression[bar])
            # L'accompagnement roule en arpèges réguliers, comme des doigts sur les cordes.
            arpeggio = (root - 7, fifth - 7, third, fifth, root + 7, fifth, third, fifth - 7)
            for i, degree in enumerate(arpeggio):
                velocity = 0.2 if i == 0 else 0.13 * rng.uniform(0.85, 1.0)
                mix.add((start + 0.5 * i) * beat_s, pluck(detuned(degree_to_midi(degree, song.tonic - 12, scale)), 0.9 * beat_s), velocity, -0.35 + 0.1 * i)
            mix.add(start * beat_s, bass(note_frequency(degree_to_midi(root, song.tonic - 24, scale)), 3.5 * beat_s), 0.35)
            mix.add(start * beat_s, pad([note_frequency(m) for m in chord_midis(bar, -1)], song.beats_per_bar * beat_s, attack=1.8, release=2.0), 0.2, 0.0)
            if rng.random() < 0.5 * mood.sparkle:
                twinkle = degree_to_midi(chord_degrees(song.progression[bar])[rng.integers(3)] + 14, song.tonic - 12, scale)
                mix.add((start + rng.integers(8) * 0.5) * beat_s, bell(note_frequency(twinkle)), rng.uniform(0.07, 0.12), rng.uniform(-0.6, 0.6))
    else:
        for note in melody:
            mix.add(note.beat * beat_s, piano(detuned(degree_to_midi(note.degree, song.tonic, scale)), note.length * beat_s, mood.vibrato_cents), 0.5 * note.velocity, 0.15)
        for bar in range(len(song.progression)):
            start = bar * song.beats_per_bar
            root, third, fifth = chord_degrees(song.progression[bar])
            arpeggio = (root - 7, fifth - 7, root, third, fifth, root + 7, fifth, third)
            for i, degree in enumerate(arpeggio):
                velocity = 0.42 if i == 0 else 0.3 * rng.uniform(0.85, 1.0)
                mix.add((start + 0.5 * i) * beat_s, piano(detuned(degree_to_midi(degree, song.tonic - 12, scale)), 1.5 * beat_s, mood.vibrato_cents), velocity, -0.3 + 0.08 * i)
            mix.add(start * beat_s, piano(note_frequency(degree_to_midi(root, song.tonic - 24, scale)), 4.0 * beat_s), 0.35, -0.1)
            mix.add(start * beat_s, pad([note_frequency(m) for m in chord_midis(bar, -1)], song.beats_per_bar * beat_s, attack=1.4), 0.16, 0.0)
            for _ in range(rng.poisson(1.6 * mood.sparkle)):
                position = rng.integers(16) * 0.25
                # Deux octaves au-dessus de la mélodie : des étoiles, pas une deuxième voix.
                twinkle = degree_to_midi(chord_degrees(song.progression[bar])[rng.integers(3)] + 21, song.tonic - 12, scale)
                mix.add((start + position) * beat_s, bell(note_frequency(twinkle)), rng.uniform(0.08, 0.15), rng.uniform(-0.7, 0.7))

    dry = mix.stereo()
    if mood.drone > 0.0:
        low = drone(note_frequency(song.tonic - 24), song.loop_s)
        dry[:, : len(low)] += 0.16 * mood.drone * low
    if mood.wind > 0.0:
        gust = wind(rng, song.loop_s)
        dry[0, : len(gust)] += 0.12 * mood.wind * gust
        dry[1, : len(gust)] += 0.12 * mood.wind * np.roll(gust, SAMPLE_RATE // 3)
    sos = signal.butter(4, min(mood.cutoff_hz, SAMPLE_RATE / 2.2), "lowpass", fs=SAMPLE_RATE, output="sos")
    dry = signal.sosfilt(sos, dry, axis=1)
    wet = reverb(dry, song.reverb_s, mood.reverb_wet, rng)
    loop_samples = int(round(song.loop_s * SAMPLE_RATE))
    return master(fold(wet, loop_samples), -20.0)


# --- Bruitages signature ----------------------------------------------------------------


def sfx_fady_gong() -> np.ndarray:
    """Le fady brisé : un gong doux et grave (harmoniques « inharmoniques », comme le métal)."""
    t = time_axis(4.0)
    # Fa3 : la tonique du jour, une octave sous la mélodie. Plus grave, les haut-parleurs
    # d'un portable ne le rendraient presque plus.
    base = note_frequency(53)
    out = np.zeros_like(t)
    for ratio, amp, decay in ((1.0, 1.0, 0.8), (2.76, 0.55, 1.3), (5.4, 0.3, 2.1), (8.93, 0.15, 3.0)):
        for beating in (0.0, 0.7):
            out += 0.5 * amp * np.sin(2 * np.pi * (base * ratio + beating) * t) * np.exp(-t * decay)
    return out * np.minimum(t / 0.015, 1.0)


def sfx_clue_chime() -> np.ndarray:
    """L'indice relevé : deux clochettes qui montent d'une quinte (Si bémol puis Fa). Ces deux
    notes existent dans les deux morceaux et dans toutes leurs humeurs : le carillon ne
    sonne jamais faux, quelle que soit la musique qui joue."""
    mix = Mix(2.2)
    mix.add(0.0, bell(note_frequency(82)), 0.6, -0.2)
    mix.add(0.11, bell(note_frequency(89)), 0.5, 0.2)
    return mix.left + mix.right


def sfx_world_swell() -> np.ndarray:
    """Le monde change de palier : une montée sourde, ni majeure ni mineure (quinte à vide)."""
    t = time_axis(3.4)
    chord = pad([note_frequency(n) for n in (48, 55, 60)], 1.8, attack=1.1, release=1.6)[: len(t)]
    rng = np.random.default_rng(7)
    noise = signal.sosfilt(signal.butter(2, 700.0, "lowpass", fs=SAMPLE_RATE, output="sos"), rng.standard_normal(len(t)))
    whoosh = noise / (np.max(np.abs(noise)) + 1e-9) * np.sin(np.pi * np.minimum(t / 2.2, 1.0)) ** 2
    return chord + 0.25 * whoosh


## Les sifflements du joueur (touche F) : trois petites phrases, le jeu en tire une au hasard.
## Chaque note : (note MIDI, durée en secondes, liée à la suivante). Une note liée glisse vers
## la suivante sans reprendre son souffle ; sinon, un court silence les sépare.
## Seulement Fa et Si bémol (Fa5 = 77, Si bémol5 = 82, Fa6 = 89) : comme le carillon, le
## sifflement ne sonne jamais faux, quels que soient le morceau et son humeur. Les glissés
## entre ces notes et le souffle font le reste : c'est ce qui le rend humain.
WHISTLES = (
    ((77, 0.16, True), (82, 0.62, False)),  # un appel qui monte d'une quarte
    ((82, 0.13, True), (89, 0.14, True), (82, 0.55, False)),  # monte d'une quinte et revient
    ((89, 0.17, True), (82, 0.15, False), (82, 0.11, True), (89, 0.5, False)),  # joueur
)
WHISTLE_GAP_S = 0.07  # silence entre deux notes non liées
WHISTLE_GLIDE_S = 0.045  # durée d'un glissé entre deux notes liées
WHISTLE_SCOOP = -0.8  # une note attaquée « à froid » part un peu en dessous (en demi-tons)
WHISTLE_VIBRATO = 0.3  # profondeur du vibrato des notes longues (en demi-tons)


def sfx_whistle(phrase: tuple, seed: int) -> np.ndarray:
    """Un sifflement : un son presque pur (une sinusoïde, c'est ce qu'est un sifflement), dont
    la hauteur glisse d'une note à l'autre et ondule sur les notes longues (vibrato), plus un
    peu de souffle filtré, plus fort à chaque attaque (le « ffu » des lèvres)."""
    rng = np.random.default_rng(seed)
    breaths = sum(1 for _, _, legato in phrase if not legato)
    total_s = sum(length for _, length, _ in phrase) + WHISTLE_GAP_S * breaths + 0.1
    t = time_axis(total_s)
    steps = np.full_like(t, float(phrase[0][0]))  # la hauteur voulue, en marches d'escalier
    amp = np.zeros_like(t)
    vibrato_depth = np.zeros_like(t)
    puffs = np.zeros_like(t)  # les bouffées de souffle des attaques
    attacks: list[float] = []  # instants des notes attaquées après un silence
    ties: list[float] = []  # instants où une note liée passe à la suivante
    start = 0.0
    for index, (midi_note, length, legato) in enumerate(phrase):
        a, b = int(start * SAMPLE_RATE), int((start + length) * SAMPLE_RATE)
        local = t[a:b] - start
        steps[a:] = midi_note
        envelope = np.ones_like(local)
        if index == 0 or not phrase[index - 1][2]:
            attacks.append(start)
            envelope *= np.sin(np.pi / 2 * np.minimum(local / 0.03, 1.0)) ** 2
            puffs[a:b] = (1.0 - np.exp(-local / 0.004)) * np.exp(-local / 0.035)
        else:
            ties.append(start)
        if not legato:
            envelope *= np.clip((length - local) / 0.06, 0.0, 1.0)
            envelope *= 1.0 - 0.25 * local / length  # le souffle faiblit sur la note qui finit
        amp[a:b] = envelope
        if length > 0.3:
            vibrato_depth[a:b] = WHISTLE_VIBRATO * np.clip((local - 0.12) / 0.2, 0.0, 1.0)
        start += length + (0.0 if legato else WHISTLE_GAP_S)
    # Entre deux notes liées, la langue marque un léger creux (de part et d'autre : pas de clic).
    for tie in ties:
        amp *= 1.0 - 0.22 * np.exp(-(((t - tie) / 0.02) ** 2))
    # Les glissés : les marches d'escalier sont lissées sur quelques centièmes de seconde.
    # (mode "edge" : on prolonge la première et la dernière note, sinon le lissage partirait de 0.)
    window = np.hanning(int(WHISTLE_GLIDE_S * SAMPLE_RATE))
    padded = np.pad(steps, len(window), mode="edge")
    pitch = np.convolve(padded, window / window.sum(), mode="same")[len(window) : -len(window)]
    # Une note attaquée « à froid » part un peu en dessous et rejoint vite sa hauteur.
    for attack in attacks:
        after = t >= attack
        pitch[after] += WHISTLE_SCOOP * np.exp(-(t[after] - attack) / 0.025)
    # Une main humaine ne tient pas la note parfaitement : une dérive lente, minuscule.
    drift = signal.sosfilt(signal.butter(1, 3.0, "lowpass", fs=SAMPLE_RATE, output="sos"), rng.standard_normal(len(t)))
    pitch += 0.06 * drift / (np.max(np.abs(drift)) + 1e-9)
    pitch += vibrato_depth * np.sin(2 * np.pi * 5.6 * t)
    phase = 2 * np.pi * np.cumsum(note_frequency(pitch)) / SAMPLE_RATE
    tone = np.sin(phase) + 0.05 * np.sin(2 * phase + 0.3) + 0.012 * np.sin(3 * phase)
    breath = signal.sosfilt(signal.butter(2, (600.0, 2600.0), "bandpass", fs=SAMPLE_RATE, output="sos"), rng.standard_normal(len(t)))
    breath /= np.max(np.abs(breath)) + 1e-9
    hiss = signal.sosfilt(signal.butter(2, 4500.0, "highpass", fs=SAMPLE_RATE, output="sos"), rng.standard_normal(len(t)))
    hiss /= np.max(np.abs(hiss)) + 1e-9
    return amp * tone + breath * (0.05 * amp + 0.22 * puffs) + 0.015 * amp * hiss


def render_sfx(sound: np.ndarray, peak: float, reverb_s: float = 2.2, wet: float = 0.3) -> np.ndarray:
    """Met un bruitage en stéréo dans une pièce imaginaire (reverb), puis le règle à la crête
    voulue. Le sifflement, lui, se joue dehors : un écho plus court et plus discret."""
    rng = np.random.default_rng(99)
    stereo = reverb(np.stack([sound, sound]), reverb_s, wet, rng)
    stereo /= np.max(np.abs(stereo)) + 1e-9
    fade = np.minimum(1.0, (stereo.shape[1] - np.arange(stereo.shape[1])) / (0.3 * SAMPLE_RATE))
    return stereo * fade * peak


# --- Ambiances --------------------------------------------------------------------------
# Les sons du monde, sous la musique : le vent dans les feuilles le jour, les grillons et
# les grenouilles la nuit, la rivière, et des chants d'oiseaux que le jeu joue un par un, au
# hasard, autour du héros. Les boucles sont périodiques : elles se raccordent sans clic.


def shaped_noise(rng: np.random.Generator, loop_s: float, gain) -> np.ndarray:
    """Du bruit dont on choisit le spectre : gain(fréquences) donne le poids de chaque
    fréquence. Fabriqué par FFT inverse (comme le vent), il est périodique sur la boucle."""
    n = int(round(loop_s * SAMPLE_RATE))
    freqs = np.fft.rfftfreq(n, 1.0 / SAMPLE_RATE)
    spectrum = (rng.standard_normal(len(freqs)) + 1j * rng.standard_normal(len(freqs))) * gain(freqs)
    spectrum[0] = 0.0
    noise = np.fft.irfft(spectrum, n)
    return noise / (np.max(np.abs(noise)) + 1e-9)


def band(low: float, high: float):
    """Un filtre doux pour shaped_noise : laisse passer les fréquences entre low et high."""
    return lambda f: (f / low) ** 2 / (1.0 + (f / low) ** 2) / np.sqrt(1.0 + (f / high) ** 4)


def slow_swell(rng: np.random.Generator, loop_s: float, rates: tuple[float, ...]) -> np.ndarray:
    """Une enveloppe entre 0 et 1 qui monte et descend sans régularité apparente : quelques
    sinusoïdes lentes aux phases tirées au hasard, additionnées. Périodique sur la boucle."""
    t = time_axis(loop_s)
    env = sum(np.sin(2 * np.pi * periodic(rate, loop_s) * t + rng.uniform(0, 2 * np.pi)) for rate in rates)
    return (env - env.min()) / (env.max() - env.min() + 1e-9)


def pan(mono: np.ndarray, position: float) -> np.ndarray:
    """Place un son mono dans l'espace stéréo : -1 à gauche, 0 au milieu, 1 à droite
    (à puissance constante : il ne faiblit pas au milieu)."""
    angle = (position + 1.0) * np.pi / 4.0
    return np.stack([mono * np.cos(angle), mono * np.sin(angle)])


def place(track: np.ndarray, sound: np.ndarray, start: int) -> None:
    """Ajoute un son stéréo à une piste en boucle : ce qui dépasse la fin repart au début."""
    indices = (start + np.arange(sound.shape[1])) % track.shape[1]
    for channel in range(2):
        np.add.at(track[channel], indices, sound[channel])


def amb_day(loop_s: float = 24.0) -> np.ndarray:
    """Le jour : le vent dans les feuilles, par rafales. Le souffle (médiums) et le
    frémissement des feuilles (aigus) suivent les mêmes rafales ; gauche et droite ont des
    bruits différents, pour que le son entoure le joueur au lieu de sortir d'un point."""
    rng = np.random.default_rng(701)
    gusts = slow_swell(rng, loop_s, (0.04, 0.09, 0.17))
    flutter = slow_swell(rng, loop_s, (0.7, 1.3, 2.3))
    sides = []
    for _ in range(2):
        breath = shaped_noise(rng, loop_s, band(250.0, 2000.0))
        leaves = shaped_noise(rng, loop_s, band(3000.0, 8000.0))
        sides.append(breath * (0.3 + 0.7 * gusts) + 0.45 * leaves * gusts**2 * (0.3 + 0.7 * flutter))
    return master(np.stack(sides), -26.0)


def cricket(rng: np.random.Generator, loop_s: float, freq: float, period_s: float, pulses: int) -> np.ndarray:
    """Un grillon : des « cri-cri-cri » (quelques impulsions d'une note aiguë), répétés à son
    rythme, avec des silences (un grillon ne chante pas sans arrêt)."""
    n = int(round(loop_s * SAMPLE_RATE))
    track = np.zeros((2, n))
    period = loop_s / max(1, round(loop_s / period_s))  # un nombre entier de chants par boucle
    pulse_s, gap_s = 0.011, 0.009
    pulse_t = time_axis(pulse_s)
    pulse = np.sin(np.pi * pulse_t / pulse_s) ** 2 * np.sin(2 * np.pi * freq * pulse_t)
    first = rng.uniform(0.0, period)
    for chirp in range(int(round(loop_s / period))):
        for index in range(pulses):
            start = first + chirp * period + index * (pulse_s + gap_s)
            place(track, np.stack([pulse, pulse]) * rng.uniform(0.8, 1.0), int(start * SAMPLE_RATE))
    singing = np.clip(slow_swell(rng, loop_s, (0.05, 0.11)) * 1.8 - 0.4, 0.0, 1.0)
    return track[0] * singing


def frog_croak(rng: np.random.Generator, pitch: float) -> np.ndarray:
    """Le coassement d'une grenouille : quelques impulsions rapides d'un son grave et riche."""
    pulses = int(rng.integers(2, 5))
    rate = rng.uniform(13.0, 19.0)
    t = time_axis(pulses / rate + 0.08)
    env = np.zeros_like(t)
    for index in range(pulses):
        local = t - index / rate
        env += np.where(local >= 0.0, (1.0 - np.exp(-np.maximum(local, 0.0) / 0.004)) * np.exp(-np.maximum(local, 0.0) / 0.022), 0.0)
    tone = sum(np.sin(2 * np.pi * pitch * harmonic * t) / harmonic**1.3 for harmonic in range(1, 8))
    return env * tone


def amb_night(loop_s: float = 20.0) -> np.ndarray:
    """La nuit : cinq grillons, chacun avec sa note, son rythme et sa place (à gauche, à
    droite...), quelques grenouilles au loin, et un souffle de vent très bas."""
    rng = np.random.default_rng(702)
    n = int(round(loop_s * SAMPLE_RATE))
    night = np.zeros((2, n))
    crickets = ((4400.0, 0.55, 3, 1.0, -0.6), (4750.0, 0.72, 4, 0.7, 0.5), (5100.0, 0.63, 3, 0.55, -0.15),
                (4600.0, 0.9, 2, 0.5, 0.8), (4950.0, 0.48, 3, 0.4, 0.15))
    for freq, period, pulses, level, position in crickets:
        night += pan(cricket(rng, loop_s, freq, period, pulses) * level, position)
    for _ in range(9):
        croak = frog_croak(rng, rng.choice((310.0, 365.0, 420.0)))
        place(night, pan(croak * rng.uniform(0.25, 0.45), rng.uniform(-0.8, 0.8)), int(rng.uniform(0, loop_s) * SAMPLE_RATE))
    air = np.stack([shaped_noise(rng, loop_s, band(120.0, 900.0)) for _ in range(2)])
    night += 0.12 * air * slow_swell(rng, loop_s, (0.05, 0.12))
    return master(night, -27.0)


def amb_river(loop_s: float = 16.0) -> np.ndarray:
    """La rivière : un flot de bruit qui gargouille (son volume tremble vite, sans régularité)
    et de petites bulles qui éclatent, chacune une note brève qui monte (le « bloup »)."""
    rng = np.random.default_rng(703)
    babble = shaped_noise(rng, loop_s, lambda f: 1.0 / np.sqrt(1.0 + (f / 7.0) ** 4))
    flow = np.stack([shaped_noise(rng, loop_s, band(200.0, 3500.0)) for _ in range(2)])
    river = flow * (0.65 + 0.35 * babble)
    for _ in range(int(9 * loop_s)):
        length = rng.uniform(0.02, 0.06)
        t = time_axis(length)
        freq = rng.uniform(450.0, 1500.0) * (1.0 + 0.4 * t / length)
        bubble = np.sin(2 * np.pi * np.cumsum(freq) / SAMPLE_RATE) * (1.0 - np.exp(-t / 0.002)) * np.exp(-t / (length / 3.0))
        place(river, pan(bubble * rng.uniform(0.1, 0.35), rng.uniform(-0.8, 0.8)), int(rng.uniform(0, loop_s) * SAMPLE_RATE))
    return master(river, -23.0)


## Les chants d'oiseaux. Chaque morceau de chant : (début, durée, fréquence de départ, fréquence
## d'arrivée, vitesse et profondeur du trémolo de hauteur). Des glissés rapides, jamais des
## notes tenues : ils ne se mêlent pas à la mélodie.
BIRDS = (
    tuple((0.07 * i, 0.045, 4300.0 * 0.97**i, 4300.0 * 0.97**i * 0.8, 0.0, 0.0) for i in range(7)),  # trille qui descend
    ((0.0, 0.12, 3100.0, 3700.0, 0.0, 0.0), (0.17, 0.3, 3600.0, 2500.0, 28.0, 0.03)),  # appel « tsi-iou »
    ((0.0, 0.05, 2400.0, 4200.0, 0.0, 0.0), (0.11, 0.05, 2600.0, 4500.0, 0.0, 0.0),
     (0.22, 0.06, 2500.0, 4300.0, 0.0, 0.0)),  # pépiement
    ((0.0, 0.7, 3000.0, 3600.0, 22.0, 0.12),),  # gazouillis
)


def bird_call(segments: tuple) -> np.ndarray:
    """Un chant d'oiseau : des glissés aigus, presque purs (un peu d'harmonique 2)."""
    total = max(start + length for start, length, *_ in segments) + 0.05
    audio = np.zeros(int(total * SAMPLE_RATE))
    for start, length, f_start, f_end, vibrato_rate, vibrato_depth in segments:
        t = time_axis(length)
        freq = f_start * (f_end / f_start) ** (t / length) * (1.0 + vibrato_depth * np.sin(2 * np.pi * vibrato_rate * t))
        phase = 2 * np.pi * np.cumsum(freq) / SAMPLE_RATE
        tone = (np.sin(phase) + 0.12 * np.sin(2 * phase)) * np.sin(np.pi * t / length) ** 0.7
        begin = int(start * SAMPLE_RATE)
        audio[begin:begin + len(tone)] += tone
    return audio


# --- Le corps et la voix ----------------------------------------------------------------
# Les pas dans la rivière, et les petites voix des habitants : une syllabe chantée très
# courte, que le jeu répète en changeant de hauteur pendant qu'une bulle s'affiche, sur Fa
# et Si bémol seulement (comme le sifflement) : elles ne sonnent jamais faux sur la musique.


def splash(seed: int) -> np.ndarray:
    """Un pas dans l'eau : une claque de bruit filtré (l'eau frappée), puis quelques bulles."""
    rng = np.random.default_rng(seed)
    t = time_axis(0.35)
    slap = signal.sosfilt(signal.butter(2, (700.0, 4500.0), "bandpass", fs=SAMPLE_RATE, output="sos"), rng.standard_normal(len(t)))
    slap *= (1.0 - np.exp(-t / 0.003)) * np.exp(-t / 0.05)
    slap /= np.max(np.abs(slap)) + 1e-9
    for _ in range(int(rng.integers(2, 5))):
        length = rng.uniform(0.03, 0.07)
        local = time_axis(length)
        freq = rng.uniform(600.0, 1600.0) * (1.0 + 0.5 * local / length)
        bubble = np.sin(2 * np.pi * np.cumsum(freq) / SAMPLE_RATE) * (1.0 - np.exp(-local / 0.002)) * np.exp(-local / (length / 3.0))
        begin = int(rng.uniform(0.02, 0.15) * SAMPLE_RATE)
        slap[begin:begin + len(bubble)] += bubble * rng.uniform(0.25, 0.5)
    return slap


## Les voyelles des petites voix : les « formants », résonances de la bouche (en Hz), qui
## font entendre un « a », un « o » ou un « é ».
VOWELS = {"a": (750.0, 1200.0, 2500.0), "o": (450.0, 850.0, 2400.0), "e": (450.0, 1900.0, 2600.0)}
## La note des voix : Fa3. Le jeu ne la transpose que vers d'autres Fa et Si bémol.
VOICE_TONIC = 53


def voice_blip(formants: tuple[float, float, float]) -> np.ndarray:
    """Une syllabe de voix : une note chantée (des harmoniques qui faiblissent vers les aigus,
    comme les cordes vocales) passée dans les trois résonances de la voyelle, avec un rien de
    souffle et une hauteur qui retombe à peine, comme quand on parle."""
    t = time_axis(0.08)
    f0 = note_frequency(VOICE_TONIC) * (1.0 + 0.03 * (1.0 - t / t[-1]))
    phase = 2 * np.pi * np.cumsum(f0) / SAMPLE_RATE
    source = sum(np.sin(h * phase) / h**1.1 for h in range(1, 50) if h * f0[0] < 9000.0)
    voiced = np.zeros_like(t)
    for formant, weight in zip(formants, (1.0, 0.6, 0.25)):
        b, a = signal.iirpeak(formant, Q=formant / 110.0, fs=SAMPLE_RATE)
        voiced += signal.lfilter(b, a, source) * weight
    rng = np.random.default_rng(int(sum(formants)))
    voiced += 0.03 * np.max(np.abs(voiced)) * rng.standard_normal(len(t))
    attack = np.sin(np.pi / 2 * np.minimum(t / 0.008, 1.0)) ** 2
    release = np.cos(np.pi / 2 * np.clip((t - 0.045) / 0.035, 0.0, 1.0)) ** 2
    return voiced * attack * release


# --- Le combat --------------------------------------------------------------------------
# Les coups de bâton, l'esquive, la garde, et la voix du lambo (le sanglier sauvage). Des
# sons courts et secs, presque sans écho : on se bat dehors, et chaque son doit dire au
# joueur ce qui vient de se passer (le coup a porté, la garde a tenu, il va charger).


def filtered_noise(rng: np.random.Generator, length_s: float, low: float, high: float) -> np.ndarray:
    """Du bruit dont on ne garde que les fréquences entre low et high (en Hz)."""
    sos = signal.butter(2, (low, high), "bandpass", fs=SAMPLE_RATE, output="sos")
    noise = signal.sosfilt(sos, rng.standard_normal(len(time_axis(length_s))))
    return noise / (np.max(np.abs(noise)) + 1e-9)


def thump(t: np.ndarray, start_hz: float, end_hz: float, drop_s: float, decay_s: float) -> np.ndarray:
    """Un choc sourd : une sinusoïde dont la hauteur chute vite (comme une grosse caisse)."""
    freq = end_hz + (start_hz - end_hz) * np.exp(-t / drop_s)
    return np.sin(2 * np.pi * np.cumsum(freq) / SAMPLE_RATE) * np.exp(-t / decay_s)


def sfx_swing(seed: int) -> np.ndarray:
    """Le bâton qui fend l'air : un souffle qui monte vers les aigus, puis s'éteint."""
    rng = np.random.default_rng(seed)
    t = time_axis(0.22)
    low = filtered_noise(rng, 0.22, 300.0, 1200.0)
    high = filtered_noise(rng, 0.22, 1200.0, 4000.0)
    rise = np.clip(t / 0.12, 0.0, 1.0)
    envelope = np.sin(np.pi * np.clip(t / 0.2, 0.0, 1.0)) ** 2
    return (low * (1.0 - rise) + high * rise * 0.8) * envelope


def sfx_hit(seed: int, pitch: float) -> np.ndarray:
    """Un coup de bâton qui porte : un claquement sec (le bois), un choc sourd (le corps)."""
    rng = np.random.default_rng(seed)
    t = time_axis(0.25)
    crack = filtered_noise(rng, 0.25, 1500.0, 6000.0) * np.exp(-t / 0.012)
    knock = filtered_noise(rng, 0.25, 250.0 * pitch, 900.0 * pitch) * np.exp(-t / 0.035)
    body = thump(t, 180.0 * pitch, 70.0 * pitch, 0.02, 0.07)
    return 0.7 * crack + 0.8 * knock + body


def sfx_hurt() -> np.ndarray:
    """Le héros touché : un choc plus lourd et plus grave, qui coupe le souffle."""
    rng = np.random.default_rng(710)
    t = time_axis(0.35)
    body = thump(t, 140.0, 50.0, 0.03, 0.12)
    knock = filtered_noise(rng, 0.35, 150.0, 700.0) * np.exp(-t / 0.06)
    return body + 0.6 * knock


def sfx_dodge() -> np.ndarray:
    """L'esquive : un froissement court (le lamba qui fouette l'air)."""
    rng = np.random.default_rng(720)
    t = time_axis(0.16)
    swish = filtered_noise(rng, 0.16, 500.0, 2500.0)
    return swish * np.sin(np.pi * np.clip(t / 0.15, 0.0, 1.0)) ** 2


def wood_knock(t: np.ndarray, modes: tuple[tuple[float, float, float], ...]) -> np.ndarray:
    """Du bois frappé : quelques résonances (fréquence, force, durée) qui s'éteignent vite."""
    return sum(amp * np.sin(2 * np.pi * freq * t) * np.exp(-t / decay) for freq, amp, decay in modes)


def sfx_guard() -> np.ndarray:
    """La garde tient : bâton contre défense, un « clac » de bois."""
    rng = np.random.default_rng(730)
    t = time_axis(0.2)
    knock = wood_knock(t, ((620.0, 1.0, 0.05), (1340.0, 0.6, 0.03), (2210.0, 0.3, 0.02)))
    return knock + 0.4 * filtered_noise(rng, 0.2, 2000.0, 7000.0) * np.exp(-t / 0.008)


def sfx_parry() -> np.ndarray:
    """La parade parfaite : le « clac » de la garde, plus clair, et une clochette accordée
    sur la musique (Fa), qui récompense le bon moment."""
    rng = np.random.default_rng(740)
    t = time_axis(0.9)
    knock = wood_knock(t, ((760.0, 1.0, 0.04), (1610.0, 0.7, 0.03), (2690.0, 0.4, 0.02)))
    crack = filtered_noise(rng, 0.9, 2500.0, 8000.0) * np.exp(-t / 0.006)
    chime = bell(note_frequency(89), 0.9)[: len(t)]
    return knock + 0.4 * crack + 0.35 * chime


def pig_voice(t: np.ndarray, f0: np.ndarray, formants: tuple[float, ...], breath: float, seed: int) -> np.ndarray:
    """Une voix de cochon : une onde riche (en dents de scie) à la hauteur f0, passée dans les
    résonances de sa gueule (formants), avec du souffle."""
    phase = 2 * np.pi * np.cumsum(f0) / SAMPLE_RATE
    source = sum(np.sin(h * phase) / h for h in range(1, 30))
    voiced = np.zeros_like(t)
    for formant, weight in zip(formants, (1.0, 0.6, 0.3)):
        b, a = signal.iirpeak(formant, Q=4.0, fs=SAMPLE_RATE)
        voiced += signal.lfilter(b, a, source) * weight
    voiced /= np.max(np.abs(voiced)) + 1e-9
    noise = signal.sosfilt(signal.butter(2, (300.0, 3000.0), "bandpass", fs=SAMPLE_RATE, output="sos"),
                           np.random.default_rng(seed).standard_normal(len(t)))
    noise /= np.max(np.abs(noise)) + 1e-9
    return voiced + breath * noise


def sfx_boar_grunt(seed: int) -> np.ndarray:
    """Le lambo grogne : deux ou trois « ronf » graves, rapprochés."""
    rng = np.random.default_rng(seed)
    t = time_axis(0.5)
    out = np.zeros_like(t)
    start = 0.0
    for _ in range(int(rng.integers(2, 4))):
        length = rng.uniform(0.08, 0.13)
        local = (t - start) / length
        envelope = np.where((local >= 0) & (local <= 1), np.sin(np.pi * np.clip(local, 0, 1)) ** 0.7, 0.0)
        f0 = rng.uniform(85.0, 115.0) * (1.0 + 0.15 * np.clip(local, 0, 1))
        out += pig_voice(t, f0, (420.0, 1100.0, 2300.0), 0.5, seed + int(start * 1000)) * envelope
        start += length + rng.uniform(0.03, 0.06)
    return out


def sfx_boar_snort() -> np.ndarray:
    """Le lambo souffle par le groin avant de charger : un « pfff » nasal qui vibre."""
    rng = np.random.default_rng(760)
    t = time_axis(0.3)
    blow = filtered_noise(rng, 0.3, 400.0, 2600.0)
    flutter = 0.6 + 0.4 * np.sin(2 * np.pi * 32.0 * t)
    return blow * flutter * (1.0 - np.exp(-t / 0.01)) * np.exp(-t / 0.09)


def sfx_boar_hurt() -> np.ndarray:
    """Le lambo touché : un grognement bref, plus aigu."""
    t = time_axis(0.18)
    f0 = 180.0 + 90.0 * t / t[-1]
    envelope = np.sin(np.pi * np.clip(t / 0.17, 0, 1)) ** 0.6
    return pig_voice(t, f0, (600.0, 1500.0, 2600.0), 0.35, 770) * envelope


def sfx_boar_squeal() -> np.ndarray:
    """Le lambo s'enfuit : un cri aigu qui monte, tremble, puis retombe."""
    t = time_axis(0.65)
    shape = np.interp(t, (0.0, 0.15, 0.45, 0.65), (520.0, 1050.0, 950.0, 700.0))
    f0 = shape * (1.0 + 0.03 * np.sin(2 * np.pi * 9.0 * t))
    envelope = np.minimum(t / 0.04, 1.0) * np.clip((0.65 - t) / 0.2, 0.0, 1.0)
    return pig_voice(t, f0, (1300.0, 2600.0, 3800.0), 0.25, 780) * envelope


def write_combat(folder: Path) -> list[Path]:
    """Écrit les sons du combat dans folder (game/audio/generated). Renvoie leurs chemins."""
    sounds = [(f"swing_{n}", sfx_swing(800 + n), 0.45) for n in (1, 2, 3)]
    sounds += [(f"hit_{n}", sfx_hit(810 + n, pitch), 0.6) for n, pitch in ((1, 1.0), (2, 0.9), (3, 1.12))]
    sounds += [
        ("hurt", sfx_hurt(), 0.65),
        ("dodge", sfx_dodge(), 0.4),
        ("guard", sfx_guard(), 0.55),
        ("parry", sfx_parry(), 0.6),
        ("boar_grunt_1", sfx_boar_grunt(750), 0.55),
        ("boar_grunt_2", sfx_boar_grunt(751), 0.55),
        ("boar_snort", sfx_boar_snort(), 0.55),
        ("boar_hurt", sfx_boar_hurt(), 0.55),
        ("boar_squeal", sfx_boar_squeal(), 0.5),
    ]
    paths = []
    for name, sound, peak in sounds:
        path = folder / f"{name}.ogg"
        # Dehors : un écho très court et très léger.
        write_ogg(path, render_sfx(sound, peak, reverb_s=0.4, wet=0.06))
        paths.append(path)
    return paths


# --- Écriture et rapport ----------------------------------------------------------------


## Nombre d'échantillons donnés à l'encodeur à la fois.
WRITE_BLOCK = 4096


def write_ogg(path: Path, audio: np.ndarray) -> None:
    """Encode en OGG Vorbis (le format que Godot lit le mieux pour la musique).
    Par petits blocs : sous Windows, libsndfile déborde de sa pile si on lui donne
    tout un morceau d'un coup."""
    path.parent.mkdir(parents=True, exist_ok=True)
    frames = np.ascontiguousarray(audio.T)
    with sf.SoundFile(path, "w", SAMPLE_RATE, channels=frames.shape[1], format="OGG", subtype="VORBIS",
                      compression_level=0.45) as file:
        for start in range(0, len(frames), WRITE_BLOCK):
            file.write(frames[start:start + WRITE_BLOCK])


def describe(path: Path, loop: bool) -> str:
    audio, rate = sf.read(path, always_2d=True)
    peak = 20 * np.log10(np.max(np.abs(audio)) + 1e-12)
    rms = 20 * np.log10(np.sqrt(np.mean(audio**2)) + 1e-12)
    line = f"{path.name:22} {len(audio) / rate:6.2f} s  crête {peak:6.1f} dBFS  moyenne {rms:6.1f} dBFS  {path.stat().st_size / 1024:6.0f} Ko"
    if loop:
        # Raccord de la boucle : l'écart entre le dernier et le premier échantillon doit
        # ressembler à l'écart habituel entre deux échantillons voisins.
        jump = np.max(np.abs(audio[-1] - audio[0]))
        usual = np.percentile(np.abs(np.diff(audio, axis=0)), 99.9)
        line += f"  raccord {jump:.4f} (écart habituel max {usual:.4f})"
    return line


def save_spectrograms(report_dir: Path, song: Song) -> None:
    import matplotlib

    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    figure, axes = plt.subplots(3, 1, figsize=(12, 8), sharex=True)
    for axis, mood in zip(axes, MOODS):
        audio, rate = sf.read(MUSIC_DIR / f"{song.name}_{mood.name}.ogg")
        axis.specgram(audio.mean(axis=1), NFFT=4096, Fs=rate, noverlap=2048, cmap="magma", vmin=-120)
        axis.set_ylim(0, 6000)
        axis.set_ylabel(f"{mood.name}\nHz")
    axes[-1].set_xlabel("secondes")
    figure.suptitle(f"FADY — {song.name} : spectrogrammes des 3 humeurs")
    figure.tight_layout()
    figure.savefig(report_dir / f"spectrogram_{song.name}.png", dpi=80)
    plt.close(figure)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--report", type=Path, help="dossier où écrire un rapport (niveaux, spectrogrammes)")
    parser.add_argument("--only", choices=("day", "night", "tale", "sfx", "whistle", "ambience", "life", "combat"),
                        help="ne générer qu'un morceau, que les bruitages, les sifflements, les ambiances, les sons du héros et des habitants ou ceux du combat : plus rapide pour retoucher")
    args = parser.parse_args()

    written: list[tuple[Path, bool]] = []
    # (morceau, rythmes, cadences, notes de passage, humeurs). Un morceau à plusieurs humeurs
    # donne un fichier par humeur (day_peace.ogg...) ; le conte, à humeur unique, tale.ogg.
    pieces = (
        (DAY, DAY_RHYTHMS, DAY_CADENCES, DAY_PASSING, MOODS),
        (NIGHT, NIGHT_RHYTHMS, NIGHT_CADENCES, None, MOODS),
        (TALE, TALE_RHYTHMS, TALE_CADENCES, None, (TALE_MOOD,)),
    )
    for song, rhythms, cadences, passing, moods in pieces:
        if args.only not in (None, song.name):
            continue
        melody = compose_melody(song, rhythms, cadences, passing)
        for mood in moods:
            file_name = f"{song.name}_{mood.name}.ogg" if len(moods) > 1 else f"{song.name}.ogg"
            path = MUSIC_DIR / file_name
            write_ogg(path, render_song(song, mood, melody))
            written.append((path, True))
    if args.only in (None, "sfx"):
        for name, sound, peak in (("fady_gong", sfx_fady_gong(), 0.7), ("clue_chime", sfx_clue_chime(), 0.6), ("world_swell", sfx_world_swell(), 0.65)):
            path = SFX_DIR / f"{name}.ogg"
            write_ogg(path, render_sfx(sound, peak))
            written.append((path, False))
    if args.only in (None, "whistle"):
        # Le sifflement se joue dehors, en forêt : un écho court et discret (reverb 1 s, 18 %).
        for number, phrase in enumerate(WHISTLES, start=1):
            path = SFX_DIR / f"whistle_{number}.ogg"
            write_ogg(path, render_sfx(sfx_whistle(phrase, seed=500 + number), 0.5, reverb_s=1.0, wet=0.18))
            written.append((path, False))
    if args.only in (None, "ambience"):
        for name, render in (("day", amb_day), ("night", amb_night), ("river", amb_river)):
            path = AMBIENCE_DIR / f"{name}.ogg"
            write_ogg(path, render())
            written.append((path, True))
        for number, segments in enumerate(BIRDS, start=1):
            path = SFX_DIR / f"bird_{number}.ogg"
            # Dehors, un chant d'oiseau ne résonne presque pas : écho très court et léger.
            write_ogg(path, render_sfx(bird_call(segments), 0.5, reverb_s=0.6, wet=0.08))
            written.append((path, False))
    if args.only in (None, "life"):
        for number in (1, 2, 3):
            path = SFX_DIR / f"splash_{number}.ogg"
            write_ogg(path, render_sfx(splash(seed=600 + number), 0.5, reverb_s=0.5, wet=0.08))
            written.append((path, False))
        for vowel, formants in VOWELS.items():
            path = SFX_DIR / f"voice_{vowel}.ogg"
            write_ogg(path, render_sfx(voice_blip(formants), 0.5, reverb_s=0.3, wet=0.05))
            written.append((path, False))
    if args.only in (None, "combat"):
        written += [(path, False) for path in write_combat(SFX_DIR)]

    for path, loop in written:
        print(describe(path, loop))
    if args.report:
        args.report.mkdir(parents=True, exist_ok=True)
        for song in (DAY, NIGHT):
            if args.only in (None, song.name):
                save_spectrograms(args.report, song)
        print(f"Spectrogrammes : {args.report}")


if __name__ == "__main__":
    main()
