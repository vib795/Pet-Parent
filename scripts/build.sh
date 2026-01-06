#!/bin/bash

# PetParent Build Script
# Usage: ./scripts/build.sh [clean|test|archive]

set -e  # Exit on error

PROJECT_DIR="ios/PetParentApp"
SCHEME="PetParentApp"
CONFIGURATION="Debug"
SIMULATOR="iPhone 15"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

echo_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo_error "xcodebuild not found. Please install Xcode."
    exit 1
fi

cd "$PROJECT_DIR"

# Clean build
clean_build() {
    echo_info "Cleaning build directory..."
    xcodebuild clean \
        -scheme "$SCHEME" \
        -configuration "$CONFIGURATION"

    echo_info "Removing derived data..."
    rm -rf ~/Library/Developer/Xcode/DerivedData/*

    echo_info "Clean complete!"
}

# Build project
build_project() {
    echo_info "Building $SCHEME..."
    xcodebuild build \
        -scheme "$SCHEME" \
        -destination "platform=iOS Simulator,name=$SIMULATOR" \
        -configuration "$CONFIGURATION" \
        CODE_SIGN_IDENTITY="" \
        CODE_SIGNING_REQUIRED=NO \
        | xcpretty || exit 1

    echo_info "Build successful!"
}

# Run tests
run_tests() {
    echo_info "Running unit tests..."
    xcodebuild test \
        -scheme "$SCHEME" \
        -destination "platform=iOS Simulator,name=$SIMULATOR" \
        -configuration "$CONFIGURATION" \
        -enableCodeCoverage YES \
        CODE_SIGN_IDENTITY="" \
        CODE_SIGNING_REQUIRED=NO \
        | xcpretty || exit 1

    echo_info "Tests passed!"
}

# Run SwiftLint
run_linter() {
    echo_info "Running SwiftLint..."

    if command -v swiftlint &> /dev/null; then
        swiftlint
        echo_info "SwiftLint passed!"
    else
        echo_warning "SwiftLint not installed. Install with: brew install swiftlint"
    fi
}

# Archive for distribution
archive_project() {
    echo_info "Archiving $SCHEME..."

    CONFIGURATION="Release"
    ARCHIVE_PATH="build/PetParentApp.xcarchive"

    xcodebuild archive \
        -scheme "$SCHEME" \
        -configuration "$CONFIGURATION" \
        -archivePath "$ARCHIVE_PATH" \
        | xcpretty || exit 1

    echo_info "Archive created at $ARCHIVE_PATH"
}

# Main script logic
case "$1" in
    clean)
        clean_build
        ;;
    build)
        build_project
        ;;
    test)
        run_tests
        ;;
    lint)
        run_linter
        ;;
    archive)
        archive_project
        ;;
    all)
        clean_build
        run_linter
        build_project
        run_tests
        echo_info "All steps completed successfully!"
        ;;
    *)
        echo "Usage: $0 {clean|build|test|lint|archive|all}"
        echo ""
        echo "Commands:"
        echo "  clean    - Clean build directory"
        echo "  build    - Build the project"
        echo "  test     - Run unit and UI tests"
        echo "  lint     - Run SwiftLint"
        echo "  archive  - Create archive for distribution"
        echo "  all      - Run all steps (clean, lint, build, test)"
        exit 1
        ;;
esac

exit 0
