# UI Polish Design

**Scope:** Finish the current library polish work, then make three additional interface refinements: larger global typography, a simpler checklist run top bar, and a cleaner edit screen layout.

## 1. Library Polish Baseline

Keep the library improvements already approved in this session:
- Center short library lists when they fit on one screen.
- Use a lighter ghost-style circular create control at the bottom center.
- Preserve the same placement, touch target, onboarding behavior, and accessibility meaning.

## 2. Global Readability Increase

Increase the app's baseline text sizing by about 2 points so it reads more comfortably on iPhone screens. The change should feel broad and consistent rather than selectively enlarging random screens.

Also increase the common top-bar icon sizing so actions like Settings and Edit feel visually balanced against the larger text.

## 3. Checklist Run Top Bar Simplification

Remove the overflow menu from checklist runs and keep only a single top-right Edit action. This reduces clutter and makes the top bar easier to scan.

The Share action should be removed entirely for now.

## 4. Edit Screen Cleanup

The edit screen should feel more aligned and tool-like:
- Move item drag handles and remove buttons to the left side.
- Align the item input column with the Title and Action input fields so the page has one strong vertical field edge.
- Replace the text Save button with an icon-only ghost circular check button styled like the library add control.
- Move Delete to the top-right app bar as a trash icon.

## Interaction and Safety Rules

- Keep onboarding behavior intact where these controls are referenced.
- Keep touch targets generous even when controls look lighter.
- Prefer simple visual cleanup over new features or extra chrome.
- Make and verify the changes in small scoped commits so each refinement can be reviewed independently.
