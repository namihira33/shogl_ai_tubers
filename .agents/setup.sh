#!/usr/bin/env bash
set -euo pipefail

# Strip non-interactive early-return guard from ~/.bashrc so PATH/exports apply in scripts.
touch "$HOME/.bashrc"
sed -i '/case \$- in/,/esac/d' "$HOME/.bashrc" 2>/dev/null || true
for line in \
  'export PATH="$HOME/.local/bin:$PATH"' \
  'export GODOT_EXE="$HOME/.local/bin/godot"' \
  'export KOMA_PYTHON="python3"' \
  'export LOCALAPPDATA="$HOME/.local/share"'; do
  grep -qxF "$line" "$HOME/.bashrc" || echo "$line" >> "$HOME/.bashrc"
done

export PATH="$HOME/.local/bin:$PATH"
export GODOT_EXE="$HOME/.local/bin/godot"
export KOMA_PYTHON="python3"
export LOCALAPPDATA="$HOME/.local/share"

# Install required OS packages only when missing.
missing_pkgs=()
for pkg in ffmpeg fonts-noto-cjk mesa-vulkan-drivers libegl1 libgl1-mesa-dri libgles2 xvfb xauth unzip build-essential python3-dev; do
  if ! dpkg -s "$pkg" >/dev/null 2>&1; then
    missing_pkgs+=("$pkg")
  fi
done
if [ "${#missing_pkgs[@]}" -gt 0 ]; then
  sudo DEBIAN_FRONTEND=noninteractive apt-get update
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y "${missing_pkgs[@]}"
fi

# Ensure expected Noto CJK Bold font paths exist.
if [ ! -e /usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc ]; then
  src=$(find /usr/share/fonts -name 'NotoSansCJK-Bold.ttc' -print -quit 2>/dev/null || true)
  if [ -n "$src" ]; then
    sudo mkdir -p /usr/share/fonts/opentype/noto
    sudo ln -sf "$src" /usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc
  fi
fi
if [ ! -e /usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc ]; then
  src=$(find /usr/share/fonts -name 'NotoSerifCJK-Bold.ttc' -print -quit 2>/dev/null || true)
  if [ -n "$src" ]; then
    sudo mkdir -p /usr/share/fonts/opentype/noto
    sudo ln -sf "$src" /usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc
  fi
fi

# Install Godot 4.8-stable (Linux x86_64) if missing or different version.
GODOT_BIN="$HOME/opt/godot/Godot_v4.8-stable_linux.x86_64"
mkdir -p "$HOME/opt/godot" "$HOME/.local/bin"
if [ ! -x "$GODOT_BIN" ] || ! "$GODOT_BIN" --version 2>/dev/null | grep -q '^4\.8\.stable'; then
  tmp_zip=$(mktemp /tmp/godot48-XXXXXX.zip)
  trap 'rm -f "$tmp_zip"' EXIT
  curl -fL -o "$tmp_zip" "https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip"
  unzip -o "$tmp_zip" -d "$HOME/opt/godot"
  chmod +x "$GODOT_BIN"
  rm -f "$tmp_zip"
  trap - EXIT
fi
ln -sfn "$GODOT_BIN" "$HOME/.local/bin/godot"

# Prepare private local data root (no private assets are stored in Git).
mkdir -p "$LOCALAPPDATA/AI-Orchestra/Koma/episodes/daily01"

# Install Python 3.12 dependencies idempotently.
if ! python3 -c "
import importlib.metadata as m, numpy, shogi, cshogi, PIL, moderngl, glcontext, pyrr, multipledispatch, soundfile, soxr, imageio_ffmpeg, cv2
expected = {
    'numpy': '1.26.4',
    'python-shogi': '1.2.2',
    'cshogi': '1.3.6',
    'Pillow': '11.3.0',
    'moderngl': '5.12.0',
    'glcontext': '3.3.0',
    'pyrr': '0.10.3',
    'multipledispatch': '1.0.0',
}
for pkg, ver in expected.items():
    assert m.version(pkg) == ver, f'{pkg} {m.version(pkg)} != {ver}'
" >/dev/null 2>&1; then
  python3 -m pip install --no-input \
    "numpy==1.26.4" \
    "python-shogi==1.2.2" \
    "cshogi==1.3.6" \
    "Pillow==11.3.0" \
    "moderngl==5.12.0" \
    "glcontext==3.3.0" \
    "pyrr==0.10.3" \
    "multipledispatch==1.0.0" \
    soundfile \
    soxr \
    imageio-ffmpeg \
    opencv-python-headless
fi

godot --version >/dev/null
ffmpeg -version >/dev/null
ffprobe -version >/dev/null
python3 -c "import numpy, shogi, cshogi, PIL, moderngl, glcontext, pyrr, soundfile, soxr, cv2; print('SHOGI_STUDIO_ENV_OK')"
