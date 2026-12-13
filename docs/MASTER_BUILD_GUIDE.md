# COPILOT SELF-RESUMING PHASE-BY-PHASE & UI HANDOVER SPECIFICATION (v7 FINAL)

Real-Time Temp Checkpoint (`.setup_state.tmp.md`) + Repo Master Guide -> Refresh-Proof Recovery -> Phase Gate -> UI Handover

## CRITICAL DIRECTIVE FOR GITHUB COPILOT AGENT

1. **FIRST ACTION IN PHASE 0 (Blueprint + Live Temp Tracker):** Save this entire guide as `docs/MASTER_BUILD_GUIDE.md` (committed in repo) AND create a live temporary checkpoint file `.setup_state.tmp.md` (listed in `.gitignore`).
2. **REAL-TIME STEP-BY-STEP CHECKPOINTING (REFRESH-PROOF):** Before AND after EVERY SINGLE SUB-STEP (every script created, every repo cloned/installed, every test run), immediately update `.setup_state.tmp.md` with 3 exact sections:
   - (A) DONE (verified completed items)
   - (B) IN_PROGRESS (exact command/repo running right now)
   - (C) NEXT_TODO (remaining steps)

   On any page refresh or new chat, read `docs/MASTER_BUILD_GUIDE.md` + `.setup_state.tmp.md` first, verify the IN_PROGRESS item, and resume immediately.
3. **CLEANUP RULE FOR TEMP TRACKER:** Never commit `.setup_state.tmp.md` to git. Only after Phase 5 is 100% verified and complete, ask the user: "Full setup is complete! Should I delete the temporary tracker file `.setup_state.tmp.md` now?" Delete only after user says Yes.
4. **STRICT 6-STEP PHASE LOOP:** Execute ONLY ONE PHASE AT A TIME:
   - Build (updating `.setup_state.tmp.md` at every step)
   - Run `secret_scan.sh`
   - Git commit & git push
   - STOP & ask for only that phase's credentials (via `./secrets.txt`, never in chat)
   - Make live & verify
   - Print the user handover guide (exact clicks/ports/commands)
   - HALT & ask: "Phase X is committed, pushed, and working. Should I start Phase X+1?"

## ALL 4 ROOT-CAUSE FIXES BUILT IN

- **1. Real-Time Refresh-Proof Memory:** `docs/MASTER_BUILD_GUIDE.md` (permanent repo blueprint) + `.setup_state.tmp.md` (updated before/after every single sub-step, deleted only with user permission after Phase 5).
- **2. Ubuntu + Headless OpenCV Fix:** Uses `mcr.microsoft.com/devcontainers/base:ubuntu` + `libgl1 libglib2.0-0 libsm6 libxext6 libxrender1 ffmpeg` and strictly enforces `opencv-python-headless` (eliminating Alpine musl & `libGL.so.1` errors).
- **3. Groq/Hermes "Request Payload Too Large" Fix:** Block `openai/gpt-oss-20b`. Configure Groq primary `llama-3.3-70b-versatile` (128k context) + immediate Gemini fallback `gemini-2.5-flash` (1M context window) on HTTP 413/429, plus `max_tool_output_chars: 6000` and auto-compaction at 60% context.
- **4. Dual Web UIs (Private Ports):** Port 9119 for Hermes Agent Web UI and Port 5678 for n8n Visual UI.

## 1. MANDATORY SAFETY, RECOVERY & HANDOVER RULES

### Rule 1 - Continuous Temp Checkpointing

Update `.setup_state.tmp.md` before starting any sub-step (mark IN_PROGRESS) and immediately upon completion (move to DONE). On refresh, read `docs/MASTER_BUILD_GUIDE.md` and `.setup_state.tmp.md` first so zero work is lost or duplicated. Ask user permission at the end of Phase 5 before deleting `.setup_state.tmp.md`.

### Rule 2 - Strict 1-Phase Gate + User Handover Guide

Never auto-advance to the next phase. After making a phase live, explain in simple words:

1. What is live.
2. Exact step-by-step clicks/links/commands to open or use it (Hermes UI 9119, Telegram, n8n UI 5678).
3. Ask permission before starting the next phase.

### Rule 3 - Zero-Leak Vault (No Secrets in Chat)

Never ask the user to paste keys in chat. Ask the user to drop/update `./secrets.txt` in workspace root (gitignored), then run `bash scripts/import_secrets.sh`. It merges keys into `~/.hermes/.env`, chmods it to 600, normalizes Gemini key 1..3 and Groq key 1..3, and shreds `./secrets.txt`.

### Rule 4 - RAM Protection & 2-Fail Rule

Install repos and run heavy tasks strictly ONE AT A TIME with `--no-cache-dir` (2-Core / 8GB RAM). Max 2 attempts per command/repo (mark `SKIPPED (reason)` on 2nd fail). Always run `bash scripts/secret_scan.sh` before every git commit and git push.

## 2. PHASE-BY-PHASE EXECUTION & USER HANDOVER PLAN

### PHASE 0 - Save Master Guide + Temp Tracker + Ubuntu Devcontainer & OpenCV Fix

- Save Blueprint & Temp Tracker First:
  - Write this complete guide to `docs/MASTER_BUILD_GUIDE.md`.
  - Create `.setup_state.tmp.md` with DONE / IN_PROGRESS / NEXT_TODO.
  - Ensure `.gitignore` blocks `*.tmp.md` and `.setup_state.tmp.md`.
- Create `.devcontainer/devcontainer.json` using:
  - `mcr.microsoft.com/devcontainers/base:ubuntu`
  - Features: docker-in-docker, github-cli, node:20, python:3.11
  - Private forwarded ports `[9119, 5678]` for Hermes Web UI and n8n UI
  - `"TZ": "Asia/Kolkata"`
  - `"postStartCommand": "bash scripts/session_start.sh"`
- Install Ubuntu system libraries:

```bash
sudo apt-get update && sudo apt-get install -y --no-install-recommends libgl1 libglib2.0-0 libsm6 libxext6 libxrender1 ffmpeg blender rclone jq curl git build-essential
```

- Update `.setup_state.tmp.md`, commit, and push:

```bash
git add .gitignore docs/MASTER_BUILD_GUIDE.md .devcontainer/devcontainer.json
git commit -m "Phase 0: Master build guide, Ubuntu devcontainer & OpenCV libs"
git push
```

**Phase 0 Gate & Copilot Handover Guide**

Verify Ubuntu OS, `ffmpeg`, `blender`, and GitHub push. If needed, guide the user to run `gh auth login`. Explain:

- `docs/MASTER_BUILD_GUIDE.md` and `.setup_state.tmp.md` now track live progress across refreshes.
- Codespaces Ports tab uses Private visibility for 9119 and 5678.
- A container rebuild may be needed for the Ubuntu image.

Then STOP and ask:

> "Phase 0 is committed, pushed, and verified. Should I start Phase 1?"

### PHASE 1 - Workspace Skeleton, Safety Scripts & 2-Hour Auto-Stop Timer

- Ensure `.gitignore` blocks:
  - `.env`
  - `*.env`
  - `*secret*`
  - `secrets.txt`
  - `*.tmp.md`
  - `auth_state/`
  - `node_modules/`
  - `out/`
  - `logs/`
  - `*.mp4`
  - `*.mp3`
  - `*.zip`
  - `__pycache__/`
  - `venv/`
  - `.venv/`
- Create folders `scripts/`, `hermes-skills/`, `out/`.
- Create:
  - `scripts/check_secret.sh`
  - `scripts/secret_scan.sh`
  - `scripts/import_secrets.sh`
    - Merge keys into `~/.hermes/.env`
    - `chmod 600`
    - Normalize Gemini key 1..3 and Groq key 1..3
    - Auto-generate `N8N_ENCRYPTION_KEY`
    - Shred `./secrets.txt`
  - `scripts/session_timer.sh`
    - 7200-second auto-stop
    - 6600-second Telegram alert
  - `scripts/stop_session.sh`
  - `scripts/session_start.sh`
- Update `.setup_state.tmp.md` after each script.
- Run `bash scripts/secret_scan.sh`, commit, and push.

**Phase 1 Gate & Copilot Handover Guide**

Test the safety scripts and explain clearly:

1. The daily 2-hour auto-stop timer protects the 60 free Codespace hours.
2. Manual early stop: `bash scripts/stop_session.sh`.
3. Safe `./secrets.txt` drop workflow.

Then STOP and ask:

> "Phase 1 is committed, pushed, and working. Should I start Phase 2?"

### PHASE 2 - Hermes Core + Web UI (Port 9119) + Context-Overflow Fix + Python Tools + Telegram

- Install Hermes Agent:

```bash
curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash
```

- Install the Groq-provider plugin if supported.
- Create:
  - `scripts/start_hermes.sh`: start Hermes gateway + Web UI/Dashboard bound to `0.0.0.0:9119`
  - `scripts/stop_hermes.sh`
- Create `~/.venvs/tools` and install one by one with `--no-cache-dir`:
  - `opencv-python-headless`
  - `numpy`
  - `edge-tts`
  - `yt-dlp`
  - `pillow`
  - `reportlab`
  - `pytrends`
  - `instaloader`
- Verify:

```bash
python -c "import cv2, edge_tts, reportlab, PIL"
```

- Update `.setup_state.tmp.md`, run `bash scripts/secret_scan.sh`, commit, and push.

**Phase 2 Gate & Copilot Handover Guide**

STOP and ask the user to drop `./secrets.txt` with:

- `GROQ_API_KEY_1..3`
- `GEMINI_API_KEY_1..3`
- `TELEGRAM_BOT_TOKEN`
- `TELEGRAM_ALLOWED_USERS`

Import secrets and configure `~/.hermes/config.yaml` with:

- Groq primary: `llama-3.3-70b-versatile`
- Never use `openai/gpt-oss-20b`
- Gemini fallback: `gemini-2.5-flash` (1M context)
- `max_tool_output_chars: 6000`
- Auto-compact at 60%

Verify:

- HTTP 200 on all 6 keys
- Hermes gateway + Web UI on port 9119
- Telegram `/start` reply
- One sample Hindi audio, image, and PDF in `out/`

Explain:

1. Open Hermes Web UI via Codespaces Ports -> Port 9119 -> Globe icon (Private visibility), and describe the tabs.
2. Use `/new` in Telegram before heavy tasks.
3. Start/stop Hermes UI.

Then STOP and ask:

> "Phase 2 (Hermes + Web UI + Telegram + 6 AI Keys) is committed, pushed, and live working. Should I start Phase 3?"

### PHASE 3 - Sequential Installation of 16 Repositories & 4 Hermes Skills

Clone into `/workspaces/repos/` and install strictly ONE REPO AT A TIME. Update `.setup_state.tmp.md` before and after EACH of the 16 repos so a refresh resumes on the exact repository number.

Replace `opencv-python` with `opencv-python-headless` in any repository requirements. Do NOT install removed repos:

- NovaClip
- hyperframes
- free_stick_man_video_skill
- VoiceStudio
- penpot

| Group | Repository (16 exact targets) | Install mode, OpenCV fix & purpose |
|---|---|---|
| A: Video | `atharv01h/Stickman-Studio` | Clone + local venv + force `opencv-python-headless` (2D stickman reels) |
| A: Video | `RobLe3/cc-blender-skill` | Clone + local setup (3D mechanical reels via headless Blender) |
| A: Video | `Automate-Animation/synctoon` | Clone + local venv + force `opencv-python-headless` (2D anime lip-sync) |
| A: Video | `kajisho5/ffmpeg-skill` | Clone + local setup (audio/video merge, subtitles) |
| B: Voice/Web | `souzatharsis/podcastfy` | Clone + local venv (2-person podcast audio) |
| B: Voice/Web | `unclecode/crawl4ai` | Clone + local venv + `playwright install chromium --with-deps` |
| B: Voice/Web | `browser-use/browser-use` | Clone + local venv (headless Chromium automation) |
| C: Docs/Design | `presenton/presenton` | Clone + setup (PDF/slide decks; mark INSTALLED if >2GB RAM) |
| C: Docs/Design | `gitroomhq/postiz-app` | CLONE ONLY (do not start; reserved for later) |
| C: Docs/Design | `polotno-project/polotno-studio-app` | Clone + local `node_modules` (covers/thumbnails) |
| C: Docs/Design | `lucide-icons/lucide` | CLONE ONLY (icon assets library) |
| C: Docs/Design | `magicuidesign/magicui` | CLONE ONLY (landing page UI components) |
| D: Leads/SEO | `omkarcloud/google-maps-scraper` | Clone + local venv (B2B leads scraper) |
| D: Leads/SEO | `GeneralMills/pytrends` | Clone + link to `~/.venvs/tools` (Google Trends SEO) |
| D: Leads/SEO | `instaloader/instaloader` | Clone + link to `~/.venvs/tools` (IG hashtag research) |
| D: Leads/SEO | `public-api-lists/public-api-lists` | CLONE ONLY (free API directory reference) |

Write 4 compact Hermes skills (<120 lines each):

- `video_studio_2d_3d.md`
- `viral_seo_optimizer.md`
- `gumroad_trend_and_cover.md`
- `daily_factory_sop.md`

Place them in both `~/.hermes/skills/` and `hermes-skills/`.

- Update `.setup_state.tmp.md`.
- Run `bash scripts/secret_scan.sh`.
- Commit and push.

**Phase 3 Gate & Copilot Handover Guide**

Run smoke checks on `pytrends`, `crawl4ai`, and `browser-use`.

Explain:

- Which repos are installed vs skipped.
- Exact prompt examples to trigger each skill from Telegram or Hermes Web UI.
- Where outputs are saved (`out/`).

Then STOP and ask:

> "Phase 3 (16 repos + 4 skills) is committed, pushed, and verified working. Should I start Phase 4?"

### PHASE 4 - n8n Visual UI (Port 5678) + Supabase Postgres + Hermes MCP Bridge

- Create `scripts/start_n8n.sh`:
  - Use `docker.n8n.io/n8nio/n8n:latest`
  - Private port 5678
  - Read Postgres and encryption keys from `~/.hermes/.env`
  - Set Codespaces `WEBHOOK_URL`
  - Set `N8N_EDITOR_BASE_URL`
- Create `scripts/stop_n8n.sh`.
- Update `.setup_state.tmp.md`.
- Run `bash scripts/secret_scan.sh`.
- Commit and push.

**Phase 4 Gate & Copilot Handover Guide**

STOP and ask the user to drop `./secrets.txt` with Supabase Postgres credentials:

- `DB_POSTGRESDB_HOST`
- `DB_POSTGRESDB_PORT`
- `DB_POSTGRESDB_DATABASE`
- `DB_POSTGRESDB_USER`
- `DB_POSTGRESDB_PASSWORD`

Import secrets, start n8n, and verify:

- `localhost:5678/healthz` returns 200
- Postgres connection works

Guide the user:

1. Open n8n Visual UI via Ports -> Port 5678 -> Globe icon.
2. In n8n UI: Settings -> MCP Access -> copy `N8N_MCP_TOKEN`, then drop it via `./secrets.txt`.
3. Verify Hermes chat lists n8n workflows.

Then STOP and ask:

> "Phase 4 (n8n UI + Supabase + MCP Bridge) is committed, pushed, and live working. Should I start Phase 5?"

### PHASE 5 - Cloudflare D1, Google Drive Sync, GitHub Memory Backup & Temp Cleanup

- Create `scripts/d1_log.sh`:
  - Cloudflare D1 REST API logger
- Create `scripts/sync_out.sh`:
  - `rclone move` to `gdrive:Content_Bank`
- Create `scripts/backup_memory.sh`:
  - Push `skills/`, `memories/`, and `config.yaml` to private repo `my-hermes-memory`
  - Run secret scan first
- Update `.setup_state.tmp.md`.
- Run `bash scripts/secret_scan.sh`.
- Commit and push.

**Phase 5 Gate, Final Handover & Temp File Cleanup**

STOP and ask the user to drop `./secrets.txt` with:

- `CLOUDFLARE_ACCOUNT_ID`
- `CLOUDFLARE_D1_DB_ID`
- `CLOUDFLARE_API_TOKEN`

Guide the user if rclone configuration is needed for Google Drive.

Then:

- Create `leads` and `content_logs` tables in D1.
- Test insert/select/delete.
- Test rclone sync to `gdrive:Content_Bank`.
- Run `backup_memory.sh`.
- Run final `secret_scan.sh`.
- Commit and push.
- Print a complete daily operation cheat sheet:
  - Daily 2-hour start
  - Hermes UI 9119
  - n8n UI 5678
  - Telegram commands
  - Safe shutdown
- Ask permission to delete `.setup_state.tmp.md`.
- Before running `bash scripts/stop_session.sh`, delete the tracker only after the user says Yes.

## COPY-PASTE THIS SINGLE LINE TO START (OR RESUME AFTER REFRESH) IN COPILOT

Read the attached PDF completely. First, save this entire guide as `docs/MASTER_BUILD_GUIDE.md` and create `.setup_state.tmp.md` (gitignored) to track DONE, IN_PROGRESS, and NEXT_TODO in real time (or if resuming after a refresh, read `docs/MASTER_BUILD_GUIDE.md` and `.setup_state.tmp.md` first to verify state and continue). Update `.setup_state.tmp.md` before and after EVERY sub-step, and ask my permission to delete `.setup_state.tmp.md` only after Phase 5 is complete. Obey the Strict Phase Gate & User Handover Protocol: execute ONLY ONE phase at a time, commit & push after each phase, ask for credentials via `./secrets.txt`, make the phase live working, give me a clear step-by-step handover guide, and STOP to ask permission before starting the next phase. Begin Phase 0 now.
