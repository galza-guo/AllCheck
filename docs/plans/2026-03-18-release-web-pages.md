# Release Web Pages Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build two standalone HTML release pages for AllCheck that can be uploaded directly to a personal website for App Review links.

**Architecture:** Keep each page fully self-contained with embedded CSS and semantic HTML. Reuse the same page shell, color palette, and card styling so the privacy and support pages feel like one small release microsite while staying simple and easy to host.

**Tech Stack:** Static HTML5, embedded CSS, repo markdown release copy

---

### Task 1: Capture the approved design and release copy

**Files:**
- Read: `docs/release/privacy-policy.md`
- Read: `docs/release/support.md`
- Read: `lib/src/app.dart`
- Create: `docs/plans/2026-03-18-release-web-pages-design.md`

**Step 1: Confirm the source content**

Run: `sed -n '1,220p' docs/release/privacy-policy.md`
Expected: privacy copy is available in markdown form

**Step 2: Confirm the visual direction**

Run: `sed -n '1,200p' lib/src/app.dart`
Expected: warm canvas color, muted green seed color, and rounded card styling are visible

**Step 3: Save the approved design note**

Write `docs/plans/2026-03-18-release-web-pages-design.md` with the approved page structure, visual direction, and placeholder-contact assumption.

**Step 4: Sanity check the saved design note**

Run: `sed -n '1,240p' docs/plans/2026-03-18-release-web-pages-design.md`
Expected: the note clearly describes the two standalone HTML pages and their styling direction

### Task 2: Build the standalone privacy page

**Files:**
- Create: `docs/release/web/privacy-policy.html`
- Read: `docs/release/privacy-policy.md`

**Step 1: Create the page shell**

Write a standalone HTML document with:

- `<meta charset="utf-8">`
- `<meta name="viewport" content="width=device-width, initial-scale=1">`
- embedded CSS variables for the AllCheck palette
- semantic structure using `header`, `main`, `section`, and `footer`

**Step 2: Add the privacy content**

Convert the markdown privacy copy into short web sections with readable paragraphs and bullet lists.

**Step 3: Include the placeholder contact note**

Add a clearly visible placeholder contact value that the publisher can replace before making the page public.

**Step 4: Verify the page structure**

Run: `rg -n "<title>|<main>|Last updated|support@yourdomain.com" docs/release/web/privacy-policy.html`
Expected: the HTML title, main content, last-updated text, and placeholder contact string are present

### Task 3: Build the standalone support page

**Files:**
- Create: `docs/release/web/support.html`
- Read: `docs/release/support.md`

**Step 1: Reuse the same shell**

Write a second standalone HTML document that matches the privacy page styling and layout.

**Step 2: Add the support content**

Convert the markdown support copy into scannable help sections and a contact card.

**Step 3: Make the contact block obvious**

Add the same placeholder contact value in a small highlighted contact panel so it is easy to replace before publishing.

**Step 4: Verify the page structure**

Run: `rg -n "<title>|<main>|Known Behaviors|support@yourdomain.com" docs/release/web/support.html`
Expected: the HTML title, main content, known-behaviors section, and placeholder contact string are present

### Task 4: Verify both pages for release handoff

**Files:**
- Read: `docs/release/web/privacy-policy.html`
- Read: `docs/release/web/support.html`

**Step 1: Check that both files exist**

Run: `ls docs/release/web`
Expected: both HTML files are listed

**Step 2: Confirm the responsive metadata**

Run: `rg -n "viewport|max-width|border-radius|background" docs/release/web/*.html`
Expected: both files contain mobile-ready metadata and the shared app-style presentation rules

**Step 3: Review the first portion of each file**

Run: `sed -n '1,220p' docs/release/web/privacy-policy.html`
Expected: valid standalone HTML with embedded styles

Run: `sed -n '1,220p' docs/release/web/support.html`
Expected: valid standalone HTML with embedded styles

**Step 4: Handoff note**

Report that the only remaining manual step is replacing the placeholder support contact before publishing the files on the personal website.
