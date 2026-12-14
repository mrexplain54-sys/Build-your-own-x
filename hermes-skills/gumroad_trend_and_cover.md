---
name: gumroad-trend-and-cover
description: "Find Gumroad product opportunities and create cover concepts from trend data."
version: 1.0.0
author: Copilot SDK
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [Gumroad, Trends, Covers, Ecommerce]
    related_skills: []
---

# Gumroad Trend and Cover

## When to use

Use for digital-product ideas, Gumroad niche validation, cover concepts, and
thumbnail briefs.

## Workflow

1. Ask for the target audience, product type, budget, and desired style.
2. Use `viral-seo-optimizer` data to identify rising themes and intent.
3. Score each idea by urgency, buyer clarity, differentiation, and likely
   production effort.
4. Select the strongest idea and define:
   - Product promise
   - Three buyer pains
   - Three cover headlines
   - Visual hierarchy
   - Color and typography direction
5. Use `/workspaces/repos/polotno-studio-app` or `/workspaces/repos/Presenton`
   for a local design workflow when appropriate.
6. Create a 1600x900 cover or a 9:16 thumbnail, then save source and preview
   files under `out/<slug>/`.
7. Return the ranked ideas, selected concept, cover brief, and final paths.

## Guardrails

- Do not claim a product will sell or quote unverified market volume.
- Avoid copying a competitor's exact artwork, headline, or trademark.
- Use only licensed or locally available fonts and assets.
- If a requested platform is unavailable, explain the limitation and provide a
  production-ready brief instead.
