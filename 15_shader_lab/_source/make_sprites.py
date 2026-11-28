"""Builds the images of the Shader Lab from single Kenney tiles (CC0) kept in _source/kenney/:
Pixel Platformer (character, coin, water, background) and Pixel Shmup (ship).
Run from this folder:  python3 make_sprites.py   (needs Pillow)"""
from PIL import Image

PAD = 2  # transparent border, so the outline shader has room to draw


def padded(path, out):
    tile = Image.open(path).convert("RGBA")
    image = Image.new("RGBA", (tile.width + PAD * 2, tile.height + PAD * 2), (0, 0, 0, 0))
    image.paste(tile, (PAD, PAD))
    image.save(out)


padded("kenney/ship_0000.png", "../assets/images/ship.png")        # 36 x 36
padded("kenney/character_0000.png", "../assets/images/hero.png")   # 28 x 28
padded("kenney/tile_0151.png", "../assets/images/coin.png")        # 22 x 22

# background.png: the first panel of the backgrounds sheet (96 x 72, sky, clouds and hills)
# in a 96 x 180 image: sky color above it, hill color below it. It repeats sideways.
sheet = Image.open("kenney/tilemap-backgrounds_packed.png").convert("RGBA")
panel = sheet.crop((0, 0, 96, 72))
background = Image.new("RGBA", (96, 180), panel.getpixel((0, 0)))
background.paste(panel.getpixel((0, 71)), (0, 84 + 72, 96, 180))
background.paste(panel, (0, 84))
background.save("../assets/images/background.png")

# water.png: a strip 320 pixels wide, a row of surface tiles over a row of deep water,
# with 4 transparent pixels on top where the waves can rise.
surface = Image.open("kenney/tile_0033.png").convert("RGBA")
deep = Image.open("kenney/tile_0073.png").convert("RGBA")
water = Image.new("RGBA", (320, 4 + 36), (0, 0, 0, 0))
for x in range(0, 320, 18):
    water.paste(surface, (x, 4))
    water.paste(deep, (x, 22))
water.save("../assets/images/water.png")
print("done")
