## 1. State Management

- [x] 1.1 Add `ImportState.subscribing` to track subscription setup phase
- [x] 1.2 Update `isExtracting` computed to include `subscribing` state
- [x] 1.3 Keep dialog close behavior as-is (immediate close after request)
- [x] 1.4 Show skeleton immediately before network call completes

## 2. Skeleton Display

- [x] 2.1 Update pending import tile to differentiate subscribing vs extracting states
- [x] 2.2 Transition from `subscribing` to `extracting` when first subscription event received

## 3. Testing

- [x] 3.1 Update controller tests for new state transitions
