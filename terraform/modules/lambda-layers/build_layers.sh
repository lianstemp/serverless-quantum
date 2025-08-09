#!/bin/bash
set -e

# Get the directory of this script
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# Function to clean up build artifacts
cleanup() {
    echo "🧹 Cleaning up build artifacts..." >&2
    rm -rf "$DIR/build"
    rm -rf "$DIR/wheels"
}

# Function to create layer directory structure
create_layer_structure() {
    local layer_name=$1
    local layer_dir="$DIR/build/$layer_name"
    
    echo "📁 Creating layer structure for $layer_name..." >&2
    mkdir -p "$layer_dir/python/lib/python3.13/site-packages"
    echo "$layer_dir/python/lib/python3.13/site-packages"
}

# Function to download package using pip with all dependencies
download_package_with_deps() {
    local package_name=$1
    local package_version=$2
    
    echo "⬇️ Downloading $package_name with all dependencies..." >&2
    mkdir -p "$DIR/wheels"
    
    # Handle latest version
    local package_spec
    if [ "$package_version" = "latest" ]; then
        package_spec="$package_name"
        echo "Using latest version of $package_name" >&2
    else
        package_spec="$package_name==$package_version"
        echo "Using version $package_version of $package_name" >&2
    fi
    
    # Download setuptools first to provide pkg_resources
    echo "⬇️ Downloading setuptools for pkg_resources..." >&2
    pip download \
        --dest "$DIR/wheels" \
        --platform manylinux2014_x86_64 \
        --only-binary=:all: \
        --python-version 3.13 \
        setuptools
    
    # Use pip download with platform-specific options for Lambda, including all deps
    pip download \
        --dest "$DIR/wheels" \
        --platform manylinux2014_x86_64 \
        --only-binary=:all: \
        --python-version 3.13 \
        "$package_spec"
}

# Function to extract wheel to layer
extract_wheel_to_layer() {
    local wheel_path=$1
    local target_dir=$2
    
    echo "📦 Extracting $(basename $wheel_path) to $target_dir..." >&2
    cd "$target_dir"
    unzip -q "$wheel_path"
    # Remove metadata directories to reduce size
    rm -rf *.dist-info
    rm -rf *.egg-info
    rm -rf __pycache__
    cd "$DIR"
}

# Function to create layer zip
create_layer_zip() {
    local layer_name=$1
    local layer_dir="$DIR/build/$layer_name"
    
    echo "🗜️ Creating $layer_name.zip..." >&2
    cd "$layer_dir"
    zip -r "$DIR/$layer_name.zip" . -q
    cd "$DIR"
    echo "✅ $layer_name layer created: $layer_name.zip" >&2
}

# Function to build layer with all dependencies
build_layer_with_deps() {
    local layer_name=$1
    local package_name=$2
    local package_version=$3
    
    echo "🚀 Building $layer_name layer with dependencies..." >&2
    
    # Clean wheels directory to avoid mixing dependencies
    rm -rf "$DIR/wheels"
    
    # Create layer structure
    local target_dir=$(create_layer_structure "$layer_name")
    
    # Download package with all dependencies
    download_package_with_deps "$package_name" "$package_version"
    
    # Extract all wheels to layer
    for wheel_file in "$DIR/wheels"/*.whl; do
        if [ -f "$wheel_file" ]; then
            extract_wheel_to_layer "$wheel_file" "$target_dir"
        fi
    done
    
    # Create zip
    create_layer_zip "$layer_name"
}

# Start build process
echo "🏗️ Starting Lambda layers build process..."

# Clean up any existing artifacts
cleanup

# Build numpy layer
echo "Building NumPy layer..."
build_layer_with_deps "numpy" "numpy" "2.1.3"

# Build amazon-braket-schemas layer
echo "Building Amazon Braket Schemas layer..."
build_layer_with_deps "amazon-braket-schemas" "amazon-braket-schemas" "1.24.2"

# Build amazon-braket-sdk layer (composite with dependencies)
echo "Building Amazon Braket SDK layer..."
build_layer_with_deps "amazon-braket-sdk" "amazon-braket-sdk" "latest"

# Clean up build directory
rm -rf "$DIR/build"
rm -rf "$DIR/wheels"

echo "🎉 All Lambda layers built successfully!"
echo "📁 Available layers:"
ls -la "$DIR"/*.zip 2>/dev/null || echo "No zip files found" 