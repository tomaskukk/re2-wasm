# Building re2-wasm

This guide explains how to build re2-wasm from source for both Node.js and browser environments.

## Prerequisites

### Emscripten

re2-wasm uses Emscripten to compile the C++ RE2 library to WebAssembly. You need to install Emscripten before building.

#### Installing Emscripten

1. Clone the emsdk repository:

   ```bash
   git clone https://github.com/emscripten-core/emsdk.git
   cd emsdk
   ```

2. Install and activate the latest version:

   ```bash
   ./emsdk install latest
   ./emsdk activate latest
   ```

3. Set up environment variables (you'll need to do this each time you want to build, or add it to your shell profile):

   ```bash
   source ./emsdk_env.sh
   ```

   On Windows, use:

   ```cmd
   emsdk_env.bat
   ```

4. Verify installation:
   ```bash
   emcc --version
   ```

For more details, see the [Emscripten installation guide](https://emscripten.org/docs/getting_started/downloads.html).

### Node.js and npm

You need Node.js >= 10 and npm installed.

## Building

Once Emscripten is installed and activated:

1. Clone the repository:

   ```bash
   git clone https://github.com/google/re2-wasm.git
   cd re2-wasm
   ```

2. Initialize submodules (to get the RE2 library):

   ```bash
   git submodule update --init --recursive
   ```

3. Install npm dependencies:

   ```bash
   npm install
   ```

4. Build the project:
   ```bash
   npm run compile
   ```

This will:

- Compile the C++ RE2 library to WebAssembly for Node.js (`wasm/re2.js` and `wasm/re2.wasm`)
- Compile the C++ RE2 library to WebAssembly for browsers (`wasm/re2.browser.js` and `wasm/re2.browser.wasm`)
- Compile the TypeScript source files
- Copy the WASM files to the build directory

## Build Output

After building, you'll have:

- `build/src/re2.js` - Node.js entry point
- `build/src/re2.browser.js` - Browser entry point
- `build/wasm/re2.wasm` - Node.js WASM module
- `build/wasm/re2.browser.wasm` - Browser WASM module
- TypeScript definition files in `build/src/`

## Manual Building

You can also build individual components:

### WASM only

```bash
make
```

This builds both Node.js and browser WASM modules.

### Node.js WASM only

```bash
make wasm/re2.js
```

### Browser WASM only

```bash
make wasm/re2.browser.js
```

### TypeScript only

```bash
npx tsc
```

## Cleaning

To clean all build artifacts:

```bash
npm run clean
```

Or just WASM files:

```bash
make clean
```

## Troubleshooting

### "emcc: command not found"

Make sure you've activated Emscripten:

```bash
source /path/to/emsdk/emsdk_env.sh
```

### "No submodule mapping found"

Initialize the git submodules:

```bash
git submodule update --init --recursive
```

### Build fails with optimization errors

Try building with Emscripten's debug mode:

```bash
make clean
emcc --bind -g -s WASM=1 -I deps/re2 -o wasm/re2.js [source files...]
```

## Testing

Run tests with:

```bash
npm test
```

For browser testing, open `docs/browser-example.html` in a web browser after building.
