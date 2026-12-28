"""Small deterministic drawing primitives for the audit figure."""

from html import escape

INK = "#19334a"
SEA = "#087368"
RUST = "#af4121"
LIGHT = "#e8eff4"
MUTED = "#486072"


def start(width, height, title, description):
    print(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}" role="img" aria-labelledby="title desc">'
    )
    print(
        f'<title id="title">{escape(title)}</title><desc id="desc">{escape(description)}</desc>'
    )
    box(0, 0, width, height, "#ffffff")


def box(x, y, w, h, color, r=0):
    print(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{color}"/>')


def label(x, y, text, size=17, color=INK, align="middle", bold=False):
    weight = 700 if bold else 400
    print(
        f'<text x="{x}" y="{y}" text-anchor="{align}" fill="{color}" '
        f'font-family="DejaVu Sans, sans-serif" font-size="{size}" font-weight="{weight}">'
        f"{escape(str(text))}</text>"
    )


def line(x, y, u, v, color=INK, width=2):
    print(
        f'<line x1="{x}" y1="{y}" x2="{u}" y2="{v}" stroke="{color}" stroke-width="{width}"/>'
    )


def finish():
    print("</svg>")
