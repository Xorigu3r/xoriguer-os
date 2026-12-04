"""Genera el fons de pantalla i les icones de Xoriguer OS a partir dels logos de la marca.

    python eines/genera_imatges.py

Escriu a build_files/system_files/usr/share/...:
  - wallpapers/XoriguerOS/contents/images/{3840x2160,1920x1080}.png  (paleta Blau pissarra)
  - icons/hicolor/<mida>/apps/xoriguer-os.png                        (botó d'inici)
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ARREL = Path(__file__).resolve().parent.parent
LOGOS = Path('D:/Projectes Xoriguer/LOGOS-XORIGUER')
SIMBOL = LOGOS / 'Xoriguer/2_simbol_icona/xoriguer_simbol_transparent.png'
SORTIDA = ARREL / 'build_files/system_files/usr/share'

sys.path.insert(0, str(LOGOS / '_eines'))
import marca  # noqa: E402  rètol oficial (Montserrat ExtraBold + la X original)

FONS_A = (0x24, 0x34, 0x4A)   # degradat Blau pissarra
FONS_B = (0x1A, 0x25, 0x33)
TARONJA = (0xFF, 0xA8, 0x2E)


def degradat(w, h):
    """Degradat diagonal #24344A -> #1A2533."""
    vert = Image.linear_gradient('L')                 # 256x256, de dalt (0) a baix (255)
    horit = vert.rotate(90)                           # quadrat: girar-lo no deixa cantonades buides
    g = Image.blend(vert, horit.transpose(Image.FLIP_LEFT_RIGHT), 0.5).resize((w, h), Image.BICUBIC)
    return Image.composite(Image.new('RGB', (w, h), FONS_B), Image.new('RGB', (w, h), FONS_A), g)


def fons(w, h):
    img = degradat(w, h).convert('RGBA')

    # Resplendor blava suau darrere del falcó
    mascara = Image.new('L', (w, h), 0)
    r = int(h * 0.30)
    cx, cy = w // 2, int(h * 0.44)
    ImageDraw.Draw(mascara).ellipse((cx - r, cy - r, cx + r, cy + r), fill=90)
    mascara = mascara.filter(ImageFilter.GaussianBlur(h * 0.10))
    llum = Image.new("RGBA", (w, h), (0x4A, 0x5E, 0x80, 255))  # blau clar, no taronja: sobre el blau el taronja es torna gris
    llum.putalpha(mascara)
    img = Image.alpha_composite(img, llum)

    # Falcó al centre
    s = Image.open(SIMBOL).convert('RGBA')
    amp = int(w * 0.30)
    s = s.resize((amp, int(s.height * amp / s.width)), Image.LANCZOS)
    img.alpha_composite(s, (cx - s.width // 2, cy - s.height // 2))

    # Rètol de la marca a sota
    rot = marca.rotul('XORIGUER', 'OS', amplada=int(w * 0.22), proporcio_petit=0.75, separacio=0.35)
    img.alpha_composite(rot, (cx - rot.width // 2, cy + s.height // 2 + int(h * 0.04)))
    return img.convert('RGB')


def icona(mida):
    """Falcó sobre fons transparent, centrat en un quadrat (per al botó d'inici)."""
    s = Image.open(SIMBOL).convert('RGBA')
    s = s.crop(s.getbbox())
    marge = 0.04
    costat = int(mida * (1 - 2 * marge))
    esc = costat / max(s.size)
    s = s.resize((max(1, int(s.width * esc)), max(1, int(s.height * esc))), Image.LANCZOS)
    img = Image.new('RGBA', (mida, mida), (0, 0, 0, 0))
    img.alpha_composite(s, ((mida - s.width) // 2, (mida - s.height) // 2))
    return img


def main():
    dir_fons = SORTIDA / 'wallpapers/XoriguerOS/contents/images'
    dir_fons.mkdir(parents=True, exist_ok=True)
    gran = fons(3840, 2160)
    gran.save(dir_fons / '3840x2160.png', optimize=True)
    gran.resize((1920, 1080), Image.LANCZOS).save(dir_fons / '1920x1080.png', optimize=True)
    gran.resize((400, 225), Image.LANCZOS).save(dir_fons.parent / 'screenshot.png', optimize=True)

    for m in (16, 22, 24, 32, 48, 64, 128, 256, 512):
        d = SORTIDA / f'icons/hicolor/{m}x{m}/apps'
        d.mkdir(parents=True, exist_ok=True)
        icona(m).save(d / 'xoriguer-os.png', optimize=True)
    print('Fet:', dir_fons)


if __name__ == '__main__':
    main()
