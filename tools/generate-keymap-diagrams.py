"""Generate Corne layer diagrams with Latin American Spanish key legends."""

import json
import re
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parents[1]
VIAL = ROOT / "crkbd/keymaps/vial"
LAYOUT = "LAYOUT_split_3x6_3"
UNIT = 72

LABELS = {
    "KC_TAB": "Tab", "KC_BSPC": "Bksp", "KC_DEL": "Del", "KC_ESC": "Esc",
    "KC_LSFT": "Shift", "KC_LCTL": "Ctrl", "KC_LALT": "Alt",
    "KC_SPC": "Space", "KC_ENT": "Enter", "TL_LOWR": "Lower", "TL_UPPR": "Raise",
    "KC_RSFT": "Shift", "KC_LGUI": "GUI", "KC_CAPS": "Caps", "KC_APP": "Menu",
    "KC_NUM": "Num", "KC_PSCR": "PrtSc", "RGB_TOG": "RGB",
    "KC_LEFT": "←", "KC_DOWN": "↓", "KC_UP": "↑", "KC_RGHT": "→",
    "KC_HOME": "Home", "KC_PGDN": "PgDn", "KC_PGUP": "PgUp", "KC_END": "End",
    "KC_SCLN": "Ñ", "KC_LBRC": "´", "KC_COMM": ",", "KC_DOT": ".", "KC_SLSH": "-",
    "KC_MINS": "'", "KC_EQL": "¿", "KC_QUOT": "{", "KC_BSLS": "}",
    "KC_NUBS": "<", "KC_GRV": "|", "KC_RBRC": "+",
    "LSFT(KC_NUBS)": ">", "RSFT(KC_MINS)": "?", "RALT(KC_BSLS)": "`",
    "RALT(KC_MINS)": "\\", "RALT(KC_RBRC)": "~", "RALT(KC_QUOT)": "^",
    "RALT(KC_GRV)": "¬", "XXXXXXX": "",
}

KEYPAD = {
    **{f"KC_KP_{n}": str(n) for n in range(10)},
    "KC_PSLS": "/", "KC_PAST": "*", "KC_PMNS": "-", "KC_PPLS": "+",
    "KC_PENT": "Enter", "KC_PCMM": ",", "KC_PDOT": ".",
}

LAYERS = [
    ("base", (), "Mantén presionada la tecla Lower o Raise para activar la capa correspondiente. "
     "Mantén ambas presionadas al mismo tiempo para activar la capa Adjust."),
    ("Lower", ("TL_LOWR",), "Mantén presionada Lower para acceder a los números y las teclas de navegación."),
    ("Raise", ("TL_UPPR",), "Mantén presionada Raise para acceder a las teclas de función y los símbolos. "
     "Los acentos grave y circunflejo son teclas muertas."),
    ("Adjust", ("TL_LOWR", "TL_UPPR"), "Mantén presionadas Lower y Raise al mismo tiempo. "
     "KP identifica el teclado numérico. La coma y el punto indican los códigos físicos del teclado numérico."),
]


def assignments():
    keyboard = json.loads((ROOT / "crkbd/r2g/keyboard.json").read_text(encoding="utf-8"))
    layout = keyboard["layouts"][LAYOUT]["layout"]
    source = re.sub(r"//.*", "", (VIAL / "keymap.c").read_text(encoding="utf-8"))
    aliases = dict(re.findall(r"#define\s+(KC_\w+)\s+(\S+)", source))
    layers = []
    for index in range(len(LAYERS)):
        layer = re.search(rf"\[{index}\]\s*=\s*{LAYOUT}\s*\(([^()]*)\)", source)
        if not layer:
            raise ValueError(f"Expected layer {index} with simple keycodes or aliases")
        codes = map(str.strip, layer[1].strip().rstrip(",").split(","))
        layers.append({tuple(key["matrix"]): aliases.get(code, code)
                       for key, code in zip(layout, codes, strict=True)})
    return layers


def positions():
    vial = json.loads((VIAL / "vial.json").read_text(encoding="utf-8"))
    y = rx = ry = angle = 0
    for row in vial["layouts"]["keymap"]:
        x = rx
        height = 1
        for item in row:
            if isinstance(item, dict):
                if "r" in item:
                    angle = item["r"]
                    x = rx = item.get("rx", rx)
                    y = ry = item.get("ry", ry)
                x += item.get("x", 0)
                y += item.get("y", 0)
                height = item.get("h", 1)
            else:
                matrix = tuple(map(int, item.split(",")))
                yield matrix, x, y, height, angle, rx, ry
                x += 1
                height = 1
        y += 1


def keycap(code, base, held, x, y, height, angle, rx, ry):
    transparent = code == "_______"
    if transparent:
        code = base
    if code in KEYPAD:
        label = KEYPAD[code]
    elif re.fullmatch(r"KC_([A-Z0-9]|F\d+)", code):
        label = code[3:]
    else:
        label = LABELS[code]
    face, edge = "#ffffff", "#c6cfdd"
    if code == "XXXXXXX":
        face, edge = "#dbe1e9", "#c6cfdd"
    elif code in ("KC_LSFT", "KC_RSFT", "KC_LCTL", "KC_LALT", "KC_LGUI"):
        face, edge = "#ffdaea", "#dfabc2"
    elif code in ("TL_LOWR", "TL_UPPR"):
        face, edge = "#cdeaff", "#97bfdf"

    transform = f"translate({(x + 0.5) * UNIT:g} {(y + height / 2) * UNIT:g})"
    if angle:
        transform = f"rotate({angle} {rx * UNIT:g} {ry * UNIT:g}) {transform}"
    h = height * UNIT - 12
    size = 24 if len(label) == 1 else 16 if len(label) < 5 else 14
    baseline = {"´": 16, "`": 16, "'": 14, "^": 13, ".": 0, ",": 0}.get(label, round(size * 0.35))
    legend = ""
    if code in KEYPAD:
        legend = ('<text y="-12" font-size="11" fill="#42648a">KP</text>'
                  f'<text y="{baseline + 8}" font-size="{size}">{escape(label)}</text>')
    elif transparent:
        active = code in held
        face = "#256394" if active else "#cdeaff"
        ink = "#ffffff" if active else "#256394"
        marker = '<path d="M-6 10L0 16L6 10" fill="none" stroke="white" stroke-width="3"/>' if active else ""
        legend = f'''<g fill="{ink}">
      <rect x="-28" y="-29" width="56" height="54" rx="7" fill="none" stroke="{ink}" stroke-dasharray="4 3"/>
      <text y="{-1 if active else 3}" font-size="13">{escape(label)}</text>{marker}
    </g>'''
    elif label:
        legend = f'<text y="{baseline - 2}" font-size="{size}">{escape(label)}</text>'
    if legend:
        legend = "\n    " + legend
    return f'''  <g transform="{transform}">
    <rect x="-31" y="{1 - h / 2:g}" width="62" height="{h:g}" rx="10" fill="{edge}"/>
    <rect x="-31" y="{-2 - h / 2:g}" width="62" height="{h:g}" rx="10" fill="{face}" stroke="{edge}"/>{legend}
  </g>'''


# Trace the left shell in the same coordinate system as the Vial keycaps.
CASE = (
    "M28 114 Q28 90 52 90 H161 C182 90 180 72 201 72 H239 "
    "C257 72 257 63 275 63 H301 C319 63 319 72 337 72 H383 "
    "C401 72 401 81 419 81 H452 Q476 81 476 105 V274 "
    "Q476 290 490 298 L539 326 Q560 338 548 359 L507 430 "
    "Q495 451 474 439 L423 410 Q412 404 400 401 L357 390 "
    "Q346 387 335 387 H304 Q280 387 280 363 V319 Q280 304 265 304 "
    "H201 C180 304 182 322 161 322 H52 Q28 322 28 298 Z"
)


def layer_guide():
    return '''  <g stroke="#3786c6" stroke-width="2.5" stroke-linecap="round" fill="none">
    <circle cx="401" cy="368" r="3" fill="#3786c6"/>
    <circle cx="787" cy="368" r="3" fill="#3786c6"/>
    <path d="M401 368V450 Q401 466 417 466 H771 Q787 466 787 450 V368"/>
    <path d="M594 466V504 M586 496L594 504L602 496"/>
    <circle cx="594" cy="466" r="14" fill="#e0f1ff"/>
    <path d="M588 466H600 M594 460V472" stroke="#205784"/>
  </g>
  <rect x="536" y="514" width="116" height="40" rx="20" fill="#e0f1ff" stroke="#97bfdf"/>
  <text x="594" y="541" font-size="20" fill="#194c76">Adjust</text>'''


def diagram(index, keys):
    name, _, description = LAYERS[index]
    height = 539 if index == 0 else 422
    svg = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="{height}" viewBox="-6 42 1200 {height}"',
        '     role="img" aria-labelledby="title" aria-describedby="description" lang="es"',
        '     font-family="DejaVu Sans, sans-serif" font-weight="bold" text-anchor="middle" fill="#202d43">',
        f'  <title id="title">Corne: capa {escape(name)}</title>',
        f'  <desc id="description">{escape(description)}</desc>',
        '  <g fill="#edf1f6" stroke="#c6cfdd" stroke-width="1.5">',
        f'    <path d="{CASE}"/>',
        f'    <path transform="translate(1188 0) scale(-1 1)" d="{CASE}"/>',
        '  </g>',
        *keys,
    ]
    if index == 0:
        svg.append(layer_guide())
    return ("\n".join(svg) + "\n</svg>\n").encode()


def main():
    layers = assignments()
    layout = list(positions())
    if len(layout) != 42 or {matrix for matrix, *_ in layout} != layers[0].keys():
        raise ValueError("Expected 42 matching QMK and Vial positions")
    output = ROOT / "docs"
    output.mkdir(exist_ok=True)
    for index, codes in enumerate(layers):
        held = LAYERS[index][1]
        keys = [keycap(codes[matrix], layers[0][matrix], held, *geometry)
                for matrix, *geometry in layout]
        (output / f"layer-{index}.svg").write_bytes(diagram(index, keys))


if __name__ == "__main__":
    main()
