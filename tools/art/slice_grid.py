#!/usr/bin/env python3
"""Slice 2x2 (4-frame) or 2x3 (6-frame) white-background sprite grids into
lossless transparent RGBA strips and pack 5-direction sheets (S, SW, W, NW, N).
"""

import os
import sys
from collections import deque
from PIL import Image, ImageOps


def remove_white_bg(img: Image.Image) -> Image.Image:
    """Flood-fill solid pure white (#FFFFFF) background and de-fringe 1px edges."""
    img = img.convert("RGBA")
    w, h = img.size
    px = img.load()

    def is_white_bg(r: int, g: int, b: int) -> bool:
        return r >= 242 and g >= 242 and b >= 242 and (max(r, g, b) - min(r, g, b)) <= 14

    bg = [[False] * w for _ in range(h)]
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_white_bg(*px[x, y][:3]):
                bg[y][x] = True
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if not bg[y][x] and is_white_bg(*px[x, y][:3]):
                bg[y][x] = True
                q.append((x, y))

    while q:
        cx, cy = q.popleft()
        for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
            if 0 <= nx < w and 0 <= ny < h and not bg[ny][nx] and is_white_bg(*px[nx, ny][:3]):
                bg[ny][nx] = True
                q.append((nx, ny))

    vis = [[bg[y][x] for x in range(w)] for y in range(h)]
    for y in range(h):
        for x in range(w):
            if not vis[y][x] and is_white_bg(*px[x, y][:3]):
                comp = []
                cq = deque([(x, y)])
                vis[y][x] = True
                while cq:
                    cx, cy = cq.popleft()
                    comp.append((cx, cy))
                    for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                        if 0 <= nx < w and 0 <= ny < h and not vis[ny][nx] and is_white_bg(*px[nx, ny][:3]):
                            vis[ny][nx] = True
                            cq.append((nx, ny))
                if len(comp) >= 8:
                    for cx, cy in comp:
                        bg[cy][cx] = True

    out = img.copy()
    opx = out.load()
    for y in range(h):
        for x in range(w):
            if bg[y][x]:
                opx[x, y] = (0, 0, 0, 0)

    for y in range(1, h - 1):
        for x in range(1, w - 1):
            if not bg[y][x] and any(bg[ny][nx] for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))):
                r, g, b, _ = opx[x, y]
                lum = (r + g + b) / 3.0
                if lum > 175 and (max(r, g, b) - min(r, g, b)) < 25:
                    alpha = int(max(0, min(255, (255 - lum) * 3.0)))
                    opx[x, y] = (max(0, r - 40), max(0, g - 40), max(0, b - 40), alpha)

    return out


def slice_grid_to_strip(
    src_path: str,
    out_path: str,
    rows: int = 2,
    cols: int = 3,
    mirror_out_path: str | None = None,
    cell_size: int = 128,
    foot_y: int = 120,
) -> None:
    """Slice a rows x cols sprite grid into a horizontal strip with unified scale & ground pivot."""
    img = remove_white_bg(Image.open(src_path))
    w, h = img.size
    cell_w = w // cols
    cell_h = h // rows

    fgs = []
    for row in range(rows):
        for col in range(cols):
            x0, y0 = col * cell_w, row * cell_h
            x1 = (col + 1) * cell_w if col < cols - 1 else w
            y1 = (row + 1) * cell_h if row < rows - 1 else h
            cell = img.crop((x0, y0, x1, y1))
            bbox = cell.getbbox()
            fgs.append(cell.crop(bbox) if bbox else None)

    valid = [f for f in fgs if f is not None]
    if not valid:
        raise RuntimeError(f"No foreground pixels found in {src_path}")

    max_h = max(f.height for f in valid)
    max_w = max(f.width for f in valid)
    pad = max(12, cell_size // 8)
    scale = min((cell_size - pad) / max_w, (foot_y - max(8, cell_size // 16)) / max_h)

    total_frames = rows * cols
    strip = Image.new("RGBA", (cell_size * total_frames, cell_size), (0, 0, 0, 0))
    mirror_strip = Image.new("RGBA", (cell_size * total_frames, cell_size), (0, 0, 0, 0)) if mirror_out_path else None

    for idx, fg in enumerate(fgs):
        if fg is None:
            continue
        nw = max(1, int(round(fg.width * scale)))
        nh = max(1, int(round(fg.height * scale)))
        fg_r = fg.resize((nw, nh), Image.Resampling.LANCZOS)
        px_x = idx * cell_size + (cell_size - nw) // 2
        px_y = foot_y - nh
        strip.paste(fg_r, (px_x, px_y), fg_r)
        if mirror_strip is not None:
            fg_m = ImageOps.mirror(fg_r)
            mirror_strip.paste(fg_m, (px_x, px_y), fg_m)

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    strip.save(out_path, optimize=True)
    print(f"Saved {out_path} ({strip.size})")
    if mirror_strip is not None and mirror_out_path:
        os.makedirs(os.path.dirname(mirror_out_path), exist_ok=True)
        mirror_strip.save(mirror_out_path, optimize=True)
        print(f"Saved {mirror_out_path} ({mirror_strip.size})")


def pack_5dir_sheet(folder: str, prefix: str, out_name: str, frames: int, cell_size: int = 128) -> None:
    """Pack s, sw, w, nw, n horizontal strips in `folder` into a 5-row sheet and clean temp strips."""
    dirs = ["s", "sw", "w", "nw", "n"]
    sheet = Image.new("RGBA", (cell_size * frames, cell_size * 5), (0, 0, 0, 0))
    for r, d in enumerate(dirs):
        strip = Image.open(os.path.join(folder, f"{prefix}_{d}.png"))
        sheet.paste(strip, (0, r * cell_size))
    out_path = os.path.join(folder, out_name)
    sheet.save(out_path, optimize=True)
    print(f"Packed {out_path} ({sheet.size}, {os.path.getsize(out_path) / 1024:.1f} KB)")


if __name__ == "__main__":
    # Usage:
    #   python tools/art/slice_grid.py <src_img> <out_strip> <rows> <cols> [cell_size=128] [mirror_out_strip]
    src = sys.argv[1]
    out = sys.argv[2]
    rows = int(sys.argv[3])
    cols = int(sys.argv[4])
    cell_size = int(sys.argv[5]) if len(sys.argv) > 5 else 128
    mirror_out = sys.argv[6] if len(sys.argv) > 6 else None
    foot_y = int(round(cell_size * 0.9375))
    slice_grid_to_strip(src, out, rows=rows, cols=cols, mirror_out_path=mirror_out, cell_size=cell_size, foot_y=foot_y)
