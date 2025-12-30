# Change: Import Flow with Immediate Skeleton Display

## Why
Users should see immediate feedback when importing a recipe. Instead of keeping the dialog open while waiting for the subscription, the dialog should close immediately and show a skeleton in the recipe list that updates as the import progresses.

## What Changes
- Close the import dialog immediately after request creation
- Show a skeleton tile in the pending imports list while waiting for subscription
- Add `ImportState.subscribing` to track subscription setup phase
- Update skeleton display to show "extracting" state once subscription is active

## Impact
- Affected specs: recipe-import (new capability)
- Affected code:
  - `lib/features/home/state/home_controller.dart` - track subscribing state
  - `lib/features/home/state/import_state.dart` - add subscribing state
  - `lib/features/home/view/widgets/pending_import_tile.dart` - show subscribing vs extracting
