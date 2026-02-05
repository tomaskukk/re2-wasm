# Changelog

## [Unreleased]

### Features

- **Browser Support**: Add full browser runtime support ([#15](https://github.com/google/re2-wasm/issues/15))
  - Added separate browser build with ES6 module export
  - Implemented async API for browsers (all methods return Promises)
  - Added conditional exports in package.json for automatic environment detection
  - Created comprehensive documentation and examples
- **Build System**: Updated Makefile to build both Node.js and browser WASM modules
- **Documentation**:
  - Added browser usage examples to README
  - Created interactive browser demo (`docs/browser-example.html`)
  - Added building guide (`docs/building.md`)
  - Added bundler integration examples (`docs/bundler-example.md`)
  - Added browser support summary (`docs/browser-support-summary.md`)

### Browser Compatibility

- Chrome/Edge 57+
- Firefox 52+
- Safari 11+
- All browsers with WebAssembly support

### Breaking Changes

- None for Node.js users - API remains synchronous
- Browser users must use async/await for all regex operations

## [1.1.0](https://github.com/google/re2-wasm/compare/v1.0.2...v1.1.0) (2022-11-30)

### Features

- Add support for String.prototype.matchAll() ([f8dfe27](https://github.com/google/re2-wasm/commit/f8dfe27716747914585482f6b70f353b2f2507ce))

### [1.0.2](https://www.github.com/google/re2-wasm/compare/v1.0.1...v1.0.2) (2021-09-14)

### Bug Fixes

- Don't generate unhandled exception and rejection handlers ([47df5f5](https://www.github.com/google/re2-wasm/commit/47df5f581089c4f9210188f54374b2285446936b))

### [1.0.1](https://www.github.com/google/re2-wasm/compare/v1.0.0...v1.0.1) (2021-02-11)

### Bug Fixes

- Use correct package name in README ([7aed127](https://www.github.com/google/re2-wasm/commit/7aed12756162a005b75c63e115ce1a78098c2a10))

## 1.0.0 (2021-02-05)

### Features

- initial release ([65d7c80](https://www.github.com/google/re2-wasm/commit/65d7c805511af0d95e3252bb7933020cbe7b0d12))
