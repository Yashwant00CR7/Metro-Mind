# Contributing to Metro Mind

Thank you for your interest in contributing to Metro Mind! This document provides guidelines and information for contributors.

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.7.2 or higher
- Dart SDK 3.0.0 or higher
- Git
- A code editor (VS Code, Android Studio, or IntelliJ IDEA recommended)

### Development Setup

1. **Fork the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/metro_mind.git
   cd metro_mind
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Firebase (for testing)**
   - Create a test Firebase project
   - Follow the setup guide in `FIREBASE_SETUP.md`
   - Never commit your actual Firebase config files

4. **Run the app**
   ```bash
   flutter run
   ```

## 📋 Development Guidelines

### Code Style
- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use `flutter analyze` to check for issues
- Format code with `dart format .`
- Use meaningful variable and function names
- Add comments for complex logic

### Project Structure
```
lib/
├── config/              # Configuration files
├── models/              # Data models
├── providers/           # State management (Provider pattern)
├── services/            # Backend services and APIs
├── widgets/             # Reusable UI components
├── screens/             # App screens/pages
├── utils/               # Utility functions
└── main.dart           # App entry point
```

### Naming Conventions
- **Files**: `snake_case.dart`
- **Classes**: `PascalCase`
- **Variables/Functions**: `camelCase`
- **Constants**: `SCREAMING_SNAKE_CASE`
- **Private members**: prefix with `_`

## 🔧 Making Changes

### Branch Naming
- `feature/description` - New features
- `fix/description` - Bug fixes
- `docs/description` - Documentation updates
- `refactor/description` - Code refactoring

### Commit Messages
Follow [Conventional Commits](https://www.conventionalcommits.org/):
```
type(scope): description

feat(auth): add social login functionality
fix(map): resolve marker clustering issue
docs(readme): update installation instructions
style(ui): improve button styling consistency
refactor(services): optimize API call structure
```

### Pull Request Process

1. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**
   - Write clean, documented code
   - Add tests if applicable
   - Update documentation

3. **Test your changes**
   ```bash
   flutter analyze
   flutter test
   flutter run # Test on multiple platforms if possible
   ```

4. **Commit your changes**
   ```bash
   git add .
   git commit -m "feat(scope): your descriptive message"
   ```

5. **Push and create PR**
   ```bash
   git push origin feature/your-feature-name
   ```

## 🧪 Testing

### Running Tests
```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/widget_test.dart
```

### Writing Tests
- Write unit tests for services and utilities
- Write widget tests for UI components
- Write integration tests for critical user flows
- Place tests in the `test/` directory mirroring `lib/` structure

## 📱 Platform Support

When contributing, ensure your changes work across supported platforms:
- ✅ Android
- ✅ iOS  
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

Test on at least 2 platforms before submitting PR.

## 🎨 UI/UX Guidelines

### Design Principles
- Follow Material Design 3 guidelines
- Maintain consistent spacing and typography
- Ensure accessibility (contrast, font sizes, touch targets)
- Support both light and dark themes
- Responsive design for different screen sizes

### Color Scheme
```dart
// Primary colors
Color(0xFF3B82F6) // Blue
Color(0xFF10B981) // Green (success)
Color(0xFFEF4444) // Red (error)
Color(0xFFF59E0B) // Orange (warning)

// Dark theme
Color(0xFF121212) // Background
Color(0xFF2A2A2A) // Surface
```

## 🔒 Security Guidelines

- Never commit API keys, passwords, or sensitive data
- Use environment variables for configuration
- Validate all user inputs
- Follow Firebase security rules best practices
- Report security vulnerabilities privately

## 📚 Documentation

### Code Documentation
- Document all public APIs
- Use dartdoc comments (`///`)
- Include examples for complex functions
- Keep README.md updated

### Feature Documentation
When adding new features:
1. Update README.md feature list
2. Add setup instructions if needed
3. Include screenshots/GIFs
4. Update API documentation

## 🐛 Bug Reports

### Before Reporting
- Check existing issues
- Test on latest version
- Reproduce the bug consistently

### Bug Report Template
```markdown
**Describe the bug**
A clear description of the bug.

**To Reproduce**
Steps to reproduce the behavior:
1. Go to '...'
2. Click on '....'
3. See error

**Expected behavior**
What you expected to happen.

**Screenshots**
If applicable, add screenshots.

**Environment:**
- Platform: [Android/iOS/Web/Windows/macOS/Linux]
- Flutter version: [e.g. 3.7.2]
- Device: [e.g. iPhone 12, Pixel 6]

**Additional context**
Any other context about the problem.
```

## 💡 Feature Requests

### Feature Request Template
```markdown
**Is your feature request related to a problem?**
A clear description of the problem.

**Describe the solution you'd like**
A clear description of what you want to happen.

**Describe alternatives you've considered**
Alternative solutions or features you've considered.

**Additional context**
Any other context, mockups, or screenshots.
```

## 🏷️ Release Process

### Version Numbering
Follow [Semantic Versioning](https://semver.org/):
- `MAJOR.MINOR.PATCH`
- Major: Breaking changes
- Minor: New features (backward compatible)
- Patch: Bug fixes (backward compatible)

### Release Checklist
- [ ] All tests pass
- [ ] Documentation updated
- [ ] Version number bumped
- [ ] Changelog updated
- [ ] Build artifacts tested
- [ ] Release notes prepared

## 🤝 Community

### Code of Conduct
- Be respectful and inclusive
- Help others learn and grow
- Provide constructive feedback
- Follow GitHub's community guidelines

### Getting Help
- Check existing documentation
- Search closed issues
- Ask questions in discussions
- Join our community channels

## 📄 License

By contributing to Metro Mind, you agree that your contributions will be licensed under the MIT License.

## 🙏 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- Project documentation

Thank you for making Metro Mind better! 🌆✨