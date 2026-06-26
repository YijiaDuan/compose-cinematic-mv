# compose-cinematic-mv

> *"I have a piece of music and an image in my head, and I want one of those cinematic mood clips — but doing it by hand (stills, video, beat-matched cuts) eats a whole day per clip."*

**One imagery prompt + one piece of music → a beat-synced vertical cinematic short. Music-first, cut-on-the-beat: Seedream stills + Kling video + ffmpeg, fully automated.**

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-ffmpeg-black.svg)](https://ffmpeg.org)
[![Seedream + Kling](https://img.shields.io/badge/Seedream%204.0%20%2B%20Kling-API-orange.svg)](https://www.volcengine.com/product/ark)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-Skill-blueviolet)](https://claude.ai/code)

&nbsp;

A skill for [Claude Code](https://claude.ai/code). Give it an imagery idea ("you dive into a thousand-year-sunken Atlantis") and Claude runs the recipe: **first** find a track that fits the mood → analyze its strong beats → align the cut points to those beats → generate each shot's first frame with Seedream 4.0 → animate each frame with Kling → assemble on the beat grid with ffmpeg and lay the music under it. The aesthetic is learned from Xiaohongshu creator *Rainshae* ("a tiny lone figure in a vast, unfamiliar world") — it **distills the pattern and invents new scenes, never copies** the originals.

Core belief: **the feeling comes from cuts riding the music, with short information-dense shots — not from a few pretty stills.** So it is **music-first and beat-synced.** Tradeoff: it depends on two **paid APIs** (Seedream / Kling) and is currently a macOS workflow.

[Install](#install) · [Usage](#usage) · [What it does](#what-it-does) · [Examples](#examples) · [Pitfalls](#pitfalls) · [中文](README.md)

---

## Install

```bash
# Global (recommended)
git clone https://github.com/YijiaDuan/compose-cinematic-mv \
  ~/.claude/skills/compose-cinematic-mv

# Or project-local
mkdir -p .claude/skills
git clone https://github.com/YijiaDuan/compose-cinematic-mv \
  .claude/skills/compose-cinematic-mv
```

### Requirements

- **macOS** with `ffmpeg` / `ffprobe`, `curl`, `openssl`, `bc` (`brew install ffmpeg`)
- **Volcengine Ark** `ARK_API_KEY` (Seedream 4.0 text-to-image), with the Seedream model **activated** in the console
- **Kling open platform** `KLING_AK` / `KLING_SK` (image-to-video), with an **API resource pack purchased**
- Credentials live in `~/.config/rainshae-mv/credentials.env` (`chmod 600`) — never in the repo, never in chat:

```bash
mkdir -p ~/.config/rainshae-mv
cat > ~/.config/rainshae-mv/credentials.env <<'EOF'
ARK_API_KEY=your_ark_key
KLING_AK=your_kling_ak
KLING_SK=your_kling_sk
EOF
chmod 600 ~/.config/rainshae-mv/credentials.env
```

---

## Usage

In Claude Code, give an imagery + mood:

```
Make me a short film: you dive into a thousand-year-sunken Atlantis
```

Or any equivalent:

- "music-first, make a beat-synced mood clip about X"
- "use that 'tiny human in a vast unfamiliar world' style, generate an MV"
- "1928, you wake on the Trans-Siberian night train, endless snow and aurora outside"

Claude matches the skill and runs the whole pipeline music-first. You only: pick the scene/track direction, glance at the stills for any reshoots, collect the final cut.

---

## What it does

```
imagery/mood  ─►  design an original scene (year + 2nd-person, 3:4)
                      │
                      ▼
            find matching music FIRST  ─►  find_beats → downbeats (cut points)
                      │
                      ▼
            plan shots ON the beats (short, one distinct clip each)
                      │
                      ▼
      Seedream 4.0 first-frames (parallel) ──► eyeball them
                      │
                      ▼
      Kling image-to-video (≤5 concurrent, short clips) — one per shot
                      │
                      ▼
      ffmpeg trim + concat on beats + music with fades  ─►  vertical cut
```

Output: a **3:4 vertical, ~25–27s** mp4 whose cuts land on the music's strong beats.

---

## Examples

Three original scenes made with this skill (click to play on GitHub):

| Scene | Music | Clip |
| --- | --- | --- |
| 3024 — you dive into the sunken **Atlantis** | Debussy, *La Cathédrale engloutie* | [▶ example-1-atlantis.mp4](examples/example-1-atlantis.mp4) |
| 1928 — waking on the **Trans-Siberian** night train, endless snow & aurora | Rachmaninoff, *Vocalise* | [▶ example-2-siberia-night-train.mp4](examples/example-2-siberia-night-train.mp4) |
| 832 — through a sandstorm into the deserted **moon-city** | Satie, *Gnossienne No.1* | [▶ example-3-moon-city.mp4](examples/example-3-moon-city.mp4) |
| 2371 — the last **lighthouse keeper** watching a sunken city wake at low tide | Debussy, *Clair de Lune* | [▶ example-4-lighthouse.mp4](examples/example-4-lighthouse.mp4) |

> All music is public-domain (archive.org). Example clips are style demos only.

---

## Why this pipeline

| Naive approach | Why it fails | This skill |
| --- | --- | --- |
| Stills first, then music | Cuts don't match the music — no "feeling" | **Music-first**: track, then beats, then shots |
| 5s per shot | Low info, boring | ~2–3s, short and dense |
| Cut by feel | Off the rhythm | `find_beats` → cut **on the beat** |
| Re-cut one clip into many shots | Repetitive, cheap | **One distinct clip per shot** |
| Copy the creator's scenes | Plagiarism, pointless | Distill the **pattern**, invent **new** scenes |

---

## Good fit / bad fit

| Good fit ✅ | Bad fit ❌ |
| --- | --- |
| "Tiny human in a vast unfamiliar world" mood pieces | Realistic narrative / dialogue / acting |
| Beat-synced atmospheric MVs | Precise lip-sync or complex action |
| Vertical 3:4, 20–30s short-video format | Long-form or widescreen theatrical work |
| Personal work with public-domain music | Commercial use (verify licensing yourself) |

---

## Pitfalls

- **A local proxy breaks the APIs.** With Clash etc., TLS to Volcengine/Kling gets reset. Add DIRECT rules for `volces.com`/`klingai.com` in rule mode; **always download results with `curl --noproxy '*'`** (result CDNs aren't covered and get MITM'd).
- **Account setup is the real blocker.** Ark: activate the Seedream model (`ModelNotOpen`). Kling: buy an **API** resource pack (`1102` — distinct from consumer credits).
- **Kling caps concurrency at 5** (`1303` on the 6th). Submit in batches of ≤5.
- **Window shots from inside a vehicle**: image-to-video tends to freeze the view outside — prompt explicitly "the scenery outside slides past while the subject stays still" for parallax.
- **Don't use noisy old recordings.** archive.org "Great 78 Project" (`78_`/`gbia`) has heavy hiss; verify the noise floor first.
- **Scripts take prompts with no double-quotes** (inline JSON).

---

## Project layout

```
compose-cinematic-mv/
├── SKILL.md                      # the AI-facing playbook (root; auto-loaded)
├── README.md / README_EN.md      # human-facing
├── LICENSE                       # MIT
├── reference/style-patterns.md   # Rainshae style pattern + "imagery engine"
├── scripts/
│   ├── find_beats.sh             # audio → downbeat times (ffmpeg RMS envelope)
│   ├── gen_image.sh              # Seedream 4.0 text-to-image (curl, parallel)
│   ├── kling.sh                  # Kling image-to-video submit/poll (openssl JWT)
│   └── assemble.sh               # beat-synced trim + concat + music
└── examples/                     # three generated showcase clips
```

> No `prompts/` or `tools/` — it's "four shell scripts + a playbook," kept lean. All scripts are **python-free** (python throws intermittent permission errors in this sandbox, so everything is bash/curl/openssl).

---

## FAQ

**Windows / Linux?** It's a macOS workflow today. The core is ffmpeg/curl/openssl, so porting is feasible but untested.

**Must it be Seedream + Kling?** Those are wired up now. Swap any text-to-image / image-to-video API by editing `gen_image.sh` / `kling.sh`; the pipeline is unchanged.

**Does it copy the original creator?** No — the skill explicitly distills the *pattern* and invents new scenes; `reference/style-patterns.md` is that "imagery engine."

---

## License

[MIT](LICENSE) © Yijia Duan. Example music: public-domain recordings from archive.org.
