# Release Web Pages Design

## Goal

Create two standalone HTML pages for the iOS release:

- `privacy-policy.html`
- `support.html`

These pages should be ready to upload to a personal website without any build step, external CSS, JavaScript, or shared assets.

## Design Direction

The pages should feel consistent with AllCheck rather than with the personal website that will host them. The app already uses a warm paper-like background, muted green accents, white surfaces, and rounded corners, so the web pages should reuse that same visual language.

The pages should still stay calm and reviewer-friendly:

- clear hierarchy
- short paragraphs
- card-based sections
- strong mobile readability
- no decorative motion or promotional marketing elements

## Information Architecture

Both pages should use the same shell:

- top header with app name and page title
- a short introduction sentence
- section cards for the main content
- a small footer note with last-updated text

The privacy page should focus on:

- local storage behavior
- no account / no tracking statements
- permission usage
- sharing behavior
- sensitive data statement
- support/privacy contact note

The support page should focus on:

- what details to include in a support request
- known behaviors that are not bugs
- a clear contact block

## Content Assumptions

The current English release copy in `docs/release/privacy-policy.md` and `docs/release/support.md` is the source of truth for the wording.

Because no final support email or contact URL was provided, the HTML pages will include a clearly marked placeholder contact value that should be replaced before publishing.

## Verification

Success means:

- both files exist under `docs/release/web/`
- each file is standalone HTML with embedded CSS
- the pages keep the AllCheck look and remain readable on mobile and desktop
- the placeholder contact line is easy to find and replace before publishing
