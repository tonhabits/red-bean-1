#!/usr/bin/env bash
# Membuat aset visual README di docs/assets dari biner rb1 nyata:
# - logo.png (512x512) + logo.ico (16..256) — ikon projek Red Bean 1
# - screenshot-cli.png, screenshot-http.png — screenshot terminal
# - flow-15-experts.gif — animasi alur router + 15 expert (2 kueri: SUM lalu MAX)
# - demo.webm — klip audiovisual 8 dtk (terminal mengetik + audio nada prosedural ffmpeg)
# Butuh: python3 + PIL, ffmpeg (libvpx-vp9, libopus), font DejaVu Sans / DejaVu Sans Mono.
# Pemakaian: bash scripts/make_visual_assets.sh [path-ke-rb1]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN="${1:-$ROOT/build/rb1}"
if [ ! -x "$BIN" ]; then
  echo "GAGAL: binary tidak ditemukan: $BIN"
  exit 1
fi
BIN="$(cd "$(dirname "$BIN")" && pwd)/$(basename "$BIN")"
MODEL="$ROOT/releases/v0.81.0/rb1-v0.81.0-experts15.rbn"
if [ ! -f "$MODEL" ]; then
  echo "GAGAL: model tidak ditemukan: $MODEL"
  exit 1
fi

TMP="$(mktemp -d "${TMPDIR:-/tmp}/rb1-assets.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
OUT="$ROOT/docs/assets"
mkdir -p "$OUT" "$TMP/frames"
cd "$ROOT"

# 1) Rekam keluaran nyata CLI
"$BIN" --version > "$TMP/version.txt"
"$BIN" version --json > "$TMP/version_json.txt"
"$BIN" selftest > "$TMP/selftest.txt"
"$BIN" ask "$MODEL" jumlahkan "2 3 4" > "$TMP/ask_sum.txt"
"$BIN" ask "$MODEL" terbesar "8 9 4" > "$TMP/ask_max.txt"
"$BIN" explain "$MODEL" jumlahkan > "$TMP/explain.txt"
"$BIN" core SUM "1 2 3" > "$TMP/core.txt"
"$BIN" inspect "$MODEL" > "$TMP/inspect.txt"

# 2) Rekam keluaran nyata HTTP (serve ephemeral port tetap lokal)
PORT=18093
"$BIN" serve "$MODEL" --port $PORT --max-requests 5 > "$TMP/serve.log" 2>&1 &
SRV=$!
for _ in $(seq 1 50); do
  if grep -q '^LISTENING' "$TMP/serve.log" 2>/dev/null; then break; fi
  sleep 0.05
done
python3 - "$PORT" "$TMP" <<'PY'
import json, sys, urllib.request
port, tmp = sys.argv[1], sys.argv[2]
base = f"http://127.0.0.1:{port}"
lines = []
for path in ["/health", "/v1/version", "/v1/experts"]:
    r = urllib.request.urlopen(base + path, timeout=3)
    lines.append(f"$ curl -s http://127.0.0.1:{port}{path}")
    lines.append(r.read().decode())
for payload in [{"prompt": "jumlahkan | 2 3 4"}, {"prompt": "terbesar | 8 9 4"}]:
    req = urllib.request.Request(base + "/v1/ask", data=json.dumps(payload).encode(), headers={"Content-Type": "application/json"}, method="POST")
    r = urllib.request.urlopen(req, timeout=3)
    lines.append(f"$ curl -s -X POST http://127.0.0.1:{port}/v1/ask -d '{json.dumps(payload)}'")
    lines.append(r.read().decode())
open(tmp + "/http.txt", "w", encoding="utf-8").write("\n".join(lines) + "\n")
PY
kill "$SRV" 2>/dev/null || true
wait "$SRV" 2>/dev/null || true

python3 - "$TMP" "$OUT" <<'PY'
import os, sys
from PIL import Image, ImageDraw, ImageFont

tmp, out = sys.argv[1], sys.argv[2]
SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
SANS_B = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()

def read(name):
    with open(os.path.join(tmp, name), encoding="utf-8") as f:
        text = f.read().replace(tmp + "/", "")
    return text.rstrip("\n").splitlines()

# ---------- Logo (512x512 RGBA) + ICO ----------
def make_logo(size=512):
    s = size * 4
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    r = s // 2
    # latar rounded square gelap
    d.rounded_rectangle([s*0.03, s*0.03, s*0.97, s*0.97], radius=int(s*0.20), fill=(13, 17, 23, 255), outline=(48, 54, 61, 255), width=max(2, s//128))
    cx, cy = s // 2, s // 2
    # 15 node expert di cincin + garis ke router
    import math
    nodes = 15
    ring = s * 0.35
    for i in range(nodes):
        ang = -math.pi / 2 + 2 * math.pi * i / nodes
        nx, ny = cx + ring * math.cos(ang), cy + ring * math.sin(ang)
        d.line([cx, cy, nx, ny], fill=(48, 120, 88, 200), width=max(2, s//160))
    # kacang merah (bean) di tengah
    bx0, by0, bx1, by1 = cx - s*0.20, cy - s*0.13, cx + s*0.20, cy + s*0.13
    d.ellipse([bx0, by0, bx1, by1], fill=(217, 74, 61, 255), outline=(255, 138, 120, 255), width=max(3, s//110))
    # kilau bean
    d.ellipse([cx - s*0.10, cy - s*0.085, cx - s*0.03, cy - s*0.02], fill=(255, 168, 150, 235))
    # node expert (amber) + ring
    for i in range(nodes):
        ang = -math.pi / 2 + 2 * math.pi * i / nodes
        nx, ny = cx + ring * math.cos(ang), cy + ring * math.sin(ang)
        rad = s * (0.040 if i != 0 else 0.052)
        col = (255, 196, 61, 255) if i != 0 else (126, 231, 135, 255)
        d.ellipse([nx - rad, ny - rad, nx + rad, ny + rad], fill=col, outline=(13, 17, 23, 255), width=max(2, s//200))
    return img.resize((size, size), Image.LANCZOS)

logo = make_logo(512)
logo.save(os.path.join(out, "logo.png"), optimize=True)
logo.save(os.path.join(out, "logo.ico"), sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
logo.resize((160, 160), Image.LANCZOS).save(os.path.join(out, "logo-160.png"), optimize=True)

# ---------- Terminal screenshots ----------
mono15 = font(MONO, 15)
mono13 = font(MONO, 13)

def wrap_lines(lines, width=150):
    out_lines = []
    for line in lines:
        while len(line) > width:
            cut = line.rfind(" ", 0, width)
            if cut <= 0:
                cut = width
            out_lines.append(line[:cut])
            line = "    " + line[cut:].lstrip()
        out_lines.append(line)
    return out_lines

def render_terminal(lines, title, width=1660):
    lines = wrap_lines(lines)
    line_h, pad, title_h = 21, 22, 36
    height = title_h + pad * 2 + line_h * len(lines)
    img = Image.new("RGB", (width, height), "#0d1117")
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, width, title_h], fill="#161b22")
    d.ellipse([14, 11, 28, 25], fill="#ff5f56")
    d.ellipse([36, 11, 50, 25], fill="#ffbd2e")
    d.ellipse([58, 11, 72, 25], fill="#27c93f")
    d.text((90, 9), title, font=mono13, fill="#8b949e")
    y = title_h + pad
    for line in lines:
        if line.startswith("$ "):
            d.text((pad, y), "$", font=mono15, fill="#3fb950")
            d.text((pad + 18, y), line[2:], font=mono15, fill="#e6edf3")
        elif line.startswith("TOKEN=") or line.startswith("FEATURES=") or line.startswith("SCORES=") or line.startswith("PROFILE=") or line.startswith("SECTIONS=") or line.startswith("VALID=") or line.startswith("NONZERO") or line.startswith("VERSION=") or line.startswith("FEATURES="):
            d.text((pad, y), line, font=mono15, fill="#8b949e")
        elif line.startswith("EXPERT=") or line.startswith("SELFTEST") or line.startswith("DISCOVERED") or line.startswith("TRAINING") or line.startswith("REQUEST") or line.startswith("LISTENING") or line.startswith("{"):
            d.text((pad, y), line, font=mono15, fill="#7ee787")
        else:
            d.text((pad, y), line, font=mono15, fill="#c9d1d9")
        y += line_h
    return img

lines1 = []
lines1 += ["$ rb1 --version"] + read("version.txt")
lines1 += ["$ rb1 selftest"] + read("selftest.txt")
lines1 += ["$ rb1 ask releases/v0.81.0/rb1-v0.81.0-experts15.rbn jumlahkan 2 3 4"] + read("ask_sum.txt")
lines1 += ["$ rb1 ask releases/v0.81.0/rb1-v0.81.0-experts15.rbn terbesar 8 9 4"] + read("ask_max.txt")
lines1 += ["$ rb1 core SUM 1 2 3"] + read("core.txt")
lines1 += ["$ rb1 explain releases/v0.81.0/rb1-v0.81.0-experts15.rbn jumlahkan"] + read("explain.txt")
lines1 += ["$ rb1 inspect releases/v0.81.0/rb1-v0.81.0-experts15.rbn"] + read("inspect.txt")
lines1 += ["$ rb1 version --json"] + read("version_json.txt")
render_terminal(lines1, "Red Bean 1 v0.81.0 — router + 15 expert deterministik (CLI)").save(os.path.join(out, "screenshot-cli.png"), optimize=True)

lines2 = ["$ rb1 serve releases/v0.81.0/rb1-v0.81.0-experts15.rbn --port 18093 --max-requests 5"]
lines2 += ["LISTENING port=18093"] + read("http.txt")
render_terminal(lines2, "Red Bean 1 v0.81.0 — HTTP lokal (rb1 serve)").save(os.path.join(out, "screenshot-http.png"), optimize=True)

# ---------- Animasi alur router + 15 expert (GIF) ----------
EXPERTS = ["SUM", "MIN", "MAX", "COUNT", "RANGE", "SQUARE_SUM", "PRODUCT", "MEAN", "MEDIAN", "GCD", "LCM", "MODE", "DIFF", "PERCENT", "RANK"]
W, H = 960, 540
SANS16 = font(SANS_B, 17)
SANS14 = font(SANS, 14)
SANS13 = font(SANS, 13)
MONO12 = font(MONO, 12)
MONO14 = font(MONO, 14)
BG, PANEL, BORDER = (13, 17, 23), (22, 27, 34), (48, 54, 61)
GREEN, AMBER, RED, DIM, FG = (126, 231, 135), (255, 196, 61), (217, 74, 61), (139, 148, 158), (230, 237, 243)

def base_frame(query, picked, phase, progress, result_line, sentence):
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    d.text((24, 16), "Red Bean 1 — router perceptron + 15 expert deterministik", font=SANS16, fill=FG)
    d.text((24, 42), "instruksi → token/fitur → skor router → 1 expert → hasil (tanpa LLM)", font=SANS13, fill=DIM)
    # kotak instruksi
    d.rounded_rectangle([24, 72, W - 24, 112], radius=10, fill=PANEL, outline=BORDER)
    d.text((40, 83), "instruksi:", font=SANS13, fill=DIM)
    d.text((130, 82), query, font=MONO14, fill=FG)
    # router di tengah kiri
    rx0, ry0, rx1, ry1 = 24, 190, 210, 310
    glow = GREEN if phase >= 2 else BORDER
    d.rounded_rectangle([rx0, ry0, rx1, ry1], radius=14, fill=PANEL, outline=glow, width=2)
    d.text((rx0 + 18, ry0 + 16), "ROUTER", font=SANS16, fill=FG)
    d.text((rx0 + 18, ry0 + 44), "perceptron", font=SANS13, fill=DIM)
    d.text((rx0 + 18, ry0 + 62), "bobot integer", font=SANS13, fill=DIM)
    if phase >= 1:
        d.text((rx0 + 18, ry0 + 86), "skor 15 expert", font=MONO12, fill=AMBER)
    # 15 expert grid 5x3
    gx0, gy0 = 300, 150
    bw, bh, gap = 118, 86, 12
    for i, name in enumerate(EXPERTS):
        col, row = i % 5, i // 5
        x0 = gx0 + col * (bw + gap)
        y0 = gy0 + row * (bh + gap)
        active = phase >= 1 and (picked is None or name == picked)
        selected = phase >= 3 and name == picked
        outline = GREEN if selected else (AMBER if active else BORDER)
        fill = (28, 46, 36) if selected else PANEL
        d.rounded_rectangle([x0, y0, x0 + bw, y0 + bh], radius=10, fill=fill, outline=outline, width=3 if selected else 1)
        d.text((x0 + 12, y0 + 14), f"{i+1:02d}", font=MONO12, fill=DIM)
        d.text((x0 + 12, y0 + 44), name, font=MONO12, fill=FG if (active or phase == 0) else (90, 96, 104))
        if phase >= 1:
            d.line([rx1, (ry0 + ry1) // 2, x0, y0 + bh // 2], fill=(40, 80, 60) if active else (28, 34, 42), width=1)
    # panah router -> grid
    d.line([rx1, (ry0 + ry1) // 2, gx0 - 14, (ry0 + ry1) // 2], fill=AMBER if phase >= 1 else BORDER, width=2)
    d.polygon([(gx0 - 14, (ry0 + ry1) // 2), (gx0 - 24, (ry0 + ry1) // 2 - 6), (gx0 - 24, (ry0 + ry1) // 2 + 6)], fill=AMBER if phase >= 1 else BORDER)
    # kotak hasil
    d.rounded_rectangle([24, 440, W - 24, 514], radius=10, fill=PANEL, outline=GREEN if phase >= 4 else BORDER)
    if phase >= 4:
        d.text((40, 450), result_line, font=MONO14, fill=GREEN)
        d.text((40, 476), sentence, font=SANS14, fill=FG)
    else:
        d.text((40, 468), "menunggu keputusan router…" if phase < 4 else "", font=SANS14, fill=DIM)
    # progress bar tipis
    d.rectangle([24, H - 12, W - 24, H - 8], fill=(28, 34, 42))
    d.rectangle([24, H - 12, 24 + int((W - 48) * progress), H - 8], fill=RED)
    return img

queries = [
    ("jumlahkan | 2 3 4", "SUM", "EXPERT=SUM RESULT=9 ROUTER_MARGIN=1", "jumlah 2+3+4 adalah 9"),
    ("terbesar | 8 9 4", "MAX", "EXPERT=MAX RESULT=9 ROUTER_MARGIN=1", "nilai terbesar dari 8, 9, 4 adalah 9"),
]
gif_frames = []
total_steps = len(queries) * 8
step = 0
for q, picked, res, sent in queries:
    for local in range(8):
        # fase: 0-1 instruksi/token, 2 skor router, 3 pilih expert, 4-7 hasil tampil
        if local < 2:
            phase = 0
        elif local < 4:
            phase = 1
        elif local == 4:
            phase = 3
        else:
            phase = 4
        step += 1
        gif_frames.append(base_frame(q, picked if local >= 4 else None, phase, step / total_steps, res, sent).convert("P", palette=Image.ADAPTIVE, colors=64))
gif_path = os.path.join(out, "flow-15-experts.gif")
gif_frames[0].save(gif_path, save_all=True, append_images=gif_frames[1:], duration=160, loop=0, optimize=True)
print("GIF", os.path.getsize(gif_path))

# ---------- Frame terminal untuk klip WebM (animasi mengetik) ----------
# Susun daftar baris akhir (command + output), lalu reveal progresif per frame.
final_lines = []
final_lines += ["$ rb1 --version"] + read("version.txt")
final_lines += ["$ rb1 selftest"] + read("selftest.txt")
final_lines += ["$ rb1 ask releases/v0.81.0/rb1-v0.81.0-experts15.rbn jumlahkan 2 3 4"] + read("ask_sum.txt")
final_lines += ["$ rb1 ask releases/v0.81.0/rb1-v0.81.0-experts15.rbn terbesar 8 9 4"] + read("ask_max.txt")
final_lines += ["$ rb1 explain releases/v0.81.0/rb1-v0.81.0-experts15.rbn jumlahkan"] + read("explain.txt")
final_lines += ["$ curl -s http://127.0.0.1:18093/v1/version"] + [l for l in read("http.txt")[1:2]]
final_lines += ["$ curl -s -X POST http://127.0.0.1:18093/v1/ask -d '{\"prompt\":\"jumlahkan | 2 3 4\"}'"] + [l for l in read("http.txt") if l.startswith('{"answer":"EXPERT=SUM')]
full = render_terminal(final_lines, "Red Bean 1 v0.81.0 — CLI + HTTP lokal (rb1)", width=1660)
total_frames = 80
fw, fh = full.size
for i in range(total_frames):
    frac = min(1.0, (i + 1) / (total_frames * 0.86))
    reveal_h = max(60, int(fh * frac))
    frame = full.crop((0, 0, fw, reveal_h))
    canvas = Image.new("RGB", (fw, fh), "#0d1117")
    canvas.paste(frame, (0, 0))
    canvas.save(os.path.join(tmp, "frames", f"f_{i:04d}.png"))
print("FRAMES", total_frames, fw, fh)
PY

# 3) Audio prosedural (ffmpeg sine, SIMULASI nada — bukan rekaman): 8 dtk, dua nada naik
ffmpeg -hide_banner -loglevel error -y -f lavfi -i "sine=frequency=330:duration=4" -f lavfi -i "sine=frequency=440:duration=4" \
  -filter_complex "[0:a][1:a]concat=n=2:v=0:a=1,volume=0.18,afade=t=in:st=0:d=0.3,afade=t=out:st=7.5:d=0.5[a]" -map "[a]" "$TMP/audio.wav"

# 4) WebM (VP9 + Opus) 8 dtk @10 fps
ffmpeg -hide_banner -loglevel error -y -framerate 10 -i "$TMP/frames/f_%04d.png" -i "$TMP/audio.wav" \
  -c:v libvpx-vp9 -b:v 0 -crf 36 -pix_fmt yuv420p -c:a libopus -b:a 40k -shortest "$OUT/demo.webm"
echo "WEBM $(stat -c %s "$OUT/demo.webm")"

echo "ASET_SELESAI"
ls -l "$OUT"
