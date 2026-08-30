import argparse
import math
import sys
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Extract an evenly sampled video contact sheet.")
    parser.add_argument("video", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--module-path", type=Path, required=True)
    parser.add_argument("--frames", type=int, default=16)
    return parser.parse_args()


args = parse_args()
sys.path.insert(0, str(args.module_path))

import imageio.v2 as imageio  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402


reader = imageio.get_reader(args.video)
metadata = reader.get_meta_data()
fps = float(metadata.get("fps", 30.0))
duration = float(metadata.get("duration", 0.0))
reported_frames = metadata.get("nframes", math.inf)
total_frames = int(reported_frames) if math.isfinite(reported_frames) else 0
if total_frames <= 0:
    total_frames = max(1, int(duration * fps))
if duration <= 0:
    duration = total_frames / fps

sample_count = max(2, args.frames)
sample_indices = [
    min(total_frames - 1, round(i * (total_frames - 1) / (sample_count - 1)))
    for i in range(sample_count)
]

font_path = Path(r"C:\Windows\Fonts\arial.ttf")
font = ImageFont.truetype(str(font_path), 24) if font_path.exists() else ImageFont.load_default()
tiles: list[Image.Image] = []

for frame_index in sample_indices:
    frame = Image.fromarray(reader.get_data(frame_index)).convert("RGB")
    frame.thumbnail((640, 360), Image.Resampling.LANCZOS)
    tile = Image.new("RGB", (640, 392), (12, 16, 22))
    tile.paste(frame, ((640 - frame.width) // 2, 0))
    timestamp = frame_index / fps
    draw = ImageDraw.Draw(tile)
    draw.text((12, 362), f"{timestamp:05.2f}s  frame {frame_index}", font=font, fill=(245, 245, 245))
    tiles.append(tile)

reader.close()

columns = 4
rows = math.ceil(len(tiles) / columns)
sheet = Image.new("RGB", (columns * 640, rows * 392), (8, 11, 16))
for index, tile in enumerate(tiles):
    sheet.paste(tile, ((index % columns) * 640, (index // columns) * 392))

args.output.parent.mkdir(parents=True, exist_ok=True)
sheet.save(args.output, quality=92)
print(f"duration={duration:.3f}s fps={fps:.3f} frames={total_frames} output={args.output}")
