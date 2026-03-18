# Checklist Onboarding Refinement Design

**Date:** 2026-03-18

## Summary

This revision keeps the current first-launch onboarding route, but makes it feel clearer, closer, and calmer.

The main problems being solved are:

- the first step does not clearly tell the user to tap the sample checklist
- message boxes can feel too far away from the highlighted target
- the ready state is not explicit enough
- returning to the library after reset feels abrupt
- the final creation step highlights the wrong area
- the onboarding ending asks for one action too many

The updated design keeps the same hands-on walkthrough, but reduces friction and makes the final finish feel more polished.

## Product Goals

- Make the first required action obvious immediately
- Keep each message box visually close to the thing it is talking about
- Make the ready state feel like a satisfying result
- Make the reset-to-library transition feel intentional instead of abrupt
- End onboarding with a short, automatic finish instead of another required tap

## Non-Goals

- No branching paths
- No extra tutorial screens
- No feature expansion beyond onboarding refinement
- No change to the core checklist product model

## Revised Flow

### Step 1: Welcome

Copy:

`Tap Leave Home.`

Behavior:

- Show the overlay on the library screen
- Spotlight the `Leave Home` row
- Place the message box close to that row, not far away on the screen
- The user must tap `Leave Home` to continue

### Step 2: First Check

Copy:

`Start by checking one item.`

Behavior:

- Spotlight the first checklist row
- Keep the message box close to that row
- The user checks the item

### Step 3: Uncheck

Copy:

`Changed your mind? Tap it again to uncheck it.`

Behavior:

- Keep the spotlight on the same row
- Keep the message box nearby
- The user unchecks the same item

### Step 4: Finish The List

Copy:

`Check the rest of the list.`

Behavior:

- Spotlight the checklist area
- Keep the message box near that area
- The user checks every remaining item

### Step 5: Ready State

Copy:

`You're ready to leave home.`

Behavior:

- Spotlight the verdict area
- Place the message box close to the verdict bar so it feels like the result of what the user just did
- Keep this step short and affirmative
- Advance with the existing single continue action so the next reset instruction is explicit

### Step 6: Start Over

Copy:

`Want to begin again? Shake your phone or tap the Reset button to Start Over.`

Behavior:

- Spotlight the visible reset control
- Keep the message box close to the reset target
- The user performs the reset

### Step 7: Return To Library

Copy:

`Back to your checklists.`

Behavior:

- After reset, preserve the sense of motion back to the library instead of making the library appear abruptly
- Show a brief confirmation overlay on the library screen
- No tap is required here
- This step is short-lived and transitions automatically into the create step

### Step 8: Create Your Own

Copy:

`Now make your own.`

Behavior:

- Spotlight the real centered `+` floating action button
- Fix the current highlight positioning so it matches the actual button location
- Keep the message box close to the button
- The user taps the button to open the editor

### Step 9: Final Finish

Copy:

`You're all set.`

Behavior:

- Open the checklist editor
- Spotlight the `Title` row, meaning the title label and its input field together
- Keep the message box close to that title row
- No tap is required
- Fade out the overlay, dimmer, and highlight automatically after about 2 seconds
- Onboarding completes when that fade finishes

## Overlay Behavior

The overlay still uses one spotlight target per step, but its placement behavior changes:

- the message box should stay near the highlighted target whenever possible
- the default gap between the message box and target should be small
- the overlay should choose the nearest reasonable side of the target instead of drifting to a distant top or bottom position
- only fall back to a farther placement when screen space makes the preferred placement impossible

This should make the onboarding feel more like a guided conversation with the UI and less like a floating caption system.

## Interaction Rules

- Only the highlighted target remains interactive during guided steps
- Non-target actions stay disabled
- The user still performs the real in-app actions themselves
- The short return-to-library confirmation is automatic
- The final editor completion step is automatic

## State Changes

The current onboarding state machine needs to distinguish three different ending moments:

- reset completed and user has returned to the library
- user is being prompted to create their own checklist
- editor is open and the final completion overlay is auto-dismissing

This allows the product to separate the brief return confirmation from the final editor finish.

## Visual Notes

- The welcome bubble should feel attached to the `Leave Home` row
- The ready-state bubble should feel attached to the verdict bar
- The final `+` spotlight should center on the actual floating action button
- The title-row spotlight in the editor should cover both the title label and the title field so the final state feels grounded in the editor itself

## Tone And Writing

The revised voice should stay:

- short
- direct
- friendly
- lightly personal

The clearest examples are:

- `Tap Leave Home.`
- `You're ready to leave home.`
- `Back to your checklists.`
- `Now make your own.`
- `You're all set.`

## Success Criteria

The refinement is successful if a first-time user:

- immediately understands which sample checklist to tap
- never has to hunt for the meaning of a message box
- clearly notices the ready result after completing the sample list
- understands that the app intentionally brought them back to the library after reset
- sees the correct final creation target
- experiences a smooth, automatic finish after the editor opens

## Testing Considerations

Implementation should verify:

- the welcome step copy is updated and clearly tied to the `Leave Home` row
- overlay placement stays near the highlighted target for key steps
- the ready-state message is visible and anchored near the verdict bar
- reset returns through a visible library transition plus a short confirmation step
- the final `+` highlight is centered on the actual floating action button
- the editor title row becomes the final spotlight target
- the final overlay auto-dismisses and marks onboarding complete without requiring a user tap
