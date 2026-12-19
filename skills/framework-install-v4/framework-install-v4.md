---
description: Find newer agent-framework and agent-space-rumi archives in the NAS claude-skills folder, merge them into the local clones, then run /framework-install and /space-install
argument-hint: (no arguments; stops and reports when a local clone is newer, diverged or dirty)
---

Follow the `[[framework-install-v4]]` skill. This command only gives the order; methods live in the skill.

## 0. Read gate

Read these files with the Read tool: this command file, the `[[framework-install-v4]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <the three paths, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.

## 1. Locate the source folder

Resolve `<NAS-SMB>` from the machine environment note and open the claude-skills folder. List the two archives with their sizes and modified times.

## 2. Stage

Extract each archive into its own new empty folder in the scratchpad.

## 3. Compare

For each repo read the staged and local heads and classify them per the skill.

## 4. Merge

For each repo classified as "archive is newer", fast-forward the local clone. For every other class, write the report row and skip the repo.

## 5. Install

If agent-framework was merged, run `/framework-install`. If agent-space-rumi was merged, run `/space-install`. If neither was merged, say so and stop here.

## 6. Report

Print the table from the skill, then the install result lines verbatim.
