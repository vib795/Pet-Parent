# Contributing to PetParent

First off, thank you for considering contributing to PetParent! It's people like you that make PetParent such a great tool for pet parents everywhere.

## Code of Conduct

By participating in this project, you agree to abide by our Code of Conduct:
- Be respectful and inclusive
- Welcome newcomers
- Be patient and helpful
- Focus on what is best for the community

## How Can I Contribute?

### Reporting Bugs

Before creating bug reports, please check the existing issues to avoid duplicates.

When creating a bug report, include:
- **Clear title** - Descriptive and specific
- **Steps to reproduce** - Exact steps to reproduce the behavior
- **Expected behavior** - What you expected to happen
- **Actual behavior** - What actually happened
- **Screenshots** - If applicable
- **Environment**:
  - iOS version
  - Device model
  - App version
  - Xcode version (if building from source)

### Suggesting Enhancements

Enhancement suggestions are tracked as GitHub issues. When creating an enhancement suggestion, include:
- **Clear title** - Descriptive feature request
- **Detailed description** - Step-by-step description of the suggested enhancement
- **Current behavior** - Explain current behavior if applicable
- **Why this would be useful** - Explain why this enhancement would be useful
- **Mockups** - If applicable, include mockups or examples

### Pull Requests

1. **Fork the repo** and create your branch from `main`
2. **Follow the coding style** - See below for guidelines
3. **Add tests** - Your patch should include tests
4. **Update documentation** - Update README.md and docs/ if needed
5. **Ensure tests pass** - Run the full test suite
6. **Run SwiftLint** - Fix any linting issues
7. **Write a clear commit message** - See commit guidelines below

## Development Process

### Setting Up Your Environment

1. Fork and clone the repository:
```bash
git clone https://github.com/yourusername/Pet-Parent.git
cd Pet-Parent
```

2. Set up the iOS project:
```bash
cd ios/PetParentApp
open PetParentApp.xcodeproj
```

3. Set up Firebase emulators (optional):
```bash
cd backend
npm install
firebase emulators:start
```

### Coding Style

We use SwiftLint to enforce coding style. Run before committing:

```bash
cd ios/PetParentApp
swiftlint
swiftlint --fix  # Auto-fix some issues
```

**Swift Style Guidelines**:
- Follow [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
- Use 4 spaces for indentation
- Maximum line length: 120 characters
- Use meaningful variable names
- Add comments for complex logic
- Use Swift 5.9+ features when appropriate

**Example**:
```swift
// GOOD
func fetchLostPosts(near location: CLLocationCoordinate2D,
                   radius: Double) async throws -> [LostPost] {
    // Implementation
}

// BAD
func fetch(lat: Double, lng: Double, r: Double) async throws -> [LostPost] {
    // Implementation
}
```

### Project Structure

When adding new features, follow the existing structure:

```
PetParentApp/
├── Models/          # SwiftData models
├── Views/           # SwiftUI views
│   ├── Feature/     # Group by feature
├── Services/        # Business logic
└── Utilities/       # Helper functions
```

### Commit Messages

Follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types**:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation only
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

**Examples**:
```
feat(reminders): add recurring reminder support

Implement recurring reminders with customizable frequency.
Users can now set reminders to repeat daily, weekly, monthly, or yearly.

Closes #123

---

fix(notifications): resolve crash when scheduling notification

Fixed null reference exception when notification permissions are denied.

Fixes #456
```

### Testing

**Run all tests**:
```bash
xcodebuild test -scheme PetParentApp -destination 'platform=iOS Simulator,name=iPhone 15'
```

**Add tests for**:
- New features
- Bug fixes
- Edge cases

**Test Guidelines**:
- Unit tests for business logic
- UI tests for user flows
- Mock external dependencies
- Aim for >60% code coverage

### Documentation

Update documentation when:
- Adding new features
- Changing API
- Modifying setup process
- Adding dependencies

**Documentation locations**:
- `README.md` - High-level overview
- `docs/SETUP.md` - Setup instructions
- `docs/ARCHITECTURE.md` - Technical architecture
- `docs/API.md` - API documentation
- Code comments - Inline documentation

## Pull Request Process

### Before Submitting

- [ ] Code follows project style guidelines
- [ ] Tests added/updated and passing
- [ ] SwiftLint passes with no errors
- [ ] Documentation updated
- [ ] Commits follow commit message guidelines
- [ ] PR description is clear and complete

### PR Description Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
Describe how you tested your changes

## Screenshots (if applicable)
Add screenshots to help explain your changes

## Checklist
- [ ] Tests pass locally
- [ ] SwiftLint passes
- [ ] Documentation updated
- [ ] No new warnings
```

### Review Process

1. Maintainer will review within 1-3 days
2. Address any requested changes
3. Once approved, PR will be merged
4. Your contribution will be included in the next release!

## Feature Development Workflow

### Large Features

For large features:
1. Open an issue first to discuss
2. Get feedback from maintainers
3. Break into smaller PRs if possible
4. Keep PRs focused on one thing

### Branch Naming

Use descriptive branch names:
- `feature/reminder-templates`
- `fix/notification-crash`
- `docs/setup-guide-update`

## Community

### Getting Help

- **GitHub Issues** - Ask questions
- **Discussions** - General discussions
- **Email** - support@petparent.app

### Recognition

Contributors are recognized in:
- README.md Contributors section
- Release notes
- Special thanks in major releases

## Financial Contributions

We don't currently accept financial contributions, but you can support the project by:
- Using the app
- Reporting bugs
- Contributing code
- Spreading the word

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

## Questions?

Don't hesitate to ask! Open an issue or email support@petparent.app.

Thank you for contributing to PetParent! 🐾
