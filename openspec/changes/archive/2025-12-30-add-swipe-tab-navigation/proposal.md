# Change: Add swipe gesture navigation between recipe tabs

## Why
Users expect swipe gestures for tab navigation on mobile devices. Currently, tabs require tapping to switch, which is less intuitive on touch screens.

## What Changes
- Add horizontal swipe gesture support to switch between recipe tabs (Overview, Ingredients, Instructions, Nutrition)
- Sync swipe gestures with tab bar selection
- Preserve existing tap-to-switch functionality

## Impact
- Affected specs: `recipe-display`
- Affected code: `lib/features/recipe/view/recipe_page.dart`
