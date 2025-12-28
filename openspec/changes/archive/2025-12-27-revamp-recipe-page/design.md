# Design: Revamp Recipe Page

## Context

The RecipePage is the primary view for displaying saved recipes. Current implementation has UX friction and doesn't leverage all available recipe data. Users need better navigation, actions, and information hierarchy.

## Goals / Non-Goals

**Goals:**
- Improve information hierarchy with tabbed navigation
- Display all available recipe data (nutrition, categories)
- Enable practical cooking actions (scale servings)
- Clean up confusing API (rename callbacks, remove dead code)

**Non-Goals:**
- Full recipe editing (defer to separate edit page)
- Offline caching of images
- Timer/cooking mode integration (future enhancement)
- Image carousel (single primary image is sufficient)

## Decisions

### Tab Layout Structure

**Decision:** Use forUI's `FTabs` with 4 tabs: Overview, Ingredients, Instructions, Nutrition

**Rationale:** 
- Reduces scroll fatigue on long recipes
- Groups related information logically
- Nutrition tab can be hidden if no data available

**Alternatives considered:**
- Single scroll view (current) - too long, poor navigation
- Accordion sections - harder to scan, more taps needed
- Bottom navigation - conflicts with action bar

### Ingredient Scaling

**Decision:** Store scale factor as Signal, compute scaled quantities on-the-fly

```dart
class RecipeController with SignalsMixin {
  late final scaleFactor = createSignal(1.0);
  late final baseServings = createSignal<int?>(null);
  
  String scaleIngredient(String ingredient) {
    // Parse quantity, multiply by scaleFactor, format
  }
}
```

**Rationale:**
- Reactive updates when user adjusts servings
- No need to persist scaled values
- Parsing happens at display time

### Bottom Bar Redesign

**Decision:** Two-button layout with primary edit action and secondary delete

```
┌─────────────────────────────────────┐
│  [Edit Recipe]  [🗑️ Delete]         │
│   (Primary)      (Icon only)        │
└─────────────────────────────────────┘
```

**Rationale:**
- Edit is more common action than delete
- Delete as icon reduces accidental taps
- Matches iOS/Android action patterns

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Breaking change to callback name | Clear migration in tasks, update all callers |
| Ingredient parsing complexity | Start with simple numeric detection, iterate |
| Tab layout increases widget complexity | Extract each tab to separate file |

## Migration Plan

1. Rename callback (breaking change) - update all 2-3 call sites
2. Ship UI improvements incrementally
3. Scaling can be added after core restructure

## Open Questions

- Should edit button navigate to separate page or enable inline editing?
- Should nutrition tab be hidden entirely if no data, or show "No data available"?
