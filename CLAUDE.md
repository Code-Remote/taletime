# CLAUDE.md - Flutter Development Guidelines for Ralph

This file provides strict guidance to Claude Code (claude.ai/code) and Ralph autonomous development system when working with the Flutter application in this repository.

## Repository Overview

This is a Ralph-managed Flutter project that uses the flutter_code_remote_base template. The Flutter app is located in the `flutter/` subdirectory and follows a clean architecture pattern with features organized in folders.

## 🚨 CRITICAL: Development Workflow Requirements

### 1. ALWAYS Use Mason Bricks First

**MANDATORY**: When adding any new feature or widget, you MUST first generate the skeleton structure using Mason bricks before writing any code.

#### For New Features:
```bash
cd flutter
mason make feature --feature_name [name] --package_name [name] --use_local_datasource [true/false]
```

This command generates:
- Domain layer (entities, repositories, use cases)
- Data layer (datasources, models, repository implementations)
- Presentation layer (cubit, state, event, screen with BlocProvider setup)
- Dependency injection registration

#### For New Screens (within existing features):
```bash
cd flutter
mason make screen --screen_name [name] --feature_name [feature]
```

#### For Standalone Widgets (TODO: Create widget brick):
> **Note**: A widget brick needs to be created in `flutter/bricks/widget/` for generating standalone widget structures.
> Until the widget brick is created, manually follow the widget structure patterns.

### 2. Post-Generation Development

Only AFTER the Mason brick has generated the skeleton structure, proceed with:
1. Implementing business logic in the generated cubits
2. Building UI components in the generated screens
3. Adding datasource implementations
4. Extending domain objects as needed

### 3. Quality Control Rules

After generating and implementing features, screens, widgets, or cubits, you MUST apply the following quality control rules:

#### Widget Rules (from WIDGET_RULES.md)
- **Location**: `/Users/evertkpn/Documents/crprojects/ralph/my-ralphy-proj/WIDGET_RULES.md`
- Apply ALL rules specified in WIDGET_RULES.md to every widget implementation
- Key violations to avoid:
  - NO async operations in widgets
  - NO direct repository/service access
  - ALWAYS map AppException to user-friendly text
  - USE BlocPresentationListener, NOT BlocListener
  - USE tear-offs where possible

#### Cubit Rules (from CUBIT_RULES.md)
- **Location**: `/Users/evertkpn/Documents/crprojects/ralph/my-ralphy-proj/CUBIT_RULES.md`
- Apply ALL rules specified in CUBIT_RULES.md to every cubit implementation
- Key violations to avoid:
  - ALWAYS use `safeEmit` and `safeEmitPresentation`
  - NEVER use `emit` directly
  - Use action-oriented method names (`handleXTap`)
  - Use `result.isSuccess` / `result.isFailure` pattern
  - Events are business-focused, not UI-focused

## 📁 Project Structure

```
my-ralphy-proj/
├── CLAUDE.md           # This file - development guidelines
├── WIDGET_RULES.md     # Widget implementation quality rules
├── CUBIT_RULES.md      # Cubit implementation quality rules
├── flutter/            # Flutter application root
│   ├── lib/
│   │   ├── app/        # App configuration
│   │   ├── core/       # Core utilities and shared code
│   │   ├── features/   # Feature modules
│   │   │   └── [feature_name]/
│   │   │       ├── data/
│   │   │       │   ├── datasources/
│   │   │       │   ├── models/
│   │   │       │   └── repositories/
│   │   │       ├── domain/
│   │   │       │   ├── entities/
│   │   │       │   ├── repositories/
│   │   │       │   └── use_cases/
│   │   │       └── presentation/
│   │   │           ├── [feature]_cubit.dart
│   │   │           ├── [feature]_state.dart
│   │   │           ├── [feature]_event.dart
│   │   │           ├── [feature]_screen.dart
│   │   │           └── widgets/
│   │   ├── l10n/       # Localization
│   │   └── routing/    # App routing
│   ├── bricks/         # Mason brick templates
│   │   ├── feature/    # Feature generation brick
│   │   └── screen/     # Screen generation brick
│   ├── pubspec.yaml
│   └── mason.yaml
└── docs/
```

## 🎯 Development Process

### Step 1: Feature Planning
1. Define the feature requirements
2. Identify if it's a new feature or enhancement to existing feature
3. Determine data sources needed (local/remote)

### Step 2: Skeleton Generation
```bash
# Navigate to flutter directory
cd flutter

# Generate feature skeleton
mason make feature --feature_name product --package_name product --use_local_datasource false

# If needed, generate additional screens in the feature
mason make screen --screen_name product_detail --feature_name product
```

### Step 3: Implementation
1. Start with domain layer (entities, repository interfaces)
2. Implement data layer (models, datasources, repository implementations)
3. Build presentation layer (cubit logic, state management)
4. Create UI components following WIDGET_RULES.md
5. Apply CUBIT_RULES.md to all cubits

### Step 4: Quality Validation
Run through quality checklists:

#### Widget Checklist (from WIDGET_RULES.md):
- [ ] No async operations in widget
- [ ] No direct access to services/repositories
- [ ] AppException mapped to user-friendly messages
- [ ] Uses tear-offs where possible
- [ ] BlocProvider with BlocFactory in outer widget
- [ ] BlocPresentationListener for events (NOT BlocListener)
- [ ] All text uses `translationService.t()`
- [ ] Handles all states: loading, error, empty, success
- [ ] File size <300 lines

#### Cubit Checklist (from CUBIT_RULES.md):
- [ ] Uses `part` directives correctly
- [ ] State extends `Equatable` with `props`
- [ ] Public methods are action-oriented (`handleXTap`)
- [ ] Uses `result.isSuccess` / `result.isFailure`
- [ ] Uses `safeEmit` and `safeEmitPresentation`
- [ ] Errors use `AppException`, never strings
- [ ] Events are business-focused
- [ ] Registered in dependencies.dart

## 🔧 Mason Bricks Configuration

### Available Bricks:
1. **feature** - Generates complete feature structure
   - Location: `flutter/bricks/feature/`
   - Parameters: `feature_name`, `package_name`, `use_local_datasource`

2. **screen** - Generates screen within existing feature
   - Location: `flutter/bricks/screen/`
   - Parameters: `screen_name`, `feature_name`

### TODO: Create Widget Brick
A widget brick should be created at `flutter/bricks/widget/` with the following capabilities:
- Generate standalone widget file
- Generate widget with its own cubit (if complex)
- Create proper folder structure for complex widgets
- Include BlocProvider setup for widgets with cubits

## 🚫 Violations That Will Fail Review

### Critical Widget Violations:
1. **Async in widgets** - ANY async operation in a widget
2. **Direct service access** - Widgets accessing repositories/services
3. **Raw exceptions** - Showing exception.toString() to users
4. **BlocListener usage** - Using BlocListener instead of BlocPresentationListener
5. **Hardcoded strings** - Not using translation service

### Critical Cubit Violations:
1. **Using emit directly** - Not using safeEmit/safeEmitPresentation
2. **String error messages** - Using strings instead of AppException
3. **UI events** - Events like ShowDialog, NavigateToScreen
4. **Missing cleanup** - Not cleaning up resources in close()
5. **Wrong result handling** - Using result.when instead of isSuccess/isFailure

## 📝 Implementation Examples

### Correct Feature Implementation Flow:
```bash
# 1. Generate feature
mason make feature --feature_name auth --package_name auth --use_local_datasource false

# 2. Implement domain entities
# Edit: lib/features/auth/domain/entities/user.dart

# 3. Implement repository interface
# Edit: lib/features/auth/domain/repositories/auth_repository.dart

# 4. Implement data models
# Edit: lib/features/auth/data/models/user_model.dart

# 5. Implement datasources
# Edit: lib/features/auth/data/datasources/auth_remote_datasource.dart

# 6. Implement repository
# Edit: lib/features/auth/data/repositories/auth_repository_impl.dart

# 7. Implement cubit logic
# Edit: lib/features/auth/presentation/auth_cubit.dart

# 8. Build UI
# Edit: lib/features/auth/presentation/auth_screen.dart

# 9. Add widgets if needed
# Create: lib/features/auth/presentation/widgets/login_form.dart
```

## 🔄 Ralph Integration

When Ralph runs autonomously, it MUST:
1. Check if a feature/screen/widget already exists before creating
2. Use Mason bricks for ALL new code generation
3. Apply WIDGET_RULES.md after generating widgets
4. Apply CUBIT_RULES.md after generating cubits
5. Validate quality rules before marking tasks complete
6. Update @fix_plan.md with quality validation tasks

### Ralph Task Example:
```markdown
## @fix_plan.md
- [ ] Generate product feature using Mason brick
- [ ] Implement product entity and repository interface
- [ ] Create product data model and datasource
- [ ] Implement product repository
- [ ] Build product listing cubit logic
- [ ] Create product listing UI
- [ ] Apply WIDGET_RULES quality check
- [ ] Apply CUBIT_RULES quality check
- [ ] Test product feature
- [ ] Fix any quality violations
```

## 🎨 UI/UX Standards

### Material Design 3
- Use Material 3 components and theming
- Follow Material Design guidelines
- Maintain consistent spacing and typography

### Responsive Design
- Support multiple screen sizes
- Use responsive layouts
- Test on phones and tablets

### Accessibility
- Include semantic labels
- Support screen readers
- Maintain proper contrast ratios

## 📦 Dependencies

Core packages used in the flutter app:
- `flutter_bloc` - State management
- `equatable` - Value equality
- `get_it` - Dependency injection
- `go_router` - Navigation
- `mason` - Code generation

## 🧪 Testing Requirements

### Unit Tests
- Test all cubits
- Test repository implementations
- Test use cases

### Widget Tests
- Test screen widgets
- Test custom widgets
- Test user interactions

### Integration Tests
- Test complete features
- Test navigation flows
- Test data persistence

## 📚 Additional Resources

- **WIDGET_RULES.md**: Complete widget implementation rules
- **CUBIT_RULES.md**: Complete cubit implementation rules
- **Flutter Clean Architecture**: Reference architecture patterns
- **Mason Documentation**: https://pub.dev/packages/mason

## 🔐 Security Considerations

- Never hardcode API keys or secrets
- Use secure storage for sensitive data
- Implement proper authentication
- Validate all user inputs
- Handle permissions properly

## 🚀 Performance Guidelines

- Minimize widget rebuilds
- Use const constructors where possible
- Implement proper pagination
- Cache appropriate data
- Optimize images and assets

---

**IMPORTANT**: This document MUST be followed for ALL Flutter development in this project. Ralph and Claude Code must adhere to these guidelines without exception. Quality rules from WIDGET_RULES.md and CUBIT_RULES.md are MANDATORY and must be applied to every implementation.