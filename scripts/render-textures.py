#!/usr/bin/env python3
import subprocess
import sys
import tempfile
from pathlib import Path

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "textures" / "source"
OUTPUT = ROOT / "textures" / "rendered"
SCALES = (1, 2)

WEAVE_STRIPE = "transparent, transparent 1.5px, rgba(120, 90, 40, 0.08) 2px, rgba(120, 90, 40, 0.08) 3.5px, transparent 4px"


def svg(name):
    return f"url('{(SOURCE / name).as_uri()}')"


LAYERS = {
    "classic-matte-grain": (500, 500, svg("classic-matte-grain.svg")),
    "whisper-weave": (
        1000,
        1000,
        f"repeating-linear-gradient(45deg, {WEAVE_STRIPE}), "
        f"repeating-linear-gradient(-45deg, {WEAVE_STRIPE}), "
        f"{svg('whisper-weave-grain.svg')}",
    ),
    "sunbaked-parchment-light": (2400, 1350, svg("sunbaked-parchment-light.svg")),
    "sunbaked-parchment-dark": (2400, 1350, svg("sunbaked-parchment-dark.svg")),
    "saddle-linen-light": (500, 500, svg("saddle-linen-light.svg")),
    "saddle-linen-dark": (500, 500, svg("saddle-linen-dark.svg")),
    "painter-press-light": (600, 600, svg("painter-press-light.svg")),
    "painter-press-dark": (600, 600, svg("painter-press-dark.svg")),
    "mulberry-veil-fibers": (500, 500, svg("mulberry-veil-fibers.svg")),
    "mulberry-veil-streaks": (900, 900, svg("mulberry-veil-streaks.svg")),
    "vellum-mist-light": (800, 800, svg("vellum-mist-light.svg")),
    "vellum-mist-dark": (800, 800, svg("vellum-mist-dark.svg")),
    "monastic-felt-light": (400, 400, svg("monastic-felt-light.svg")),
    "monastic-felt-dark": (400, 400, svg("monastic-felt-dark.svg")),
    "carbon-ledger-light": (500, 500, svg("carbon-ledger-light.svg")),
    "carbon-ledger-dark": (500, 500, svg("carbon-ledger-dark.svg")),
    "pool-caustics-light": (1920, 1080, svg("pool-caustics-light.svg")),
    "pool-caustics-dark": (1920, 1080, svg("pool-caustics-dark.svg")),
}

PAGE = """<!doctype html>
<html><body style="margin:0;background:transparent">
<div style="width:{w}px;height:{h}px;background-image:{images};background-size:100% 100%"></div>
</body></html>"""


def render(name, width, height, images, scale, workdir):
    page = workdir / f"{name}.html"
    page.write_text(PAGE.format(w=width, h=height, images=images))
    suffix = "" if scale == 1 else f"@{scale}x"
    target = OUTPUT / f"{name}{suffix}.png"
    subprocess.run(
        [
            CHROME,
            "--headless=new",
            "--disable-gpu",
            "--hide-scrollbars",
            "--allow-file-access-from-files",
            "--default-background-color=00000000",
            f"--force-device-scale-factor={scale}",
            f"--window-size={width},{height}",
            f"--screenshot={target}",
            page.as_uri(),
        ],
        check=True,
        capture_output=True,
    )
    print(target.relative_to(ROOT))


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    only = set(sys.argv[1:])
    with tempfile.TemporaryDirectory() as tmp:
        for name, (width, height, images) in LAYERS.items():
            if only and name not in only:
                continue
            for scale in SCALES:
                render(name, width, height, images, scale, Path(tmp))


if __name__ == "__main__":
    main()
