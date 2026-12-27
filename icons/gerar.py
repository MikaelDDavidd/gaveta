#!/usr/bin/env python3
"""Gera as camadas SVG e o icon.json (Icon Composer) do Gaveta. Rodar: python3 icons/gerar.py"""
import json, pathlib

ROOT = pathlib.Path(__file__).parent

def svg(body):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">{body}</svg>\n'

def rect(x, y, w, h, r, fill, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{fill}"{extra}/>'

def rgb(hexa):
    return "srgb:" + ",".join(f"{int(hexa[i:i+2], 16) / 255:.5f}" for i in (0, 2, 4)) + ",1.00000"

# Gaveta: três ícones da barra guardados dentro de uma gaveta aberta.
gaveta = {
    "caixa": rect(196, 300, 632, 360, 56, "#0b4f55"),
    "guardados": '<circle cx="330" cy="420" r="84" fill="#ffffff"/>'
        + rect(440, 336, 158, 200, 40, "#ffd60a")
        + '<path d="M714 338 L808 500 A30 30 0 0 1 782 545 L646 545 A30 30 0 0 1 620 500 Z" fill="#ff8a65"/>',
    "frente": rect(160, 492, 704, 332, 72, "#f2f4f4") + rect(392, 610, 240, 60, 30, "#0f7c83"),
}

ICONS = {"Gaveta": ("12939a", gaveta)}

for name, (background, layers) in ICONS.items():
    folder = ROOT / f"{name}.icon"
    (folder / "Assets").mkdir(parents=True, exist_ok=True)
    groups = []
    for layer, body in reversed(list(layers.items())):  # no icon.json o primeiro grupo fica na frente
        (folder / "Assets" / f"{layer}.svg").write_text(svg(body))
        groups.append({
            "layers": [{"image-name": f"{layer}.svg", "name": layer, "glass": False}],
            "shadow": {"kind": "neutral", "opacity": 0.35},
            "translucency": {"enabled": False, "value": 0.5},
        })
    manifest = {"fill": {"solid": rgb(background)}, "groups": groups, "supported-platforms": {"squares": ["macOS"]}}
    (folder / "icon.json").write_text(json.dumps(manifest, indent=2) + "\n")
