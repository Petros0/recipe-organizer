# Project Context

## Purpose

**Recipify** is a cross-platform mobile application that transforms content from any source into structured recipes. The app allows users to import recipes from websites by extracting schema.org Recipe structured data.

**Supported Platforms:** iOS, Android

## Tech Stack

| Layer          | Technology                          |
| -------------- | ----------------------------------- |
| Frontend       | Flutter 3.35+ / Dart 3.9+           |
| State Mgmt     | Signals (prefer over Bloc)          |
| UI Components  | forUI                               |
| Backend        | Appwrite (BaaS)                     |
| Functions      | Appwrite Functions (Go 1.23)        |
| Linting        | very_good_analysis                  |
| Testing        | flutter_test, bloc_test, mocktail   |
| Serialization  | dart_mappable (toJson/fromJson)     |
| DI             | get_it                              |

## Project Conventions

### Code Style

**Naming:**
- Classes: `PascalCase`
- Variables/Functions: `camelCase`
- Files/Directories: `snake_case`
- Environment Variables: `UPPERCASE`
- Booleans: Verb prefixes (`isLoading`, `hasError`, `canDelete`)
- Functions: Start with verbs (`fetchRecipes`, `saveIngredient`)

**File Organization:**
- One export per file
- Use barrel files (`feature.dart`) to export all feature components
- Keep widgets small and focused (<200 lines)
- Use `const` constructors wherever possible

**Formatting:**
- Run `just format` (or `dart fix --apply && dart format . --line-length 120`)

### Architecture Patterns

Each feature follows a layered architecture:

```
lib/features/<feature_name>/
  view/
    <feature>_page.dart       # UI page/screen
  state/
    <feature>_controller.dart # State management (Signals)
  service/
    <feature>_service.dart    # Business logic
  data/
    <feature>_repository.dart # Data persistence
  <feature>.dart              # Barrel export
```

**Layers:**
1. **View (Page)** - UI widgets, minimal logic
2. **Controller** - Manages UI state using Signals
3. **Service** - Implements business logic, called by controllers
4. **Repository** - Handles data persistence and external APIs
5. **Cache** (optional) - Caches repository results

### Testing Strategy

**Test Types:**
- **Unit tests**: Test controllers, services, repositories
- **Widget tests**: Test UI components in isolation
- **Integration tests**: Test API modules and flows

**Conventions:**
- Follow **Arrange-Act-Assert** pattern
- Name variables: `inputX`, `mockX`, `actualX`, `expectedX`
- Use `mocktail` for mocking
- Use `pump_app.dart` helper for widget tests

**Run tests:** `very_good test --coverage --test-randomize-ordering-seed random`

### Git Workflow

Use conventional commits and keep changes focused.

## Domain Context

- Recipes are imported from websites using schema.org Recipe structured data extraction
- Appwrite Functions (Go) handle recipe extraction processing
- Localization is managed via ARB files in `lib/l10n/arb/` (English, Spanish)

## Important Constraints

- Prefer Signals over Bloc for new state management
- Use forUI components for UI consistency
- Use forUI FIcons for icons!
- Add translations for all user-facing strings
- Use dart_mappable for JSON serialization
- Check `.cursor/rules/flutter.mdc` for detailed Flutter guidelines

## External Dependencies

### Appwrite Backend

- **Project ID**: `691f8b990030db50617a`
- **Endpoint**: `https://fra.cloud.appwrite.io/v1`
- **Project Name**: `recipe-organizer`

### Cloud Functions

Located in `functions/` directory (Go applications):
- `recipe-request/` - Recipe request handling
- `recipe-request-processor/` - Recipe extraction processing

### Common Commands

```bash
just dev          # Run app (development flavor)
just format       # Format code
just l10n         # Generate localizations
just devices      # List devices
```
