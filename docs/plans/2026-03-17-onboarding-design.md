# Checklist Onboarding Design

**Date:** 2026-03-17

## Summary

This onboarding is a first-launch-only guided walkthrough that teaches the app by leading the user through one real starter checklist.

It is intentionally hands-on and tightly scoped. The user is guided one step at a time, performs each action themselves, and cannot interact with anything outside the currently instructed target.

The goal is not to explain every feature. The goal is to make the core loop obvious:

- open a checklist
- check and uncheck items
- reach a clear readiness verdict
- reset the run
- return to the library and create a checklist later

## Product Goals

- Show what the app is for in under a minute
- Use a real starter checklist instead of a fake tutorial
- Teach by interaction rather than by explanation
- Reduce confusion by disabling all off-path actions during onboarding
- End in the library with a gentle nudge to create a personal checklist

## Non-Goals

- No branching paths
- No skip flow
- No secondary actions or optional detours
- No explanation of advanced features
- No persistent coaching after first launch

## Entry And Exit Rules

The onboarding appears only on first launch.

The app stores a local `hasSeenOnboarding` flag. Once the guided flow is completed, that flag is set and onboarding no longer appears automatically.

A later settings option may reopen onboarding manually, but that is outside this design.

## Core Experience

The onboarding has one forward path.

### Step 1: Welcome

Copy:

`Welcome. Let's walk through one example so you can see how this works.`

Behavior:

- Show a welcome overlay before free navigation begins
- Continue into the library
- Spotlight the `Leave Home` checklist
- The user must tap `Leave Home` themselves to proceed

### Step 2: First Check

Copy:

`Start by checking one item.`

Behavior:

- Open the `Leave Home` checklist
- Spotlight the first checklist row
- The user must check that item

### Step 3: Uncheck

Copy:

`Changed your mind? Tap it again to uncheck it.`

Behavior:

- Keep the spotlight on the same row
- The user must uncheck the same item

### Step 4: Finish The List

Copy:

`Check the rest of the list.`

Behavior:

- Spotlight the remaining checklist area
- The user must check every remaining item themselves

### Step 5: Ready State

Copy:

`Nice. When everything is checked, you're Ready to Go!`

Behavior:

- Once all items are checked, spotlight the verdict area at the bottom of the screen
- Show a single guided continue control within the overlay
- Advance only after the user taps that continue control

### Step 6: Start Over

Copy:

`Want to begin again? Shake your phone or tap the Reset button to Start Over.`

Behavior:

- Spotlight the visible reset control on the run screen
- On supported mobile platforms, shaking the device also completes this step
- The user must perform the reset themselves
- Reset returns the example checklist to its unchecked state

### Step 7: Back To Library

Copy:

`When you're ready, create one of your own.`

Behavior:

- Return to the library after reset
- Spotlight the `+` button
- This is the final teaching moment
- After dismissal, onboarding is complete and normal app interaction resumes

## Overlay Behavior

Every instructional step uses the same overlay model:

- full-screen dimmed scrim
- one spotlight target per step
- short, friendly copy
- the rest of the screen visually subdued for focus

Interaction rules:

- Only the highlighted target is interactive
- All other actions are disabled during onboarding
- The user performs every required action manually
- The flow advances only when the expected action is completed
- When a step has no meaningful in-screen action beyond noticing a state change, the overlay may provide a single continue control
- Taps outside the spotlight do nothing
- Navigation controls, menus, reordering, edit actions, share actions, and destructive actions remain disabled unless the current step explicitly requires them

This should feel like careful hand-holding, not a free-form tour.

## Required Product Adjustments

To support this onboarding clearly, the run screen should expose a visible reset control instead of hiding `Start over` only inside the overflow menu.

That control should be easy to spotlight and easy to understand during onboarding.

## State And Persistence

The onboarding needs lightweight local state:

- `hasSeenOnboarding`
- current onboarding step while the flow is active
- whether the one-time final library prompt has been shown

The walkthrough should tolerate app backgrounding and resuming while active. If the app is interrupted mid-onboarding, it should resume at the current step instead of restarting from the beginning.

## Platform Behavior

The shake action applies only on supported mobile platforms.

On platforms without shake support, the visible reset button is the only valid completion path for the reset step.

The overlay system should behave consistently across phone, tablet, and desktop layouts, even if the exact spotlight geometry differs by screen size.

## Tone And Writing

Copy should stay:

- warm
- short
- direct
- practical

The voice should feel personal enough to be welcoming, but not chatty. Each line should help the user take the next step immediately.

## Success Criteria

The onboarding is successful if a first-time user can:

- open a checklist on their own
- understand that checklist items can be checked and unchecked
- see that full completion changes the verdict to a ready state
- understand how to reset a run
- end in the library knowing where to create a personal checklist

## Testing Considerations

The implementation should be verified with widget tests that cover:

- onboarding appears only when `hasSeenOnboarding` is false
- spotlighted targets are enabled and non-target actions are disabled
- each step advances only after the expected user action
- the `Leave Home` checklist is used as the tutorial checklist
- the ready-state overlay appears only after all items are checked
- reset clears the run and transitions back to the library prompt
- onboarding completion sets `hasSeenOnboarding` and suppresses future automatic launches

Manual testing should also confirm:

- overlay positioning is correct on small and large screens
- interruption and resume preserve the current step
- shake detection works where supported and does not break non-mobile platforms
