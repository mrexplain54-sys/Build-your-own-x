---
name: video-studio-2d-3d
description: "Build 2D or 3D short-form videos with Stickman Studio, synctoon, Blender, and ffmpeg."
version: 1.0.0
author: Copilot SDK
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Video, Animation, Blender, FFmpeg]
    related_skills: []
---

# Video Studio 2D/3D

## When to use

Use for vertical reels, 2D stickman animation, anime lip-sync, 3D mechanical
shots, subtitle or audio merges, and final export to `out/`.

## Workflow

1. Confirm the requested format, duration, language, aspect ratio, and output
   name. Default to 9:16, 30-60 seconds, and `out/<slug>/`.
2. Choose the smallest capable route:
   - 2D stickman: `/workspaces/repos/Stickman-Studio`
   - 2D lip-sync: `/workspaces/repos/synctoon`
   - 3D/Blender: `/workspaces/repos/cc-blender-skill`
   - Audio/video merge and captions: `/workspaces/repos/ffmpeg-skill`
3. Inspect the selected repository's README and local environment before
   execution. Never modify repository source unless the user requests it.
4. Run the selected tool from its local virtual environment. Use
   `opencv-python-headless` only; never install `opencv-python`.
5. Save intermediate files under `out/<slug>/work/` and final media under
   `out/<slug>/`.
6. Verify the result with `ffprobe` or the repository's own validator. Report
   duration, dimensions, codec, frame rate, and file path.

## Commands

```bash
cd /workspaces/repos/ffmpeg-skill
python3 scripts/_contract.py doctor

cd /workspaces/repos/Stickman-Studio
.venv/bin/python main.py --help

cd /workspaces/repos/synctoon
.venv312/bin/python core/create_animation.py --help
```

## Failure handling

- Stop on missing input, credentials, or unsupported format.
- Retry a failed install once; on a second failure, mark it skipped and explain
  the exact error.
- Do not claim a video is valid without probing the written output.
