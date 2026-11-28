"""Builds the two small images of the Space Shooter that are not in the Kenney pack.
The ships, bullets, explosions and ground tiles are used directly from
assets/images/ships_packed.png and assets/images/tiles_packed.png (Kenney Pixel Shmup, CC0).
Run from this folder:  python3 make_sprites.py   (needs Pillow)"""
from PIL import Image

TILE = 16
COLUMNS = 12
sheet = Image.open("../assets/images/tiles_packed.png").convert("RGBA")


def tile(index):
    x = (index % COLUMNS) * TILE
    y = (index // COLUMNS) * TILE
    return sheet.crop((x, y, x + TILE, y + TILE))


# pixel_digits.png: the characters "0123456789x" in one row, one cell of 13x16 pixels each.
# Godot imports it as an image font (Import dock > Import As: Font Data (Image Font)).
CHARS = [19, 20, 21, 22, 23, 31, 32, 33, 34, 35, 10]  # tile numbers of 0-9 and x
CELL = 13
strip = Image.new("RGBA", (CELL * len(CHARS), TILE), (0, 0, 0, 0))
for i, index in enumerate(CHARS):
    glyph = tile(index).crop((2, 0, 14, TILE))  # the glyphs are 12 pixels wide
    strip.paste(glyph, (i * CELL, 0))
strip.save("../assets/images/pixel_digits.png")

# particle.png: one white pixel scaled to 2x2, tinted by the particle systems.
Image.new("RGBA", (2, 2), (255, 255, 255, 255)).save("../assets/images/particle.png")
print("done")
