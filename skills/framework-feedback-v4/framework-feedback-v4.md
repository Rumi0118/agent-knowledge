---
description: Write one feedback Markdown file about a problem with agent-framework or agent-space-rumi (install or usage) into the NAS feedback folder, with the asset identified and the cause-and-effect recorded
argument-hint: <short description of the problem; optional, asked for when missing>
---

Follow the `[[framework-feedback-v4]]` skill. This command only gives the order; methods live in the skill.

## 0. Read gate

Read these files with the Read tool: this command file, the `[[framework-feedback-v4]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <the three paths, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.

## 1. Gather the problem

Take the problem from the arguments and from this session (the last commands run and their output). If it is still unclear which repo or which step failed, ask the user once, with the candidates.

## 2. Collect facts

Read the local clone head and date for the repo, the install manifest entry for the failing item, the exact failing command and its output, and the environment versions.

## 3. Identify the asset

Resolve the responsible asset per the skill and record how it was found.

## 4. Draft

Write the file in the scratchpad using the skill's layout. Keep verified cause and unverified guesses apart.

## 5. Redact

Scan and replace personal data per the skill. Report the number of replacements.

## 6. Ask

Show the full file. Ask whether to write it to the NAS feedback folder, naming the file and the folder in plain words.

## 7. Write and confirm

On yes, write it, read it back, and report the path and size. On no, keep the scratchpad copy and report its path.
