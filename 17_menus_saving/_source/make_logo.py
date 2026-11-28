"""Builds the menu logo of Snake from the Kenney tile sheet (run with: python3 make_logo.py, needs Pillow).
Three golden body blocks, the brown head and a heart, copied tile by tile, 2 pixels apart."""
from PIL import Image

SHEET = Image.open("../assets/tilemap_packed.png").convert("RGBA")
TILE = 18


def tile(column, row):
    return SHEET.crop((column * TILE, row * TILE, (column + 1) * TILE, (row + 1) * TILE))


# (column, row) of each tile in the sheet, from left to right
pieces = [(9, 0), (9, 0), (9, 0), (11, 1), None, (4, 2)]
logo = Image.new("RGBA", (len(pieces) * (TILE + 2) - 2, TILE), (0, 0, 0, 0))
for i, piece in enumerate(pieces):
    if piece is not None:
        logo.alpha_composite(tile(*piece), (i * (TILE + 2), 0))
logo.save("../assets/logo.png")
print("logo ok")
