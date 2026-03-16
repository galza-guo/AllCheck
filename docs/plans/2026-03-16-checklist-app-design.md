# Checklist App Design

**Date:** 2026-03-16

## Summary

This app is a minimalist, reusable checklist runner for repeated moments where users want confidence before they proceed.

It is not a to-do list, shopping list, or project manager. The product exists to help users offload mental burden during recurring life or work routines by running the same stable checklist repeatedly and ending with a clear verdict.

Examples:
- Leave home
- Send email
- Send document
- Travel packing
- Bedtime shutdown

## Product Thesis

Users often repeat the same readiness checks over and over, but their memory is unreliable under time pressure, fatigue, or distraction. The app turns those recurring moments into lightweight reusable checklists that provide a fast answer:

- `Not ready to leave`
- `Ready to leave`
- `Not ready to send`
- `Ready to send`

The core value is not task management. The core value is confidence.

## Market Position

The current market splits into three groups:

- Generic task and to-do apps
- Consumer checklist apps
- Heavy SOP/compliance/process tools

This product sits in a different position:

- personal-first
- fast to run
- built around repeated routines
- verdict-oriented instead of completion-oriented

The differentiator is the “go / not yet” mentality. A checklist run should end in a conclusion, not just a list of completed boxes.

## Design Principles

- Minimalist: users should get in, verify, and leave
- Reusable: checklists are stable templates used again and again
- Persistent: checked items stay checked until the user resets them
- Verdict-first: the app communicates readiness clearly
- Mixed-use: works for life, work, and anywhere else
- Low-maintenance: avoid features that turn the app into a general productivity system

## V1 Scope

V1 includes:

- A library of saved reusable checklists
- A checklist run screen with progress and verdict
- Persistent checked state
- A `Start over` action to clear a run
- Create, edit, duplicate, and delete checklist templates

V1 does not include:

- Accounts
- Cloud sync
- Shared/team checklists
- Automation
- Conditional logic
- History of past runs
- Reminders, due dates, or calendar features

## Core Product Model

Each checklist has two parts:

1. A reusable template
2. One saved current run

The template stores:

- Title
- Action phrase
- Ordered list of items

The current run stores:

- Which items are checked
- Last updated time

The app derives the rest:

- Progress
- Readiness verdict
- Visual state

## Core User Experience

### 1. Library

The home screen is a simple library of checklist cards or rows.

Each checklist shows:

- Title
- Progress summary
- Current state

Possible states:

- Untouched
- In progress
- Ready

This should feel like a shelf of repeatable routines, not a stream of tasks.

### 2. Run

Opening a checklist takes the user into the main experience.

The run screen shows:

- Checklist title
- Progress bar
- Checked count, such as `3 of 9 checked`
- Verdict text
- Ordered checklist items
- `Start over`

Verdict language is fixed in v1:

- `Ready to [action]`
- `Not ready to [action]`

Examples:

- `Ready to leave home`
- `Not ready to leave home`
- `Ready to send document`
- `Not ready to send document`

The verdict updates automatically as items are checked. The progress bar fills as the run advances. When all items are checked, the visual treatment changes to a success state.

### 3. Edit

Users can:

- Create a checklist
- Rename a checklist
- Edit the action phrase
- Add, remove, and reorder items
- Duplicate a checklist
- Delete a checklist

Duplicating a checklist creates a structural copy with all items unchecked.

## Persistence Rules

- A user’s checked selections persist by default
- Closing and reopening the app should restore the current run exactly as it was
- `Start over` is the explicit reset action
- The app should never auto-clear a run just because all items were checked

This supports longer preparation windows, such as getting ready to leave home over 20 to 30 minutes.

## Interaction Rules

- Tapping an item toggles checked state
- Progress updates immediately
- Verdict updates immediately
- `Start over` clears only the current run state for that checklist
- Duplicating does not carry over checked state
- Deleting permanently removes the checklist and its current run

## Visual Direction

The app should look quiet, clean, and practical.

- Minimal chrome
- Strong whitespace
- Large tap targets
- Legible progress and verdict
- No decorative productivity clutter

The app should communicate “certainty” rather than “motivation.”

## Recommended Technical Shape

For v1, the simplest architecture is best:

- Flutter app
- One local-first data store
- No sync
- One straightforward state layer
- Derived UI state rather than duplicated stored values

Recommended implementation shape:

- Flutter with Material 3
- Local JSON persistence in the app documents directory
- A repository that reads and writes all checklist data
- A small app state controller that exposes library, run, edit, duplicate, delete, and reset actions

This favors clarity and learnability over scale optimization.

## Why Flutter Fits

Flutter can support iOS, Android, macOS, and Windows from one shared codebase, which matches the product’s mixed life-and-work use cases.

For v1, local storage is enough. Cloud sync or bring-your-own-cloud sync can be added later if the product proves valuable.

## Future Extensions

Potential post-v1 expansions:

- Cloud sync
- Accounts
- Shared checklists
- Starter template gallery
- Conditional items
- Lightweight history or streaks
- Platform widgets or shortcuts

These should be treated as later additions, not as part of the first build.

## Product Decisions Confirmed

- The app is mixed-use, not limited to home or work
- V1 is verdict-first
- V1 uses fixed verdict language
- Checklist state persists until manually reset
- `Start over` is a first-class action
- Users can duplicate checklists to create variations
- V1 is local-first with no sync
- Flutter is the chosen implementation path

## Open Questions For Later

- Final visual design language and color palette
- Whether to support item reordering by drag-and-drop in v1 or v1.1
- Whether to show success color only when complete or also an intermediate progress state
- Whether the library should sort by manual order, last used, or a hybrid
