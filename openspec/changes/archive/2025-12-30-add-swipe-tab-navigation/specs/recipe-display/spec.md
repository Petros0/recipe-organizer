## MODIFIED Requirements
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
