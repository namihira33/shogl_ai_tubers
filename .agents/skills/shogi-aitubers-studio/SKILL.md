---
name: shogi-aitubers-studio
description: Workflows, Drive folder IDs, privacy rules, and Godot 4.8 / Mesa EGL rendering & audio alignment commands for the 将棋AITubers (Shogi AITubers) project.
---
# Shogi AITubers Studio Workflow

## Privacy & Policy Constraints
- **Private assets**: Keep all `.vrm`, voice WAVs, `piece.wav`, and rendered `.mp4` videos strictly inside local non-tracked storage (e.g., `/home/antigravity/koma/` and `$LOCALAPPDATA/AI-Orchestra/Koma/episodes/daily01`). Never commit `.vrm`, `.wav`, or `.mp4` files to Git or share them publicly.
- **Google Drive safety**: Never overwrite, rename, or delete existing Drive files/folders. Save new outputs into newly created subfolders. Throttle `gdrive` calls (~1.5s spacing) and retry with backoff on HTTP 403 `rateLimitExceeded`.
- **No unapproved billing / publishing**: Do not call Gemini TTS APIs, generate billed audio, create unrequested spin-offs, or upload to YouTube without explicit user approval.
- **Honesty**: Never claim an uninvoked model (e.g., Gemini Neon) reviewed a script, and never claim unverified book text or engine evaluations.

## Key Google Drive References
- Work root (`02_shogi-aituber`): `1b9b1ulrdb50NJ4rNOhtmHBOXmk4ORbuZ` (`STATE.md` inside)
- 3D / Godot assets: `1YuKE5h9dsqrx1bkdjBtNknrUdDi0dXlh`
- Past episodes / scripts / voices: `1qXuDfckJE8poNLpZOILFEELcU5dLBLtP`
- Original `piece.wav` (`48000 Hz / 16-bit / mono PCM / 0.48s`): `1z7DSpXhAXiW6CRZwRqEGRrAOU6bJbsI4`
- Episode root (`20261230_明日斗流ひねり飛車_通常本編`): `1gRceAprT19a6WNdSqLUdIkulZhwC6Gko`
  - `07_本編制作_改稿・検証・3D試写_v2_20261230`: `16hNJV0j_B_BfHmjyYgbdekGTCgvO51s_`
  - `08_本編制作_対局と表情の3D試写_v3`: `1EBcT2zpxb1LCYWY8MrpsXrNg9XP5txPL`
  - `09_本編制作_明日斗流ひねり飛車_全編_v4`: `1XxUUov6YgV0rNbepugGjM3sZh06x_snc`
  - `10_v4_別環境再現検品・駒音確認_20261231`: `1Vjmg9C2p4vbTMdKwRq1RPYeGvO-YAVvB`

## Local Environment Variables
Configured by `.agents/setup.sh`:
- `PATH`: includes `$HOME/.local/bin` (`godot` -> Godot 4.8-stable)
- `GODOT_EXE`: `$HOME/.local/bin/godot`
- `KOMA_PYTHON`: `python3`
- `LOCALAPPDATA`: `$HOME/.local/share`

Fonts required by `typekit.py` / `edit.py`:
- `/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc`
- `/usr/share/fonts/opentype/noto/NotoSerifCJK-Bold.ttc`

## Common Verification Commands (`Hineri-Studio-v4`)
Unpack `Hineri-Studio-v4.zip` outside the repo (e.g., `/home/antigravity/koma/Hineri-Studio-v4`), then:

```bash
cd /home/antigravity/koma/Hineri-Studio-v4
sha256sum -c SHA256SUMS
SAMPLE_ONLY=1 bash take.sh images01   # 32 proof scenes via Godot 4.8 + Mesa llvmpipe EGL
```

For post-recording TTS audio QA (after running `Hineri-Gemini-TTS-v4.ipynb` in Colab):

```bash
python3 align_audio.py /path/to/Voices.zip new_audio
```

For full episode encoding (only when not already running elsewhere):

```bash
bash take.sh episode01
```
