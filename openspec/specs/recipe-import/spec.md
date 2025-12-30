# recipe-import Specification

## Purpose
TBD - created by archiving change update-import-skeleton-flow. Update Purpose after archive.
## Requirements
### Requirement: Import Skeleton Flow
The system SHALL close the import dialog immediately and show a skeleton tile while setting up the subscription and extracting the recipe.

#### Scenario: Dialog closes immediately on import
- **WHEN** user submits a URL for import
- **THEN** the dialog SHALL close immediately
- **AND** a skeleton tile SHALL appear in the pending imports list

#### Scenario: Skeleton shows subscribing state
- **WHEN** the import request is created but subscription is not yet active
- **THEN** the skeleton tile SHALL indicate the system is connecting

#### Scenario: Skeleton transitions to extracting
- **WHEN** the realtime subscription receives its first event
- **THEN** the skeleton tile SHALL update to show extraction in progress

#### Scenario: Skeleton replaced by recipe on completion
- **WHEN** the extraction completes successfully
- **THEN** the skeleton tile SHALL be replaced by the actual recipe tile

