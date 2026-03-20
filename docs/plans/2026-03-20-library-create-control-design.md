# Library Create Control Design

**Decision:** Replace the library screen's green floating action button with a lighter ghost-style circular create control that stays in the same bottom-center position and keeps the same tap target size.

**Why:** The current create action works well, but its raised, filled appearance pulls too much attention on an otherwise calm library screen. A thin grey circle with a grey `+` keeps the action discoverable without making the screen feel busier than the checklist content.

**Visual Rules:**
- Keep the control in the exact current bottom-center location.
- Keep the touch target the same size as the current floating action button.
- Use a thin grey circular outline, flat surface, and grey plus icon.
- Remove the elevated "floating" visual treatment.

**Behavior Rules:**
- Keep the same create action and onboarding key.
- Keep the same enabled and disabled behavior during onboarding.
- Preserve accessibility by exposing the same "New checklist" meaning to assistive tech.

**Testing:** Update the existing library and onboarding widget tests so they verify the new control type, continued centering, and continued disabled state when onboarding blocks it.
