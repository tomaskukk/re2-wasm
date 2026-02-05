#!/bin/bash

# Check prerequisites for building re2-wasm
# This script verifies that all required tools are installed

echo "Checking re2-wasm build prerequisites..."
echo ""

all_good=true

# Check Node.js
echo -n "Checking Node.js... "
if command -v node &> /dev/null; then
    version=$(node --version)
    echo "✓ Found $version"
else
    echo "✗ Not found"
    echo "  Install from: https://nodejs.org/"
    all_good=false
fi

# Check npm
echo -n "Checking npm... "
if command -v npm &> /dev/null; then
    version=$(npm --version)
    echo "✓ Found v$version"
else
    echo "✗ Not found"
    echo "  Usually installed with Node.js"
    all_good=false
fi

# Check Emscripten
echo -n "Checking Emscripten (emcc)... "
if command -v emcc &> /dev/null; then
    version=$(emcc --version | head -n 1)
    echo "✓ Found"
    echo "  $version"
else
    echo "✗ Not found"
    echo "  Install instructions:"
    echo "    git clone https://github.com/emscripten-core/emsdk.git"
    echo "    cd emsdk"
    echo "    ./emsdk install latest"
    echo "    ./emsdk activate latest"
    echo "    source ./emsdk_env.sh"
    echo "  See: https://emscripten.org/docs/getting_started/downloads.html"
    all_good=false
fi

# Check git
echo -n "Checking git... "
if command -v git &> /dev/null; then
    version=$(git --version)
    echo "✓ Found $version"
else
    echo "✗ Not found"
    echo "  Install from: https://git-scm.com/"
    all_good=false
fi

# Check make
echo -n "Checking make... "
if command -v make &> /dev/null; then
    version=$(make --version | head -n 1)
    echo "✓ Found"
else
    echo "✗ Not found"
    echo "  Install build tools for your platform"
    all_good=false
fi

# Check if in re2-wasm directory
echo ""
echo -n "Checking if in re2-wasm directory... "
if [ -f "package.json" ] && grep -q "re2-wasm" package.json; then
    echo "✓ Yes"
else
    echo "✗ No"
    echo "  Please run this script from the re2-wasm root directory"
    all_good=false
fi

# Check if submodules are initialized
if [ -f "package.json" ]; then
    echo -n "Checking git submodules... "
    if [ -f "deps/re2/re2/re2.h" ]; then
        echo "✓ Initialized"
    else
        echo "✗ Not initialized"
        echo "  Run: git submodule update --init --recursive"
        all_good=false
    fi
fi

echo ""
if [ "$all_good" = true ]; then
    echo "✓ All prerequisites are satisfied!"
    echo ""
    echo "You can now build re2-wasm:"
    echo "  npm install"
    echo "  npm run compile"
else
    echo "✗ Some prerequisites are missing. Please install them first."
    exit 1
fi
