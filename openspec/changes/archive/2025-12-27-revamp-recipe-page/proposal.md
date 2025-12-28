# Change: Revamp Recipe Page UX

## Why

The current RecipePage has UX issues that hurt usability:
- Confusing callback naming (`onSaveOrDelete` always triggers delete)
- Missing recipe data display (nutrition, categories, cuisines)
- No user actions beyond delete (share, scale servings)
- `isEditable` flag is unused, creating dead code
- Bottom bar only shows destructive action, poor hierarchy

## What Changes

### UI/UX Improvements
- Add tabbed layout: Overview | Ingredients | Instructions | Nutrition
- Show recipe categories, cuisines, and keywords as chips
- Improve bottom bar with primary (edit) and secondary (delete) actions
- Add serving scaler to dynamically adjust ingredient quantities


### Code Cleanup
- **BREAKING**: Rename `onSaveOrDelete` to `onDelete` for clarity
- Remove unused `isEditable` parameter or implement edit mode
- Extract page sections into smaller, focused widgets

### New Features
- Scale ingredient quantities based on desired servings
- Display nutrition information section
- Show total time alongside prep/cook time

## Impact

- Affected specs: `recipe-display` (new capability)
- Affected code:
  - `lib/features/recipe/view/recipe_page.dart`
  - `lib/features/recipe/view/widgets/*`
  - New: `lib/features/recipe/state/recipe_controller.dart`
- Breaking: Callers of RecipePage must update `onSaveOrDelete` → `onDelete`
