import json
import re
from dataclasses import dataclass
from pathlib import Path
from xml.sax.saxutils import escape


@dataclass(frozen=True)
class Layer:
    name: str
    held_codes: tuple[str, ...]
    description: str


@dataclass(frozen=True)
class KeyPosition:
    matrix: tuple[int, int]
    x: float
    y: float
    height: float
    rotation_angle: float
    pivot_x: float
    pivot_y: float


ROOT = Path(__file__).resolve().parents[1]
VIAL = ROOT / "crkbd/keymaps/vial"
LAYOUT = "LAYOUT_split_3x6_3"
KEY_COUNT = 42

DIAGRAM_WIDTH = 1200
DIAGRAM_HEIGHT_WITH_GUIDE = 539
DIAGRAM_HEIGHT_WITHOUT_GUIDE = 422
VIEWBOX_X = -6
VIEWBOX_Y = 42
CASE_MIRROR_OFFSET = DIAGRAM_WIDTH + 2 * VIEWBOX_X

UNIT = 72
KEYCAP_WIDTH = 62
KEYCAP_HALF_WIDTH = KEYCAP_WIDTH / 2
KEYCAP_VERTICAL_GAP = 12
KEYCAP_RADIUS = 10
KEYCAP_FACE_OFFSET_Y = -2
KEYCAP_DEPTH = 3
TRANSPARENT_BORDER_INSET = 3

SYMBOL_FONT_SIZE = 24
SHORT_LABEL_FONT_SIZE = 16
LONG_LABEL_FONT_SIZE = 14
LONG_LABEL_MIN_LENGTH = 5
BASELINE_RATIO = 0.35
BASELINE_OVERRIDES = {"´": 16, "`": 16, "'": 14, "^": 13, ".": 0, ",": 0}
KEYPAD_PREFIX_FONT_SIZE = 11
KEYPAD_PREFIX_Y = -12
KEYPAD_LABEL_OFFSET_Y = 8
MOD_TAP_LABEL_OFFSET_Y = -16
HOLD_TAG_WIDTH = 44
HOLD_TAG_HEIGHT = 16
HOLD_TAG_Y = 2
HOLD_TAG_FONT_SIZE = 11
HOLD_TAG_LABEL_Y = 14
LAYER_LABEL_FONT_SIZE = 13
LAYER_LABEL_Y = 3
HELD_LAYER_LABEL_Y = -1

MODIFIER_COLORS = ("#ffdaea", "#dfabc2")

LABELS = {
    "KC_TAB": "Tab",
    "KC_BSPC": "Bksp",
    "KC_DEL": "Del",
    "KC_ESC": "Esc",
    "KC_LSFT": "Shift",
    "KC_LCTL": "Ctrl",
    "KC_LALT": "Alt",
    "KC_SPC": "Space",
    "KC_ENT": "Enter",
    "TL_LOWR": "Lower",
    "TL_UPPR": "Raise",
    "KC_RSFT": "Shift",
    "KC_LGUI": "GUI",
    "KC_CAPS": "Caps",
    "KC_APP": "Menu",
    "KC_NUM": "Num",
    "KC_PSCR": "PrtSc",
    "RGB_TOG": "RGB",
    "KC_LEFT": "←",
    "KC_DOWN": "↓",
    "KC_UP": "↑",
    "KC_RGHT": "→",
    "KC_HOME": "Home",
    "KC_PGDN": "PgDn",
    "KC_PGUP": "PgUp",
    "KC_END": "End",
    "KC_SCLN": "Ñ",
    "KC_LBRC": "´",
    "KC_COMM": ",",
    "KC_DOT": ".",
    "KC_SLSH": "-",
    "KC_MINS": "'",
    "KC_EQL": "¿",
    "KC_QUOT": "{",
    "KC_BSLS": "}",
    "KC_NUBS": "<",
    "KC_GRV": "|",
    "KC_RBRC": "+",
    "LSFT(KC_NUBS)": ">",
    "RSFT(KC_MINS)": "?",
    "RALT(KC_BSLS)": "`",
    "RALT(KC_MINS)": "\\",
    "RALT(KC_RBRC)": "~",
    "RALT(KC_QUOT)": "^",
    "RALT(KC_GRV)": "¬",
    "XXXXXXX": "",
}

KEYPAD = {
    **{f"KC_KP_{n}": str(n) for n in range(10)},
    "KC_PSLS": "/",
    "KC_PAST": "*",
    "KC_PMNS": "-",
    "KC_PPLS": "+",
    "KC_PENT": "Enter",
    "KC_PCMM": ",",
    "KC_PDOT": ".",
}

MOD_TAP_HOLD_LABELS = {"RALT_T": "AltGr"}

LAYERS = [
    Layer(
        name="base",
        held_codes=(),
        description=(
            "Al mantener presionada la tecla Lower o Raise, se activa la capa correspondiente. "
            "Al mantener ambas presionadas a la vez, se activa la capa Adjust. "
            "En todas las capas, la tecla Tab funciona como AltGr al mantenerla presionada."
        ),
    ),
    Layer(
        name="Lower",
        held_codes=("TL_LOWR",),
        description=(
            "Al mantener presionada Lower, se accede a los números y las teclas de navegación."
        ),
    ),
    Layer(
        name="Raise",
        held_codes=("TL_UPPR",),
        description=(
            "Al mantener presionada Raise, se accede a las teclas de función y los símbolos. "
            "Las teclas de los acentos grave y circunflejo funcionan como teclas muertas."
        ),
    ),
    Layer(
        name="Adjust",
        held_codes=("TL_LOWR", "TL_UPPR"),
        description=(
            "La capa Adjust se activa al mantener presionadas Lower y Raise a la vez. "
            "KP identifica el teclado numérico. "
            "La coma y el punto indican el código de cada tecla física."
        ),
    ),
]

CASE = (
    "M28 114 Q28 90 52 90 H161 C182 90 180 72 201 72 H239 "
    "C257 72 257 63 275 63 H301 C319 63 319 72 337 72 H383 "
    "C401 72 401 81 419 81 H452 Q476 81 476 105 V274 "
    "Q476 290 490 298 L539 326 Q560 338 548 359 L507 430 "
    "Q495 451 474 439 L423 410 Q412 404 400 401 L357 390 "
    "Q346 387 335 387 H304 Q280 387 280 363 V319 Q280 304 265 304 "
    "H201 C180 304 182 322 161 322 H52 Q28 322 28 298 Z"
)

LAYER_ACTIVATION_GUIDE = '''  <g stroke="#3786c6" stroke-width="2.5" stroke-linecap="round" fill="none">
    <circle cx="401" cy="368" r="3" fill="#3786c6"/>
    <circle cx="787" cy="368" r="3" fill="#3786c6"/>
    <path d="M401 368V450 Q401 466 417 466 H771 Q787 466 787 450 V368"/>
    <path d="M594 466V504 M586 496L594 504L602 496"/>
    <circle cx="594" cy="466" r="14" fill="#e0f1ff"/>
    <path d="M588 466H600 M594 460V472" stroke="#205784"/>
  </g>
  <rect x="536" y="514" width="116" height="40" rx="20" fill="#e0f1ff" stroke="#97bfdf"/>
  <text x="594" y="541" font-size="20" fill="#194c76">Adjust</text>'''


def load_layer_assignments():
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


def load_key_positions():
    vial = json.loads((VIAL / "vial.json").read_text(encoding="utf-8"))
    positions = []
    y = pivot_x = pivot_y = rotation_angle = 0
    for row in vial["layouts"]["keymap"]:
        x = pivot_x
        height = 1
        for item in row:
            if isinstance(item, dict):
                if "r" in item:
                    rotation_angle = item["r"]
                    x = pivot_x = item.get("rx", pivot_x)
                    y = pivot_y = item.get("ry", pivot_y)
                x += item.get("x", 0)
                y += item.get("y", 0)
                height = item.get("h", 1)
            else:
                positions.append(KeyPosition(
                    matrix=tuple(map(int, item.split(","))),
                    x=x,
                    y=y,
                    height=height,
                    rotation_angle=rotation_angle,
                    pivot_x=pivot_x,
                    pivot_y=pivot_y,
                ))
                x += 1
                height = 1
        y += 1
    return positions


def validate_keyboard_layout(positions, base_codes):
    if len(positions) != KEY_COUNT or {position.matrix for position in positions} != base_codes.keys():
        raise ValueError(f"Expected {KEY_COUNT} matching QMK and Vial positions")


def split_mod_tap(code):
    mod_tap = re.fullmatch(r"(\w+_T)\((\w+)\)", code)
    if mod_tap:
        return mod_tap[2], MOD_TAP_HOLD_LABELS[mod_tap[1]]
    return code, None


def resolve_key_label(code):
    if code in KEYPAD:
        return KEYPAD[code]
    if re.fullmatch(r"KC_([A-Z0-9]|F\d+)", code):
        return code[3:]
    return LABELS[code]


def select_keycap_colors(code, active):
    if active:
        return "#256394", "#97bfdf"
    if code == "XXXXXXX":
        return "#dbe1e9", "#c6cfdd"
    if code in ("KC_LSFT", "KC_RSFT", "KC_LCTL", "KC_LALT", "KC_LGUI"):
        return MODIFIER_COLORS
    if code in ("TL_LOWR", "TL_UPPR"):
        return "#cdeaff", "#97bfdf"
    return "#ffffff", "#c6cfdd"


def calculate_keycap_transform(position: KeyPosition):
    center_x = (position.x + 0.5) * UNIT
    center_y = (position.y + position.height / 2) * UNIT
    transform = f"translate({center_x:g} {center_y:g})"
    if position.rotation_angle:
        pivot_x = position.pivot_x * UNIT
        pivot_y = position.pivot_y * UNIT
        transform = f"rotate({position.rotation_angle} {pivot_x:g} {pivot_y:g}) {transform}"
    return transform


def render_key_legend(label, keypad, transparent, active, hold_label):
    if len(label) == 1:
        size = SYMBOL_FONT_SIZE
    elif len(label) >= LONG_LABEL_MIN_LENGTH:
        size = LONG_LABEL_FONT_SIZE
    else:
        size = SHORT_LABEL_FONT_SIZE
    baseline = BASELINE_OVERRIDES.get(label, round(size * BASELINE_RATIO))
    if keypad:
        return (f'<text y="{KEYPAD_PREFIX_Y}" font-size="{KEYPAD_PREFIX_FONT_SIZE}" fill="#42648a">KP</text>'
                f'<text y="{baseline + KEYPAD_LABEL_OFFSET_Y}" font-size="{size}">{escape(label)}</text>')
    if transparent:
        ink = "#ffffff" if active else "#256394"
        label_y = HELD_LAYER_LABEL_Y if active else LAYER_LABEL_Y
        width = KEYCAP_WIDTH - 2 * TRANSPARENT_BORDER_INSET
        height = UNIT - KEYCAP_VERTICAL_GAP - 2 * TRANSPARENT_BORDER_INSET
        radius = KEYCAP_RADIUS - TRANSPARENT_BORDER_INSET
        top = KEYCAP_FACE_OFFSET_Y - height / 2
        marker = '<path d="M-6 10L0 16L6 10" fill="none" stroke="white" stroke-width="3"/>' if active else ""
        return f'''<g fill="{ink}">
      <rect x="{-width / 2:g}" y="{top:g}" width="{width}" height="{height}" rx="{radius}" fill="none" stroke="{ink}" stroke-dasharray="4 3"/>
      <text y="{label_y}" font-size="{LAYER_LABEL_FONT_SIZE}">{escape(label)}</text>{marker}
    </g>'''
    if hold_label:
        face, edge = MODIFIER_COLORS
        width, height = HOLD_TAG_WIDTH, HOLD_TAG_HEIGHT
        return f'''<text y="{baseline + MOD_TAP_LABEL_OFFSET_Y}" font-size="{size}">{escape(label)}</text>
    <rect x="{-width / 2:g}" y="{HOLD_TAG_Y}" width="{width}" height="{height}" rx="{height / 2:g}" fill="{face}" stroke="{edge}"/>
    <text y="{HOLD_TAG_LABEL_Y}" font-size="{HOLD_TAG_FONT_SIZE}">{escape(hold_label)}</text>'''
    if label:
        return f'<text y="{baseline + KEYCAP_FACE_OFFSET_Y}" font-size="{size}">{escape(label)}</text>'
    return ""


def render_keycap_svg(transform, height, face, edge, legend):
    keycap_height = height * UNIT - KEYCAP_VERTICAL_GAP
    top = KEYCAP_FACE_OFFSET_Y - keycap_height / 2
    dimensions = f'width="{KEYCAP_WIDTH}" height="{keycap_height:g}" rx="{KEYCAP_RADIUS}"'
    if legend:
        legend = "\n    " + legend
    return f'''  <g transform="{transform}">
    <rect x="{-KEYCAP_HALF_WIDTH:g}" y="{top + KEYCAP_DEPTH:g}" {dimensions} fill="{edge}"/>
    <rect x="{-KEYCAP_HALF_WIDTH:g}" y="{top:g}" {dimensions} fill="{face}" stroke="{edge}"/>{legend}
  </g>'''


def render_keycap(code, base_code, held_codes, position: KeyPosition):
    transparent = code == "_______"
    effective_code = base_code if transparent else code
    active = transparent and effective_code in held_codes
    tap_code, hold_label = split_mod_tap(effective_code)
    label = resolve_key_label(tap_code)
    face, edge = select_keycap_colors(tap_code, active)
    transform = calculate_keycap_transform(position)
    legend = render_key_legend(label, keypad=tap_code in KEYPAD, transparent=transparent, active=active,
                               hold_label=hold_label)
    return render_keycap_svg(transform, position.height, face, edge, legend)


def render_layer_diagram(index, codes, base_codes, positions):
    layer = LAYERS[index]
    keys = [
        render_keycap(
            code=codes[position.matrix],
            base_code=base_codes[position.matrix],
            held_codes=layer.held_codes,
            position=position,
        )
        for position in positions
    ]
    show_activation_guide = index == 0
    height = DIAGRAM_HEIGHT_WITH_GUIDE if show_activation_guide else DIAGRAM_HEIGHT_WITHOUT_GUIDE
    svg = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{DIAGRAM_WIDTH}" height="{height}" '
        f'viewBox="{VIEWBOX_X} {VIEWBOX_Y} {DIAGRAM_WIDTH} {height}"',
        '     role="img" aria-labelledby="title" aria-describedby="description" lang="es"',
        '     font-family="DejaVu Sans, sans-serif" font-weight="bold" text-anchor="middle" fill="#202d43">',
        f'  <title id="title">Corne: capa {escape(layer.name)}</title>',
        f'  <desc id="description">{escape(layer.description)}</desc>',
        '  <g fill="#edf1f6" stroke="#c6cfdd" stroke-width="1.5">',
        f'    <path d="{CASE}"/>',
        f'    <path transform="translate({CASE_MIRROR_OFFSET} 0) scale(-1 1)" d="{CASE}"/>',
        '  </g>',
        *keys,
    ]
    if show_activation_guide:
        svg.append(LAYER_ACTIVATION_GUIDE)
    return ("\n".join(svg) + "\n</svg>\n").encode()


def prepare_output_directory():
    output = ROOT / "docs"
    output.mkdir(exist_ok=True)
    return output


def save_layer_diagram(output, index, svg):
    (output / f"layer-{index}.svg").write_bytes(svg)


def main():
    layers = load_layer_assignments()
    positions = load_key_positions()
    base_codes = layers[0]
    validate_keyboard_layout(positions, base_codes)
    output = prepare_output_directory()

    for index, codes in enumerate(layers):
        svg = render_layer_diagram(index, codes, base_codes, positions)
        save_layer_diagram(output, index, svg)


if __name__ == "__main__":
    main()
