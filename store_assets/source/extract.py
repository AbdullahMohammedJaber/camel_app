import sys
from PIL import Image, ImageOps

src, out_dir = sys.argv[1], sys.argv[2]
img = Image.open(src).convert("L")
# Darkness -> alpha. Background is ivory (~248), silhouette is black.
# The faint inner frame (~240) is cut by the threshold.
def to_alpha(v):
    d = 255 - v
    if d < 40:
        return 0
    return min(255, int((d - 40) * 255 / 160))

alpha = img.point(to_alpha)
bbox = alpha.getbbox()
alpha = alpha.crop(bbox)
print("bbox", bbox, alpha.size)

def tinted(hex_color, a):
    r, g, b = int(hex_color[1:3], 16), int(hex_color[3:5], 16), int(hex_color[5:7], 16)
    im = Image.new("RGBA", a.size, (r, g, b, 255))
    im.putalpha(a)
    return im

# Version without the ground line, to sit on a dune.
na = alpha.crop((0, 0, alpha.size[0], alpha.size[1] - 6))
na = na.crop(na.getbbox())
tinted("#3A2F23", na).save(f"{out_dir}/mark_brown_noline.png")
tinted("#FAF7F2", na).save(f"{out_dir}/mark_ivory_noline.png")
tinted("#3A2F23", alpha).save(f"{out_dir}/mark_brown.png")
tinted("#FAF7F2", alpha).save(f"{out_dir}/mark_ivory.png")
tinted("#B89C74", alpha).save(f"{out_dir}/mark_tan.png")

# Camel alone (right part of the artwork, below the fronds).
w, h = alpha.size
camel = alpha.crop((int(w * 0.562), int(h * 0.55), w, h - 5))
camel.paste(0, (0, int(camel.size[1] * 0.75), 20, camel.size[1]))
cb = camel.getbbox()
camel = camel.crop(cb)
print("camel", camel.size)
tinted("#3A2F23", camel).save(f"{out_dir}/camel_brown.png")
tinted("#FAF7F2", camel).save(f"{out_dir}/camel_ivory.png")
tinted("#B89C74", camel).save(f"{out_dir}/camel_tan.png")

