"""Puts the pictures together the way the game does, to look at them beside the user's pictures."""
import json
from px import *
from PIL import Image as I


def street(name):
    c = Cv(1920, 560); c.blit(I.open(ART + "/street.png").convert("RGBA"), 0, 0)
    P = json.load(open(ART + "/props.json"))
    o = 640
    for (n, x, y) in (("bin", o + 625, 253), ("boards", o + 507, 252), ("lamp_a", o + 172, 271), ("lamp_b", o + 401, 272), ("lamp_c", o + 528, 272), ("planks", o + 547, 290), ("tram", o + 306, 345), ("lamp_d", o + 23, 352)):
        im = I.open(ART + "/props/" + n + ".png").convert("RGBA")
        f = P[n]["foot"]; c.blit(im, x - f[0], y - f[1])
    c.im.save(name)


if __name__ == "__main__":
    street(sys.argv[1]) if (sys := __import__("sys")) else None
