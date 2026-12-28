"""What walks outside, for the game: the stray, the shimmer, the shardback and the Tall One, drawn by
future.py. Each keeps the name the game first gave it (sweeper, moth, ram, clock), since saves count by it."""
import json
import sys
from px import *
import future as fu

SMALL = 0.84                                              # a shardback as wide as the ground it fills


def sets():
    back = lambda k, mode="walk": fu.shardback(k, mode, SMALL, False)
    return {
        "sweeper": [fu.stray(k) for k in range(4)] + [fu.stray(0, "crouch"), fu.stray(0, "leap"), fu.stray(0, "run"), fu.stray(1, "run")],
        "moth": [fu.shimmer(k) for k in range(4)] + [fu.shimmer(0, True), fu.shimmer(2, True)],
        "ram": [back(k) for k in range(4)] + [back(0, "wind"), back(1, "wind")] + [back(k, "rush") for k in range(4)] + [back(0, "daze")],
        "clock": [fu.tall_one(k) for k in range(4)] + [fu.tall_one(0, "stomp_up"), fu.tall_one(0, "stomp"), fu.tall_one(0, "gaze"), fu.tall_one(1, "gaze"), fu.tall_one(0, "wound"), fu.tall_one(0, "dead")],
    }


FEET = {"sweeper": (32, 50), "moth": (22, 34), "ram": (round(49 * SMALL), round(66 * SMALL)), "clock": (75, 184)}

if __name__ == "__main__":
    all_ = sets()
    info = {}
    for n, fr in all_.items():
        strip(fr, fr[0].w, fr[0].h).save("foes/" + n)
        info[n] = {"size": [fr[0].w, fr[0].h], "foot": list(FEET[n]), "frames": len(fr)}
    json.dump(info, open(os.path.join(ART, "foes", "foes.json"), "w"), indent=1)
    if len(sys.argv) > 1:
        big = Image.new("RGB", (1560, 1240), (96, 92, 90))
        y = 4
        for n, fr in all_.items():
            z = 3 if n != "clock" else 2
            x, row = 4, 0
            for f in fr:
                im = f.im.resize((f.w * z, f.h * z), 0)
                if x + im.width > 1556:
                    x, y = 4, y + im.height + 2
                big.paste(im, (x, y), im)
                x += im.width + 2
                row = im.height
            y += row + 4
        big.save(sys.argv[1])
