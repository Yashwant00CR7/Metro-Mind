#!/bin/bash

# Metro Mind Development Setup Script
# This script helps set up the development environment for Metro Mind

set -e

echo "🌆 Metro Mind Development Setup"
echo "================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Flutter is installed
check_flutter() {
    print_status "Checking Flutter installation..."
    if command -v flutter &> /dev/null; then
        FLUTTER_VERSION=$(flutter --version | head -n 1 | cut -d ' ' -f 2)
        print_success "Flutter $FLUTTER_VERSION is installed"
        
        # Check Flutter version
        REQUIRED_VERSION="3.7.2"
        if [[ "$(printf '%s\n' "$REQUIRED_VERSION" "$FLUTTER_VERSION" | sort -V | head -n1)" = "$REQUIRED_VERSION" ]]; then
            print_success "Flutter version meets requirements"
        else
            print_warning "Flutter version $FLUTTER_VERSION is below recommended $REQUIRED_VERSION"
        fi
    else
        print_error "Flutter is not installed. Please install Flutter first."
        echo "Visit: https://docs.flutter.dev/get-started/install"
        exit 1
    fi
}

# Check if Git is installed
check_git() {
    print_status "Checking Git installation..."
    if command -v git &> /dev/null; then
        GIT_VERSION=$(git --version | cut -d ' ' -f 3)
        print_success "Git $GIT_VERSION is installed"
    else
        print_error "Git is not installed. Please install Git first."
        exit 1
    fi
}

# Check Flutter doctor
run_flutter_doctor() {
    print_status "Running Flutter doctor..."
    flutter doctor
    echo ""
    read -p "Are all Flutter doctor issues resolved? (y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_warning "Please resolve Flutter doctor issues before continuing"
        exit 1
    fi
}

# Install dependencies
install_dependencies() {
    print_status "Installing Flutter dependencies..."
    flutter pub get
    print_success "Dependencies installed successfully"
}

# Create config files from templates
setup_config_files() {
    print_status "Setting up configuration files..."
    
    # Create config directory if it doesn't exist
    mkdir -p lib/config
    
    # Create Firebase config template
    if [ ! -f "lib/config/firebase_config_template.dart" ]; then
        cat > lib/config/firebase_config_template.dart << 'EOF'
// Firebase Configuration Template
// Copy this file to firebase_config.dart and fill in your Firebase project details

class FirebaseConfig {
  static const String apiKey = "your-api-key-here";
  static const String authDomain = "your-project.firebaseapp.com";
  static const String projectId = "your-project-id";
  static const String storageBucket = "your-project.appspot.com";
  static const String messagingSenderId = "123456789";
  static const String appId = "1:123456789:web:abcdef123456";
}
EOF
        print_success "Created Firebase config template"
    fi
    
    # Create Cloudinary config template
    if [ ! -f "lib/config/cloudinary_config_template.dart" ]; then
        cat > lib/config/cloudinary_config_template.dart << 'EOF'
// Cloudinary Configuration Template
// Copy this file to cloudinary_config.dart and fill in your Cloudinary details

class CloudinaryConfig {
  static const String cloudName = "your-cloud-name";
  static const String uploadPreset = "your-upload-preset";
  static const String apiKey = "your-api-key";
  static const String apiSecret = "your-api-secret";
}
EOF
        print_success "Created Cloudinary config template"
    fi
    
    # Create Mapbox config template
    if [ ! -f "lib/config/mapbox_config_template.dart" ]; then
        cat > lib/config/mapbox_config_template.dart << 'EOF'
// Mapbox Configuration Template
// Copy this file to mapbox_config.dart and fill in your Mapbox details

class MapboxConfig {
  static const String accessToken = "your-mapbox-access-token";
  static const String defaultStyle = "mapbox://styles/mapbox/streets-v11";
  
  static String getTileUrl(String styleId) {
    return "https://api.mapbox.com/styles/v1/mapbox/$styleId/tiles/256/{z}/{x}/{y}@2x?access_token=$accessToken";
  }
}
EOF
        print_success "Created Mapbox config template"
    fi
}

# Setup Git hooks
setup_git_hooks() {
    print_status "Setting up Git hooks..."
    
    # Create pre-commit hook
    mkdir -p .git/hooks
    cat > .git/hooks/pre-commit << 'EOF'
#!/bin/bash
# Pre-commit hook for Metro Mind

echo "Running pre-commit checks..."

# Check formatting
echo "Checking code formatting..."
if ! dart format --output=none --set-exit-if-changed .; then
    echo "❌ Code formatting issues found. Run 'dart format .' to fix."
    exit 1
fi

# Run analyzer
echo "Running Flutter analyzer..."
if ! flutter analyze --fatal-infos; then
    echo "❌ Analysis issues found. Please fix before committing."
    exit 1
fi

# Run tests
echo "Running tests..."
if ! flutter test; then
    echo "❌ Tests failed. Please fix before committing."
    exit 1
fi

echo "✅ All pre-commit checks passed!"
EOF
    
    chmod +x .git/hooks/pre-commit
    print_success "Git hooks configured"
}

# Create environment file
create_env_file() {
    if [ ! -f ".env.example" ]; then
        cat > .env.example << 'EOF'
# Environment Variables Template
# Copy this file to .env and fill in your actual values

# Firebase Configuration
FIREBASE_API_KEY=your-firebase-api-key
FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_STORAGE_BUCKET=your-project.appspot.com
FIREBASE_MESSAGING_SENDER_ID=123456789
FIREBASE_APP_ID=1:123456789:web:abcdef123456

# Cloudinary Configuration
CLOUDINARY_CLOUD_NAME=your-cloud-name
CLOUDINARY_UPLOAD_PRESET=your-upload-preset
CLOUDINARY_API_KEY=your-api-key
CLOUDINARY_API_SECRET=your-api-secret

# Mapbox Configuration
MAPBOX_ACCESS_TOKEN=your-mapbox-access-token

# Development Settings
DEBUG_MODE=true
LOG_LEVEL=debug
EOF
        print_success "Created .env.example file"
    fi
}

# Run initial tests
run_tests() {
    print_status "Running initial tests..."
    if flutter test; then
        print_success "All tests passed!"
    else
        print_warning "Some tests failed. This is normal for initial setup."
    fi
}

# Main setup function
main() {
    echo "Starting Metro Mind development setup..."
    echo ""
    
    check_git
    check_flutter
    run_flutter_doctor
    install_dependencies
    setup_config_files
    create_env_file
    setup_git_hooks
    run_tests
    
    echo ""
    echo "🎉 Setup completed successfully!"
    echo ""
    echo "Next steps:"
    echo "1. Configure Firebase (see FIREBASE_SETUP.md)"
    echo "2. Configure Cloudinary (see CLOUDINARY_SETUP.md)"
    echo "3. Copy config templates and fill in your credentials"
    echo "4. Run 'flutter run' to start the app"
    echo ""
    echo "For more information, see:"
    echo "- README.md"
    echo "- CONTRIBUTING.md"
    echo "- Documentation files in the root directory"
    echo ""
    print_success "Happy coding! 🚀"
}

# Run main function
main