---
name: daily-factory-sop
description: "Run a daily content factory from idea to verified output with a repeatable SOP."
version: 1.0.0
author: Copilot SDK
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [SOP, Content, Automation, Factory]
    related_skills: []
---

# Daily Factory SOP

## When to use

Use for a daily content batch, recurring production schedule, or end-to-end
factory run across research, script, media, and publishing-ready output.

## Daily workflow

1. Read the user's target channel, audience, language, and daily quota.
2. Use `viral-seo-optimizer` to select the strongest topic.
3. Produce a 30-second or 60-second script with hook, body, proof, and CTA.
4. Use `video-studio-2d-3d` for the selected video route.
5. Use `gumroad-trend-and-cover` if the batch includes a digital product.
6. Save all artifacts under `out/<date>/<slug>/`.
7. Create `manifest.json` with topic, source, script, media, status, and final
   paths.
8. Validate every output:
   - Script: non-empty and language-correct
   - Audio: playable and duration matches
   - Video: probe succeeds and dimensions are expected
   - Image/PDF: open and inspect dimensions or pages
9. Report completed, skipped, and failed items with exact reasons.

## Stop conditions

- Missing credentials or required source data
- A second failed install or network download
- A validation failure that cannot be resolved without changing scope
- A request to publish or send external messages without explicit approval

## Output

Return a summary table, the manifest path, and direct paths to final files.
