"""Yen's Macros README banners: black and white, drawn as SVG and rendered to PNG (2x).
Run: python3 assets/make_banners.py   (needs cairosvg)"""
import base64, os
import cairosvg
HERE = os.path.dirname(os.path.abspath(__file__))

BG, BG2, CARD = "#000000", "#111111", "#161616"
INK, MUTED, DIM, LINE = "#FFFFFF", "#9A9A9A", "#5A5A5A", "#2A2A2A"
TITLE = "'Inter Display', Inter, sans-serif"
BODY = "Inter, sans-serif"

def esc(t): return t.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")

def defs():
    return f'''<defs>
  <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="{BG}"/><stop offset="1" stop-color="{BG2}"/></linearGradient>
  <radialGradient id="glow" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#FFFFFF" stop-opacity=".10"/><stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></radialGradient>
  <pattern id="grid" width="32" height="32" patternUnits="userSpaceOnUse"><path d="M32 0H0V32" fill="none" stroke="#FFFFFF" stroke-opacity=".045" stroke-width="1"/></pattern>
  <filter id="soft" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="10"/></filter>
</defs>'''

def frame(w, h, inner, rx=28):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'{defs()}<clipPath id="clip"><rect width="{w}" height="{h}" rx="{rx}"/></clipPath><g clip-path="url(#clip)">'
            f'<rect width="{w}" height="{h}" fill="url(#bg)"/><rect width="{w}" height="{h}" fill="url(#grid)"/>{inner}</g>'
            f'<rect x="1" y="1" width="{w-2}" height="{h-2}" rx="{rx-1}" fill="none" stroke="#FFFFFF" stroke-opacity=".14" stroke-width="2"/></svg>')

def save(name, svg, w):
    cairosvg.svg2png(bytestring=svg.encode(), write_to=os.path.join(HERE, name + ".png"), output_width=w * 2)
    print("made", name)

def en(cx, cy, s, color=INK, sw=None):
    """The Japanese character 円 drawn as strokes (no CJK font needed)."""
    hw, hh = 62 * s, 70 * s; l, r, t, b = cx - hw, cx + hw, cy - hh, cy + hh
    sw = sw or 16 * s
    return (f'<g stroke="{color}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round" fill="none">'
            f'<path d="M{l} {t} V{b}"/><path d="M{l} {t} H{r} V{b} L{r-16*s} {b-10*s}"/>'
            f'<path d="M{cx} {t} V{b}"/><path d="M{l} {cy} H{r}"/></g>')

def chev(x, y, s, op=1, sw=None, color=INK):
    sw = sw or 22 * s
    return (f'<path d="M{x} {y-60*s} L{x+46*s} {y} L{x} {y+60*s}" fill="none" stroke="{color}" stroke-opacity="{op}" '
            f'stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"/>')

def pill(x, y, text, on=False, size=14, h=32):
    w = len(text) * size * .6 + 28
    fill, col, op = (INK, BG, 1) if on else ("#FFFFFF", INK, .09)
    return (f'<rect x="{x}" y="{y}" width="{w:.0f}" height="{h}" rx="{h/2}" fill="{fill}" fill-opacity="{op}"/>'
            f'<text x="{x+w/2:.0f}" y="{y+h/2+size*.36:.1f}" text-anchor="middle" font-family="{BODY}" font-size="{size}" '
            f'font-weight="600" fill="{col}">{esc(text)}</text>'), w

def key(x, y, k, label):
    w = max(46, len(k) * 11 + 20)
    return (f'<rect x="{x}" y="{y}" width="{w}" height="34" rx="8" fill="#FFFFFF" fill-opacity=".08" stroke="#FFFFFF" stroke-opacity=".3"/>'
            f'<text x="{x+w/2}" y="{y+23}" text-anchor="middle" font-family="{BODY}" font-size="15" font-weight="700" fill="{INK}">{k}</text>'
            f'<text x="{x+w+10}" y="{y+23}" font-family="{BODY}" font-size="15" fill="{MUTED}">{esc(label)}</text>'), w + 10 + len(label) * 8.2 + 26

# ---------------------------------------------------------------- hero
def hero():
    W, H = 1280, 440
    logo = base64.b64encode(open(os.path.join(HERE, "yens_macros_icon.png"), "rb").read()).decode()
    p = [f'<circle cx="200" cy="220" r="250" fill="url(#glow)"/><circle cx="1060" cy="220" r="300" fill="url(#glow)"/>']
    p.append('<circle cx="200" cy="220" r="150" fill="none" stroke="#FFFFFF" stroke-opacity=".08" stroke-width="2"/>'
             '<circle cx="200" cy="220" r="185" fill="none" stroke="#FFFFFF" stroke-opacity=".04" stroke-width="2"/>')
    p.append(f'<image x="80" y="100" width="240" height="240" xlink:href="data:image/png;base64,{logo}"/>')
    # faint giant 円 watermark
    p.append(f'<g opacity=".045">{en(1120, 250, 1.9)}</g>')
    p.append(f'<text x="380" y="168" font-family="{TITLE}" font-size="76" font-weight="800" fill="{INK}" letter-spacing="-1.5">Yen\'s <tspan fill="{MUTED}">Macros</tspan></text>')
    p.append(f'<text x="383" y="214" font-family="{BODY}" font-size="26" font-weight="600" fill="{INK}">Drag edit, pickup and sprint.</text>')
    p.append(f'<text x="383" y="250" font-family="{BODY}" font-size="18" fill="{MUTED}">AutoHotkey v2 macros for Fortnite, black and white.</text>')
    x = 383
    import re
    ver = re.search(r'^VERSION := "([\d.]+)"', open(os.path.join(HERE, "..", "yens_macros.ahk"), encoding="utf-8").read(), re.M).group(1)
    for t, on in [("v" + ver, True), ("Free", False), ("Windows 10 / 11", False), ("Open source", False)]:
        s, w = pill(x, 285, t, on); p.append(s); x += w + 10
    x = 383
    for k, t in [("F8", "on / off"), ("F9", "settings"), ("F10", "quit")]:
        s, w = key(x, 343, k, t); p.append(s); x += w
    # settings window mock
    bx, by, bw, bh = 940, 70, 300, 300
    p.append(f'<rect x="{bx+8}" y="{by+14}" width="{bw}" height="{bh}" rx="18" fill="#000" fill-opacity=".6" filter="url(#soft)"/>')
    p.append(f'<rect x="{bx}" y="{by}" width="{bw}" height="{bh}" rx="18" fill="#0A0A0A" stroke="#FFFFFF" stroke-opacity=".35" stroke-width="1.5"/>')
    p.append(f'<text x="{bx+22}" y="{by+40}" font-family="{TITLE}" font-size="20" font-weight="800" fill="{INK}">YEN\'S MACROS</text>')
    p.append(f'<rect x="{bx+22}" y="{by+56}" width="{bw-44}" height="1" fill="{LINE}"/>')
    rows = [("Drag edit", True), ("Pickup", True), ("Sprint after edit", True)]
    for i, (t, on) in enumerate(rows):
        yy = by + 66 + i * 34
        p.append(f'<text x="{bx+22}" y="{yy+21}" font-family="{BODY}" font-size="15" fill="{INK}">{t}</text>')
        p.append(f'<rect x="{bx+bw-82}" y="{yy+2}" width="60" height="26" rx="13" fill="{INK}"/>'
                 f'<text x="{bx+bw-52}" y="{yy+20}" text-anchor="middle" font-family="{BODY}" font-size="12" font-weight="700" fill="{BG}">ON</text>')
    yy = by + 172
    for i, t in enumerate(["FAST", "SLOW"]):
        w = (bw - 44 - 8) / 2; xx = bx + 22 + i * (w + 8)
        on = t == "FAST"
        p.append(f'<rect x="{xx:.0f}" y="{yy}" width="{w:.0f}" height="30" rx="8" fill="{INK if on else "#1C1C1C"}"/>'
                 f'<text x="{xx+w/2:.0f}" y="{yy+20}" text-anchor="middle" font-family="{BODY}" font-size="11" font-weight="700" fill="{BG if on else MUTED}">{t}</text>')
    yy = by + 216
    for i, (bgc, fg) in enumerate([("#000", "#FFF"), ("#FFF", "#000"), ("#1A1A1A", "#EEE"), ("#2B2B2B", "#BDBDBD")]):
        p.append(f'<rect x="{bx+22+i*36}" y="{yy}" width="28" height="28" rx="7" fill="{bgc}" stroke="#FFFFFF" stroke-opacity=".35"/>'
                 f'<rect x="{bx+28+i*36}" y="{yy+16}" width="16" height="4" rx="2" fill="{fg}"/>')
    p.append(f'<text x="{bx+172}" y="{yy+19}" font-family="{BODY}" font-size="12" fill="{MUTED}">themes</text>')
    p.append(f'<rect x="{bx+22}" y="{by+bh-46}" width="{bw-44}" height="30" rx="8" fill="{INK}"/>'
             f'<text x="{bx+bw/2}" y="{by+bh-26}" text-anchor="middle" font-family="{BODY}" font-size="12" font-weight="800" fill="{BG}">SAVE AND APPLY</text>')
    save("banner_hero", frame(W, H, "".join(p)), W)

# ---------------------------------------------------------------- how drag edit works
def flow():
    W, H = 1280, 260
    p = [f'<circle cx="640" cy="130" r="420" fill="url(#glow)"/>']
    p.append(f'<text x="48" y="58" font-family="{TITLE}" font-size="26" font-weight="800" fill="{INK}">How drag edit works</text>')
    steps = [("E", "Hold Edit", "the macro holds Select too"),
             ("»", "Drag", "sweep across the tiles"),
             ("H", "Select up", "released first: confirms"),
             ("E", "Edit up", "edit done, no extra clicks")]
    x0, w, gap = 48, 268, 36
    for i, (k, t, s) in enumerate(steps):
        x = x0 + i * (w + gap)
        p.append(f'<rect x="{x}" y="88" width="{w}" height="130" rx="18" fill="{CARD}" stroke="#FFFFFF" stroke-opacity=".12"/>')
        p.append(f'<rect x="{x+20}" y="108" width="48" height="48" rx="12" fill="{INK}"/>'
                 f'<text x="{x+44}" y="141" text-anchor="middle" font-family="{BODY}" font-size="24" font-weight="800" fill="{BG}">{k}</text>')
        p.append(f'<text x="{x+84}" y="132" font-family="{BODY}" font-size="19" font-weight="700" fill="{INK}">{t}</text>'
                 f'<text x="{x+84}" y="154" font-family="{BODY}" font-size="13" fill="{DIM}">step {i+1}</text>')
        p.append(f'<text x="{x+20}" y="194" font-family="{BODY}" font-size="15" fill="{MUTED}">{esc(s)}</text>')
        if i < 3:
            p.append(chev(x + w + 12, 153, .18, .5))
    save("banner_flow", frame(W, H, "".join(p), 24), W)

# ---------------------------------------------------------------- feature cards
def card(name, title, lines, visual):
    W, H = 620, 300
    p = [f'<circle cx="560" cy="250" r="220" fill="url(#glow)"/>']
    p.append(f'<text x="38" y="78" font-family="{TITLE}" font-size="30" font-weight="800" fill="{INK}">{esc(title)}</text>')
    p.append(f'<rect x="40" y="96" width="56" height="4" rx="2" fill="{INK}"/>')
    for i, l in enumerate(lines):
        p.append(f'<text x="38" y="{144 + i*26}" font-family="{BODY}" font-size="17" fill="{MUTED}">{esc(l)}</text>')
    p.append(visual)
    save(name, frame(W, H, "".join(p), 24), W)

def tiles():
    v = ""
    on = {(0, 0), (1, 1), (2, 2), (1, 0), (2, 1)}
    for r in range(3):
        for c in range(3):
            x, y = 432 + c * 50, 90 + r * 50
            f = (r, c) in on
            v += f'<rect x="{x}" y="{y}" width="42" height="42" rx="8" fill="{INK if f else "none"}" stroke="{INK}" stroke-width="3"/>'
    v += ('<path d="M453 111 L453 161 L503 211 L553 211" fill="none" stroke="#FFFFFF" stroke-opacity=".35" stroke-width="3" stroke-dasharray="6 6"/>'
          '<g transform="translate(540 200) scale(1.3)"><polygon points="0,0 0,40 11,30 18,46 27,42 20,27 34,27" fill="#fff" stroke="#000" stroke-width="3" stroke-linejoin="round"/></g>')
    return v

def wheel():
    v = ('<rect x="450" y="70" width="110" height="170" rx="55" fill="none" stroke="#FFFFFF" stroke-width="4"/>'
         '<path d="M505 70 V140" stroke="#FFFFFF" stroke-width="3"/>'
         '<rect x="495" y="96" width="20" height="40" rx="10" fill="#FFFFFF"/>')
    for i in range(3):
        v += (f'<path d="M495 {160+i*18} L505 {170+i*18} L515 {160+i*18}" fill="none" stroke="#FFFFFF" stroke-opacity="{.9-i*.3}" '
              f'stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>')
    for i, (dx, dy) in enumerate([(-80, 40), (70, 20), (-60, 150), (80, 140)]):
        v += (f'<rect x="{505+dx-17}" y="{dy+60}" width="34" height="34" rx="7" fill="#FFFFFF" fill-opacity="{1-i*.2}"/>'
              f'<text x="{505+dx}" y="{dy+84}" text-anchor="middle" font-family="{BODY}" font-size="18" font-weight="800" fill="#000">F</text>')
    return v

def themes():
    v = ""
    for i, (bgc, fg, ac) in enumerate([("#000000", "#FFFFFF", "#FFFFFF"), ("#FFFFFF", "#000000", "#000000"),
                                       ("#141414", "#F2F2F2", "#E8E8E8"), ("#1E1E1E", "#CFCFCF", "#8A8A8A")]):
        x, y = 400 + (i % 2) * 100, 64 + (i // 2) * 100
        v += (f'<rect x="{x}" y="{y}" width="88" height="88" rx="14" fill="{bgc}" stroke="#FFFFFF" stroke-opacity=".35" stroke-width="2"/>'
              f'<rect x="{x+12}" y="{y+16}" width="44" height="6" rx="3" fill="{fg}"/>'
              f'<rect x="{x+12}" y="{y+30}" width="30" height="5" rx="2.5" fill="{fg}" fill-opacity=".5"/>'
              f'<rect x="{x+12}" y="{y+60}" width="64" height="16" rx="5" fill="{ac}"/>')
    return v

def safety():
    v = ('<path d="M505 60 L585 88 V150 C585 196 550 222 505 240 C460 222 425 196 425 150 V88 Z" fill="none" stroke="#FFFFFF" stroke-width="5" stroke-linejoin="round"/>'
         '<path d="M470 150 L496 176 L544 124" fill="none" stroke="#FFFFFF" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>')
    return v

def sprint():
    v = ""
    for i in range(3):
        y = 100 + i * 46
        v += f'<path d="M{410 + i*14} {y} H{470 + i*14}" stroke="#FFFFFF" stroke-opacity="{.25 + i*.25}" stroke-width="6" stroke-linecap="round"/>'
    v += ('<rect x="490" y="100" width="110" height="56" rx="12" fill="#FFFFFF"/>'
          f'<text x="545" y="136" text-anchor="middle" font-family="{BODY}" font-size="20" font-weight="800" fill="#000">L SHIFT</text>'
          '<rect x="490" y="176" width="52" height="52" rx="12" fill="none" stroke="#FFFFFF" stroke-width="3"/>'
          f'<text x="516" y="210" text-anchor="middle" font-family="{BODY}" font-size="22" font-weight="800" fill="#FFF">E</text>'
          + chev(560, 202, .22, .8))
    return v

def keys():
    v = ""
    ks = [("E", 0, 0), ("H", 1, 0), ("F", 2, 0), ("M4", 0, 1), ("M5", 1, 1), ("F9", 2, 1)]
    for k, c, r in ks:
        x, y = 410 + c * 66, 80 + r * 74
        v += (f'<rect x="{x}" y="{y}" width="56" height="56" rx="12" fill="{"#FFFFFF" if r == 0 else "none"}" stroke="#FFFFFF" stroke-width="3"/>'
              f'<text x="{x+28}" y="{y+36}" text-anchor="middle" font-family="{BODY}" font-size="20" font-weight="800" fill="{"#000" if r == 0 else "#FFF"}">{k}</text>')
    v += (f'<rect x="410" y="232" width="188" height="34" rx="9" fill="#FFFFFF" fill-opacity=".1" stroke="#FFFFFF" stroke-opacity=".4"/>'
          f'<text x="504" y="254" text-anchor="middle" font-family="{BODY}" font-size="14" font-weight="700" fill="#FFF">CHANGE</text>')
    return v

def badge():
    W, H = 1280, 120
    p = [f'<circle cx="640" cy="60" r="400" fill="url(#glow)"/>']
    for i in range(3):
        p.append(chev(80 + i * 34, 60, .45, .25 + i * .3))
    p.append(f'<text x="220" y="74" font-family="{TITLE}" font-size="34" font-weight="800" fill="{INK}">Built by GitHub Actions</text>')
    p.append(f'<text x="640" y="72" font-family="{BODY}" font-size="18" fill="{MUTED}">syntax check · real AutoHotkey v2 · SHA-256 checksums</text>')
    p.append(f'<g opacity=".9">{en(1200, 60, .32, INK, 7)}</g>')
    save("banner_build", frame(W, H, "".join(p), 20), W)

if __name__ == "__main__":
    hero(); flow(); badge()
    card("feature_drag", "Drag edit", ["Hold Edit and drag across tiles.", "Select is held for you, released", "first so every edit confirms."], tiles())
    card("feature_pickup", "Pickup", ["Scroll the wheel down to spam", "your pick-up key. Stops the", "moment you stop scrolling."], wheel())
    card("feature_themes", "Themes", ["Black, White, Graphite or your", "own. The theme maker blends a", "full theme from 3 colours."], themes())
    card("feature_sprint", "Sprint macro", ["Sprints the moment you confirm", "an edit. Tap for toggle sprint,", "or hold while you hold forward."], sprint())
    card("feature_keys", "Your keys", ["Rebind every key, mouse side", "buttons and the wheel included.", "Pickup trigger too."], keys())
    card("feature_safety", "Never stuck", ["Only works in Fortnite. Releases", "every key if you alt-tab or quit.", "F8 turns it all off."], safety())
