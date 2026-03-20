# Library Sparse Centering Design

**Decision:** Vertically center the checklist block on the library screen only when the rendered checklist rows fully fit inside the available viewport. Keep checklist run screens top-aligned in all cases.

**Why:** The library is a browsing surface, so a short list can feel calmer and more intentional when it sits in the middle of the screen. A checklist run is an action surface, so the first item should stay near the top for speed, stability, and predictable muscle memory.

**Scope:** This change only affects the non-empty library list layout. It must preserve onboarding behavior, drag-to-reorder, swipe actions, and existing floating action button spacing. The empty library state already uses centered presentation and does not need further changes.

**Approach:** Measure the available body height and compare it with the estimated height of the rendered checklist block, including row spacing and list padding. When the block fits, wrap the list in a non-scrollable centered layout; otherwise keep the existing top-aligned scrollable list behavior.
