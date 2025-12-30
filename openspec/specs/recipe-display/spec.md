# recipe-display Specification

## Purpose
TBD - created by archiving change revamp-recipe-page. Update Purpose after archive.
## Requirements
### Requirement: Tabbed Recipe Layout
The system SHALL display recipes in a tabbed layout with Overview, Ingredients, Instructions, and Nutrition tabs. Users SHALL be able to switch between tabs by tapping the tab bar OR by swiping left/right on the content area.

#### Scenario: User views recipe tabs
- **WHEN** user opens a recipe
- **THEN** the page displays tabs for Overview, Ingredients, Instructions, and Nutrition
- **AND** the Overview tab is selected by default

#### Scenario: Nutrition tab visibility
- **WHEN** recipe has no nutrition information
- **THEN** the Nutrition tab SHALL be hidden or display "No nutrition data available"

#### Scenario: User swipes between tabs
- **WHEN** user swipes left on the tab content
- **THEN** the next tab SHALL be selected and displayed
- **AND** the tab bar selection SHALL update to reflect the new tab

#### Scenario: User swipes right between tabs
- **WHEN** user swipes right on the tab content
- **THEN** the previous tab SHALL be selected and displayed
- **AND** the tab bar selection SHALL update to reflect the new tab

#### Scenario: Swipe at boundary tabs
- **WHEN** user swipes left on the last tab OR swipes right on the first tab
- **THEN** no tab change SHALL occur
- **AND** a bounce/resistance effect MAY provide visual feedback

### Requirement: Ingredient Scaling
The system SHALL allow users to scale ingredient quantities based on desired servings.

#### Scenario: User increases servings
- **WHEN** user adjusts serving count from 4 to 8
- **THEN** all ingredient quantities SHALL double
- **AND** the original serving count is preserved for reference

#### Scenario: Recipe without serving info
- **WHEN** recipe has no serving information
- **THEN** the scaling controls SHALL be hidden

### Requirement: Recipe Metadata Display
The system SHALL display recipe categories, cuisines, and keywords as visual chips.

#### Scenario: Recipe with categories
- **WHEN** recipe has category and cuisine information
- **THEN** display them as badge chips in the Overview tab

#### Scenario: Total time display
- **WHEN** recipe has total time information
- **THEN** display total time alongside prep and cook times in metadata row

### Requirement: Clear Action Hierarchy
The system SHALL provide clear primary and secondary actions for recipe management.

#### Scenario: Bottom bar actions
- **WHEN** user views recipe page
- **THEN** the bottom bar displays Edit as primary action and Delete as secondary action

#### Scenario: Delete confirmation
- **WHEN** user taps delete action
- **THEN** a confirmation dialog SHALL appear before deletion proceeds

