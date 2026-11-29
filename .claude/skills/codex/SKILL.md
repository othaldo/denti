---
name: codex
description: Delegate a task to the locally installed OpenAI Codex CLI (`codex exec`). Use when Claude wants to hand off a self-contained coding job, get a second-opinion code review of uncommitted changes, or generate/edit raster images (item icons, sprites, arena art, mockups) — Codex has built-in image generation, Claude does not. Triggers on "frag Codex", "lass Codex", "an Codex senden", "Bild erzeugen/generieren", "Codex review", or whenever painted art is needed.
---

# Codex delegation

Codex CLI is installed globally via npm (`@openai/codex`, `codex` on PATH) and logged in with ChatGPT.
Feature `image_generation` is enabled. Codex reads this repo's `AGENTS.md` on its own.

## When to use

- **Images** (main reason): painted item icons/atlases, sprites, backgrounds, UI mockups, variants of existing art.
- **Second opinion**: review of the current uncommitted diff.
- **Offloading**: a clearly bounded implementation or investigation that can run while Claude does other work.

Do not use it for trivial edits Claude can do directly, and never to bypass a decision the user should make.

## How to call it

1. Write the prompt to a file in the scratchpad (avoids PowerShell quoting issues with umlauts/quotes).
2. Run the wrapper with the **Bash tool (Git Bash)**, not PowerShell, **in the background** (`run_in_background: true`) — Codex jobs often take several minutes:

```bash
bash .claude/skills/codex/scripts/run-codex.sh -p "$SCRATCH/codex-task.md" "$SCRATCH/codex-answer.md"
```

Options (before the out-file):
- `-s read-only` for questions/analysis (default `workspace-write` = may edit files in the repo).
- `-i <path>` (repeatable) attaches reference images, e.g. `assets/denti/denti_unarmed.png` or an existing atlas.
- `-r` runs `codex exec review --uncommitted`; with `-p` the file adds review instructions.
- `-m <model>` only if the user asks for a specific model.

3. When notified, read `codex-answer.md` (final message). The `.log` next to it has the full transcript if something failed.
4. **Verify** — Codex's answer is a report, not proof: check `git status` / `git diff`, view generated images with Read, run relevant tests.

Never pass `danger-full-access` or `--dangerously-bypass-approvals-and-sandbox`.

## Prompt template

Every prompt should be self-contained (Codex has none of this conversation):

```
Goal: <what and why, 1–3 sentences>
Context: <relevant files/paths, constraints from AGENTS.md that matter here>
Deliverable: <exact output paths / what done looks like>
Rules:
- Work in the current checkout on the current branch. Do not create worktrees, branches or commits.
- Preserve existing uncommitted user changes; touch only the files named above.
- Never overwrite files in assets/denti/reference/ or other original reference images.
- End with a short report: files changed/created, anything not done.
```

## Image tasks

Add to the prompt:
- Use the built-in image generation tool and **report the absolute path of every generated PNG** (Codex stores them in `~/.codex/generated_images/<thread>/exec-*.png`, typically ~1254×1254).
- Transparent background where it is a sprite/icon; atlas grid layout if several icons.
- Style reference: attach the existing art via `-i` (e.g. `assets/items/item_icons_atlas.png`) and state "match the glossy warm cartoon dental style".
- Codex's sandbox **cannot write into the repo's `.codex/` folder** (protected name). For drafts, tell Codex not to save into the repo at all; Claude then copies the reported files itself to `.codex/<topic>-previews/` (gitignored) and shows the user before anything goes into `assets/`. Downscaling/packing can be done by Claude with Python + PIL.

After it finishes: open every image with Read, judge it at the size it will be used, and only then wire it in (atlas index mapping in `scripts/ui/denti_ui_icons.gd`, `icon_index` on item resources — see AGENTS.md).

## Reporting back

Tell the user briefly what was sent to Codex, what came back, which files changed, and what Claude verified.
