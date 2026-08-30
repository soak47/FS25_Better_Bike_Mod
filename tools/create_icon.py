from pathlib import Path

from PIL import Image, ImageOps


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets" / "better_bike_handlebars.png"
OUTPUT = ROOT / "FS25_BetterBikeHandling" / "icon.dds"
PREVIEW = ROOT / "tools" / "icon_preview.png"
SIZE = 512


if not SOURCE.is_file():
    raise FileNotFoundError(f"Logo source is missing: {SOURCE}")

with Image.open(SOURCE) as source:
    image = ImageOps.fit(
        source.convert("RGBA"),
        (SIZE, SIZE),
        method=Image.Resampling.LANCZOS,
        centering=(0.5, 0.5),
    )

OUTPUT.parent.mkdir(parents=True, exist_ok=True)
image.save(PREVIEW, format="PNG", optimize=True)
image.save(OUTPUT, format="DDS", pixel_format="DXT5")
print(f"Created {OUTPUT} and {PREVIEW} from {SOURCE}")
