#!/bin/bash

# Post-process script for Flutter Web build
# This script restructures the build output to use versioned directories
# and modifies <base href> to ensure cache busting on deployments.
#
# Based on: https://github.com/flutter/flutter/issues/127459#issuecomment-2378870433

set -e

BUILD_FOLDER="build/web"
DIST_FOLDER="dist"

echo "📦 Starting post-process for versioned deployment..."

# Check if build folder exists
if [ ! -d "$BUILD_FOLDER" ]; then
    echo "❌ Error: Build folder '$BUILD_FOLDER' does not exist."
    echo "   Run 'flutter build web' first."
    exit 1
fi

# Check if version.json exists
if [ ! -f "$BUILD_FOLDER/version.json" ]; then
    echo "❌ Error: version.json not found in '$BUILD_FOLDER'."
    exit 1
fi

# Get version from version.json
VERSION=$(sed -n 's|.*"version":"\([^"]*\)".*|\1|p' "$BUILD_FOLDER/version.json")

if [ -z "$VERSION" ]; then
    echo "❌ Error: Could not extract version from version.json."
    exit 1
fi

echo "📌 Detected version: $VERSION"

# Clean and create distribution directory
echo "🧹 Cleaning distribution directory..."
rm -rf "$DIST_FOLDER"
mkdir -p "$DIST_FOLDER"

# Move build output to versioned subdirectory
echo "📁 Moving build to versioned directory: $DIST_FOLDER/$VERSION/"
mv "$BUILD_FOLDER" "$DIST_FOLDER/$VERSION"

# Recreate build/web folder (for local development convenience)
mkdir -p "$BUILD_FOLDER"

# Move index.html to root
echo "📄 Elevating index.html to root..."
mv "$DIST_FOLDER/$VERSION/index.html" "$DIST_FOLDER/"

# Copy version.json to root (keep copy in versioned folder too)
echo "📄 Copying version.json to root..."
cp "$DIST_FOLDER/$VERSION/version.json" "$DIST_FOLDER/"

# Modify <base href> in index.html
echo "🔧 Updating <base href> to /$VERSION/..."
# Handle both Linux and macOS sed syntax
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    sed -i '' "s|<base href=\"/\"|<base href=\"/$VERSION/\"|g" "$DIST_FOLDER/index.html"
else
    # Linux
    sed -i "s|<base href=\"/\"|<base href=\"/$VERSION/\"|g" "$DIST_FOLDER/index.html"
fi

# Verify the change
if grep -q "<base href=\"/$VERSION/\"" "$DIST_FOLDER/index.html"; then
    echo "✅ Successfully updated <base href> to /$VERSION/"
else
    echo "❌ Error: Failed to update <base href> in index.html"
    exit 1
fi

echo ""
echo "✅ Post-processing complete!"
echo ""
echo "📂 Distribution structure:"
echo "   $DIST_FOLDER/"
echo "   ├── index.html (with base href=\"/$VERSION/\")"
echo "   ├── version.json"
echo "   └── $VERSION/"
echo "       ├── main.dart.js"
echo "       ├── flutter.js"
echo "       ├── assets/"
echo "       └── *.part.js files..."
echo ""
echo "🚀 Ready for deployment!"
