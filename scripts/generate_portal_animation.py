#!/usr/bin/env python3
"""Generate a fixed-frame, morphing-line portal animation.

The portal frame is a raster asset. Only the red/blue paths inside its enclosed
transparent opening are redrawn. The output is deterministic so the sprite
sheet and preview can be regenerated without frame jitter.
"""

from __future__ import annotations

import math
import random
from collections import deque
from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
PORTAL_DIR = ROOT / "assets" / "portal"
FRAME_PATH = PORTAL_DIR / "red-blue-square-portal-frame-v2.png"
FRAMES_DIR = PORTAL_DIR / "animation_frames"
SHEET_PATH = PORTAL_DIR / "red-blue-square-portal-active-spritesheet.png"
PREVIEW_PATH = PORTAL_DIR / "red-blue-square-portal-active-preview.gif"

FRAME_COUNT = 12
KEY_STATE_COUNT = 3
PATH_COUNT = 4
POINT_COUNT = 6
SCALE = 3
LINE_WIDTH = 13
RED = (240, 24, 24, 255)
BLUE = (18, 100, 214, 255)


def enclosed_transparent_mask(frame: Image.Image) -> tuple[Image.Image, tuple[int, int, int, int]]:
    """Flood-fill the transparent component containing the frame center."""
    alpha = frame.getchannel("A")
    width, height = frame.size
    start = (width // 2, height // 2)
    if alpha.getpixel(start) > 24:
        raise RuntimeError("Portal center is not transparent; cannot locate opening.")

    seen = bytearray(width * height)
    queue: deque[tuple[int, int]] = deque([start])
    seen[start[1] * width + start[0]] = 1
    points: list[tuple[int, int]] = []
    min_x = max_x = start[0]
    min_y = max_y = start[1]

    while queue:
        x, y = queue.popleft()
        points.append((x, y))
        min_x = min(min_x, x)
        max_x = max(max_x, x)
        min_y = min(min_y, y)
        max_y = max(max_y, y)
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if nx < 0 or ny < 0 or nx >= width or ny >= height:
                continue
            idx = ny * width + nx
            if seen[idx] or alpha.getpixel((nx, ny)) > 24:
                continue
            seen[idx] = 1
            queue.append((nx, ny))

    mask = Image.new("L", frame.size, 0)
    mask.putdata([255 if value else 0 for value in seen])
    return mask, (min_x, min_y, max_x + 1, max_y + 1)


def make_key_state(seed: int, bounds: tuple[int, int, int, int]) -> list[dict[str, object]]:
    rng = random.Random(seed)
    left, top, right, bottom = bounds
    pad_x = max(18, int((right - left) * 0.035))
    pad_y = max(18, int((bottom - top) * 0.035))
    usable_left, usable_right = left - pad_x, right + pad_x
    usable_top, usable_bottom = top - pad_y, bottom + pad_y
    paths: list[dict[str, object]] = []

    for path_index in range(PATH_COUNT):
        horizontal = path_index % 2 == 0
        points: list[tuple[float, float]] = []
        offsets: list[float] = []
        for point_index in range(POINT_COUNT):
            progress = point_index / (POINT_COUNT - 1)
            if horizontal:
                x = usable_left + (usable_right - usable_left) * progress
                y = rng.uniform(top + 45, bottom - 45)
            else:
                x = rng.uniform(left + 45, right - 45)
                y = usable_top + (usable_bottom - usable_top) * progress
            # Snap some anchors to a coarse grid so straight sections retain a
            # geometric character while neighboring segments can still bend.
            if (point_index + path_index + seed) % 3 == 0:
                x = round(x / 24.0) * 24.0
                y = round(y / 24.0) * 24.0
            points.append((x, y))
            offsets.append(rng.uniform(-72.0, 72.0))
        paths.append({"points": points, "offsets": offsets})
    return paths


def smoothstep(value: float) -> float:
    return value * value * (3.0 - 2.0 * value)


def interpolate_state(
    states: list[list[dict[str, object]]], frame_index: int
) -> list[dict[str, object]]:
    phase = frame_index / FRAME_COUNT * KEY_STATE_COUNT
    state_index = int(math.floor(phase)) % KEY_STATE_COUNT
    next_index = (state_index + 1) % KEY_STATE_COUNT
    amount = smoothstep(phase - math.floor(phase))
    result: list[dict[str, object]] = []

    for path_index in range(PATH_COUNT):
        current = states[state_index][path_index]
        following = states[next_index][path_index]
        current_points = current["points"]
        next_points = following["points"]
        current_offsets = current["offsets"]
        next_offsets = following["offsets"]
        points = [
            (
                a[0] + (b[0] - a[0]) * amount,
                a[1] + (b[1] - a[1]) * amount,
            )
            for a, b in zip(current_points, next_points)
        ]
        offsets = [
            a + (b - a) * amount for a, b in zip(current_offsets, next_offsets)
        ]
        result.append({"points": points, "offsets": offsets})
    return result


def sampled_path(path: dict[str, object], path_index: int) -> list[tuple[float, float]]:
    points = path["points"]
    offsets = path["offsets"]
    sampled: list[tuple[float, float]] = []

    for segment_index, (start, end) in enumerate(zip(points, points[1:])):
        # Alternating straight and quadratic sections makes each strand feel
        # partly geometric and partly alive.
        curved = (segment_index + path_index) % 3 != 0
        steps = 18 if curved else 3
        dx = end[0] - start[0]
        dy = end[1] - start[1]
        length = max(1.0, math.hypot(dx, dy))
        perpendicular = (-dy / length, dx / length)
        offset = offsets[segment_index]
        control = (
            (start[0] + end[0]) * 0.5 + perpendicular[0] * offset,
            (start[1] + end[1]) * 0.5 + perpendicular[1] * offset,
        )
        for step in range(steps):
            t = step / steps
            if curved:
                inv = 1.0 - t
                x = inv * inv * start[0] + 2 * inv * t * control[0] + t * t * end[0]
                y = inv * inv * start[1] + 2 * inv * t * control[1] + t * t * end[1]
            else:
                x = start[0] + dx * t
                y = start[1] + dy * t
            sampled.append((x, y))
    sampled.append(points[-1])
    return sampled


def render_frame(
    frame: Image.Image,
    opening_mask: Image.Image,
    paths: list[dict[str, object]],
) -> Image.Image:
    width, height = frame.size
    high_size = (width * SCALE, height * SCALE)
    line_layer = Image.new("RGBA", high_size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(line_layer)

    for path_index, path in enumerate(paths):
        color = RED if path_index % 2 == 0 else BLUE
        samples = sampled_path(path, path_index)
        high_samples = [(round(x * SCALE), round(y * SCALE)) for x, y in samples]
        draw.line(high_samples, fill=color, width=LINE_WIDTH * SCALE, joint="curve")

    line_layer = line_layer.resize(frame.size, Image.Resampling.LANCZOS)
    alpha = line_layer.getchannel("A")
    clipped_alpha = Image.new("L", frame.size, 0)
    alpha_pixels = alpha.load()
    mask_pixels = opening_mask.load()
    clipped_pixels = clipped_alpha.load()
    for y in range(height):
        for x in range(width):
            clipped_pixels[x, y] = min(alpha_pixels[x, y], mask_pixels[x, y])
    line_layer.putalpha(clipped_alpha)

    result = Image.new("RGBA", frame.size, (0, 0, 0, 0))
    result.alpha_composite(line_layer)
    result.alpha_composite(frame)
    return result


def main() -> None:
    frame = Image.open(FRAME_PATH).convert("RGBA")
    opening_mask, bounds = enclosed_transparent_mask(frame)
    states = [make_key_state(7103 + index * 997, bounds) for index in range(KEY_STATE_COUNT)]

    FRAMES_DIR.mkdir(parents=True, exist_ok=True)
    frames: list[Image.Image] = []
    for frame_index in range(FRAME_COUNT):
        paths = interpolate_state(states, frame_index)
        rendered = render_frame(frame, opening_mask, paths)
        rendered.save(FRAMES_DIR / f"portal-active-{frame_index:02d}.png")
        frames.append(rendered)

    columns = 4
    rows = math.ceil(FRAME_COUNT / columns)
    sheet = Image.new("RGBA", (frame.width * columns, frame.height * rows), (0, 0, 0, 0))
    for index, rendered in enumerate(frames):
        x = (index % columns) * frame.width
        y = (index // columns) * frame.height
        sheet.alpha_composite(rendered, (x, y))
    sheet.save(SHEET_PATH)

    frames[0].save(
        PREVIEW_PATH,
        save_all=True,
        append_images=frames[1:],
        duration=110,
        loop=0,
        disposal=2,
        transparency=0,
    )

    print(f"Opening bounds: {bounds}")
    print(f"Frames: {FRAME_COUNT} at {frame.size[0]}x{frame.size[1]}")
    print(f"Sprite sheet: {SHEET_PATH}")
    print(f"Preview: {PREVIEW_PATH}")


if __name__ == "__main__":
    main()
