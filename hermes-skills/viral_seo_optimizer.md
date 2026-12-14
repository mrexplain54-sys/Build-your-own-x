---
name: viral-seo-optimizer
description: "Research trends and SEO opportunities with pytrends, instaloader, and local API references."
version: 1.0.0
author: Copilot SDK
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [SEO, Trends, Research, Leads]
    related_skills: []
---

# Viral SEO Optimizer

## When to use

Use for keyword research, trend comparison, hashtag research, competitor
content ideas, and lead-generation planning.

## Inputs

Request the target country, language, topic, date range, and desired output.
If omitted, default to the current month, English, and a 30-day range.

## Workflow

1. Define 5-10 seed queries and 3-5 content angles.
2. Use `/workspaces/repos/pytrends` for Google Trends data and
   `/workspaces/repos/instaloader` for public Instagram hashtag research.
3. Use `/workspaces/repos/public-api-lists` only as a reference for available
   public APIs; do not call a paid or authenticated API without permission.
4. Compare search interest, seasonality, rising queries, and post frequency.
5. Rank opportunities by demand, competition, novelty, and fit.
6. Produce a concise report with sources, assumptions, and a 7-day content
   calendar.
7. Save results to `out/<slug>/seo_report.md` and CSV data to
   `out/<slug>/data/`.

## Commands

```bash
/home/codespace/.venvs/tools/bin/python -c \
  "import pytrends, instaloader; print('tools ready')"
```

## Guardrails

- Respect rate limits and public-site terms.
- Never scrape private accounts or restricted content.
- Do not present an estimate as measured fact.
- If a source is unavailable, report the gap rather than inventing data.
