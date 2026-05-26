# PZ Resource Scout Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a local transfer package that lets a non-programmer assemble the PZ Resource Scout desktop flow in Microsoft Power Automate Desktop and produce clean CSV outputs.

**Architecture:** The PAD flow owns browser automation, OCR, screenshots, and raw CSV capture. A small PowerShell utility cleans raw results, fills coordinates from B42Map URLs where possible, removes duplicates, and writes a category summary.

**Tech Stack:** Microsoft Power Automate Desktop, Chrome browser automation, Windows OCR, CSV files, PowerShell 5.

---

### Task 1: Package Structure

**Files:**
- Create: `README.md`
- Create: `config/resources.csv`
- Create: `config/settings.example.json`
- Create: `templates/raw_results_template.csv`
- Create: `templates/pz_resource_scout_results_template.csv`
- Create: `templates/pz_resource_scout_summary_template.csv`
- Create: `output/.gitkeep`
- Create: `screenshots/.gitkeep`

- [ ] Create the directories `config`, `templates`, `output`, and `screenshots`.
- [ ] Add the editable resource categories and search terms.
- [ ] Add CSV templates with the final agreed headers.
- [ ] Document the package entry point in `README.md`.

### Task 2: PAD Flow Documentation

**Files:**
- Create: `docs/PAD_MVP_FLOW.md`
- Create: `docs/PAD_ADVANCED_FLOW.md`
- Create: `docs/OCR_AND_COORDINATES.md`
- Create: `pad/ui-elements-to-capture.md`
- Create: `pad/pz_resource_scout_action_blueprint.csv`

- [ ] Write the MVP flow with exact PAD actions.
- [ ] Write the advanced flow with subflows, retries, OCR, screenshots, and coordinate fallback.
- [ ] List all UI elements the user must capture locally in PAD.
- [ ] Add a CSV action blueprint that can be opened in Excel while building the PAD flow.

### Task 3: CSV Normalization Utility

**Files:**
- Create: `tests/Normalize-PZScoutCsv.Tests.ps1`
- Create: `tools/Normalize-PZScoutCsv.ps1`

- [ ] Write a failing test that creates sample raw rows with one duplicate, one URL-only coordinate row, one no-result row, and one error row.
- [ ] Run the test and confirm it fails because `tools/Normalize-PZScoutCsv.ps1` does not exist.
- [ ] Implement the PowerShell utility.
- [ ] Run the test and confirm it passes.

### Task 4: Final Verification

**Files:**
- Modify: none unless verification finds defects.

- [ ] Run `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Normalize-PZScoutCsv.Tests.ps1`.
- [ ] Check the repository file list.
- [ ] Optionally compress the package into `PZ_Resource_Scout_PAD_Package.zip`.
