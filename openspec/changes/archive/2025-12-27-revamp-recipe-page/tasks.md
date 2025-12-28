# Tasks: Revamp Recipe Page

## 1. Code Cleanup & Breaking Changes
- [x] 1.1 Rename `onSaveOrDelete` callback to `onDelete`
- [x] 1.2 Update all callers of RecipePage to use new callback name
- [x] 1.3 Remove unused `isEditable` parameter (or defer to edit mode implementation)

## 2. State Management
- [x] 2.1 Create `RecipeController` with Signals for serving scale factor
- [x] 2.2 Add computed signal for scaled ingredients

## 3. UI Layout Restructure
- [x] 3.1 Implement tabbed layout (Overview, Ingredients, Instructions, Nutrition)
- [x] 3.2 Create `RecipeOverviewTab` widget with image, description, metadata
- [x] 3.3 Update `IngredientsSection` to support scaling
- [x] 3.4 Create `NutritionSection` widget to display nutrition info
- [x] 3.5 Add category/cuisine/keyword chips to overview

## 4. Action Improvements
- [x] 4.1 Implement serving scaler UI (stepper or slider)
- [x] 4.2 Redesign bottom bar with edit (primary) and delete (secondary) actions

## 5. Metadata Display
- [x] 5.1 Update `RecipeMetadataRow` to show total time
- [x] 5.2 Display categories and cuisines as `FBadge` chips
- [x] 5.3 Show keywords if available

## 6. Testing
- [x] 6.1 Add widget tests for new tab layout
- [x] 6.2 Add unit tests for ingredient scaling logic
- [ ] 6.3 Update existing RecipePage tests for breaking changes

## 7. Localization
- [x] 7.1 Add l10n strings for new UI elements (tabs, actions, nutrition labels)
