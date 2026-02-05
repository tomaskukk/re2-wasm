# Browser vs Node.js Implementation Differences

## Quick Comparison Table

| Feature | Node.js | Browser |
|---------|---------|---------|
| **API Style** | Synchronous | Asynchronous (Promises) |
| **WASM Import** | Direct `import WrappedRE2` | Factory function `createRE2Module()` |
| **Initialization** | Immediate in constructor | Async in constructor, awaited on use |
| **Method Returns** | Direct values | Promises |
| **Module Loading** | Sync | Async with singleton pattern |
| **File Size** | Same WASM (~650 KB) | Same WASM (~650 KB) |
| **WASM File** | `re2.wasm` | `re2.browser.wasm` |

---

## 1. 🔄 **API Style: Sync vs Async**

### Node.js (Synchronous)
```typescript
// Methods return immediately
exec(input: string): RE2ExecArray | null
test(input: string): boolean
match(input: string): RE2MatchArray | null
```

**Example:**
```javascript
const re = new RE2('\\d+', 'gu');
const result = re.exec('test 123');  // Returns immediately
console.log(result[0]); // "123"
```

### Browser (Asynchronous)
```typescript
// All methods return Promises
async exec(input: string): Promise<RE2ExecArray | null>
async test(input: string): Promise<boolean>
async match(input: string): Promise<RE2MatchArray | null>
```

**Example:**
```javascript
const re = new RE2('\\d+', 'gu');
const result = await re.exec('test 123');  // Must await
console.log(result[0]); // "123"
```

**Why?** Browsers require async WASM module initialization for security and performance.

---

## 2. 📦 **WASM Module Loading**

### Node.js
```typescript
// Line 17: Direct import
import {WrappedRE2, InternalMatchResult} from '../wasm/re2.js';

// Line 163: Direct instantiation in constructor
private wrapper: WrappedRE2;

constructor(...) {
  this.wrapper = new WrappedRE2(
    translateRegExp(pattern, this._multiline),
    this._ignoreCase,
    this._multiline,
    this._dotAll
  );
}
```

**Loading:** Synchronous, WASM loaded when module imports

### Browser
```typescript
// Line 16-17: Factory function import
import createRE2Module from '../wasm/re2.browser.js';
import type {WrappedRE2Interface} from '../wasm/re2.browser';

// Line 152-177: Singleton pattern with async loading
let modulePromise: Promise<any> | null = null;

async function getModule() {
  if (!modulePromise) {
    modulePromise = createRE2Module({
      locateFile: (path: string) => {
        const base = new URL('../wasm/', import.meta.url);
        return new URL(path, base).href;
      }
    });
  }
  return modulePromise;
}

// Line 191: Promise-based wrapper
private wrapperPromise: Promise<WrappedRE2Interface>;

constructor(...) {
  this.wrapperPromise = this.initWrapper(pattern, flags);
}
```

**Loading:** Asynchronous, WASM loaded on first use, cached for reuse

**Why?** Browsers don't allow synchronous WASM loading from external files.

---

## 3. 🏗️ **Constructor Behavior**

### Node.js
```typescript
constructor(pattern: string | RegExp | RE2, flags?: string) {
  // ... parse pattern and flags ...
  
  // Immediately create WASM wrapper
  this.wrapper = new WrappedRE2(
    translateRegExp(pattern, this._multiline),
    this._ignoreCase,
    this._multiline,
    this._dotAll
  );
  
  // Immediately validate
  if (!this.wrapper.ok()) {
    throw new SyntaxError(...);
  }
  
  // Immediately get group names
  const groupNames = this.wrapper.capturingGroupNames();
}
```

**Everything happens synchronously in constructor.**

### Browser
```typescript
constructor(pattern: string | RegExp | RE2, flags?: string) {
  // ... parse pattern and flags ...
  
  // Start async initialization (doesn't block)
  this.wrapperPromise = this.initWrapper(pattern, flags);
}

private async initWrapper(pattern: string, flags: string) {
  const Module = await getModule();  // Wait for WASM
  const wrapper = new Module.WrappedRE2(...);
  
  if (!wrapper.ok()) {
    throw new SyntaxError(...);
  }
  
  // Get group names after WASM loads
  const groupNames = wrapper.capturingGroupNames();
  return wrapper;
}
```

**Constructor starts async init, validation happens when methods are called.**

---

## 4. 🎯 **Method Implementation**

### Node.js: `exec()` - Synchronous
```typescript
exec(input: string): RE2ExecArray | null {
  if (typeof input !== 'string') {
    input = input + '';
  }
  const startIndex = this.getMaybeStickyIndex();
  const match = this.wrapper.match(input, startIndex, true);  // Direct call
  this.maybeUpdateLastIndex(match, startIndex);
  if (!this.isMatchSuccessful(match, startIndex)) {
    return null;
  }
  // ... build result ...
  return result;
}
```

### Browser: `exec()` - Asynchronous
```typescript
async exec(input: string): Promise<RE2ExecArray | null> {
  if (typeof input !== 'string') {
    input = input + '';
  }
  const wrapper = await this.wrapperPromise;  // Wait for WASM
  const startIndex = this.getMaybeStickyIndex();
  const match = wrapper.match(input, startIndex, true);
  this.maybeUpdateLastIndex(match, startIndex);
  if (!this.isMatchSuccessful(match, startIndex)) {
    return null;
  }
  // ... build result ...
  return result;
}
```

**Key Difference:** Browser version awaits `wrapperPromise` before calling WASM.

---

## 5. 🔁 **Symbol Methods**

### Node.js: `Symbol.match` - Synchronous
```typescript
[Symbol.match](input: string): RE2MatchArray | null {
  // Direct access to wrapper
  const match = this.wrapper.match(input, nextIndex, false);
  return result;
}
```

### Browser: `Symbol.match` - Asynchronous
```typescript
async [Symbol.match](input: string): Promise<RE2MatchArray | null> {
  // Wait for wrapper first
  const wrapper = await this.wrapperPromise;
  const match = wrapper.match(input, nextIndex, false);
  return result;
}
```

**All Symbol methods (`match`, `replace`, `search`, `split`) follow this pattern.**

---

## 6. 🎭 **MatchAll Generator**

### Node.js: Synchronous Generator
```typescript
*[Symbol.matchAll](input: string): Generator<RE2MatchArray> {
  const copy = new RE2(this);
  for (;;) {
    const match = copy.exec(input);  // Sync call
    if (match === null) break;
    yield match;
  }
}
```

### Browser: Async Generator
```typescript
async *[Symbol.matchAll](input: string): AsyncGenerator<RE2MatchArray> {
  const copy = new RE2(this);
  await copy.wrapperPromise;  // Wait for WASM once
  
  for (;;) {
    const match = await copy.exec(input);  // Async call
    if (match === null) break;
    yield match;
  }
}
```

**Browser returns `AsyncGenerator` instead of `Generator`.**

---

## 7. 📁 **Import Differences**

### Node.js
```typescript
// Direct WASM binding import
import {WrappedRE2, InternalMatchResult} from '../wasm/re2.js';

// Immediate instantiation
const wrapper = new WrappedRE2(...);
```

### Browser
```typescript
// Factory function import
import createRE2Module from '../wasm/re2.browser.js';
import type {WrappedRE2Interface} from '../wasm/re2.browser';

// Async module creation
const Module = await createRE2Module();
const wrapper = new Module.WrappedRE2(...);
```

---

## 8. 🎯 **Property Access**

### Node.js
```typescript
get internalSource() {
  return this.wrapper.pattern();  // Immediate access
}
```

### Browser
```typescript
async internalSource() {
  const wrapper = await this.wrapperPromise;
  return wrapper.pattern();  // Must await
}
```

**Browser properties that need WASM become async methods.**

---

## 9. 🔧 **WASM File Location**

### Node.js
```typescript
// No special handling needed
// Node.js can load WASM from filesystem synchronously
```

### Browser
```typescript
// Must provide locateFile function
async function getModule() {
  if (!modulePromise) {
    modulePromise = createRE2Module({
      locateFile: (path: string) => {
        const base = new URL('../wasm/', import.meta.url);
        return new URL(path, base).href;
      }
    });
  }
  return modulePromise;
}
```

**Browser needs to resolve WASM file URLs relative to the module.**

---

## 10. 🛡️ **Error Handling**

### Node.js
```typescript
constructor(...) {
  this.wrapper = new WrappedRE2(...);
  
  if (!this.wrapper.ok()) {
    throw new SyntaxError(...);  // Throws immediately
  }
}
```

### Browser
```typescript
constructor(...) {
  this.wrapperPromise = this.initWrapper(pattern, flags);
  // Errors thrown later when methods called
}

private async initWrapper(...) {
  const wrapper = new Module.WrappedRE2(...);
  
  if (!wrapper.ok()) {
    throw new SyntaxError(...);  // Throws when awaited
  }
}

async exec(input: string) {
  const wrapper = await this.wrapperPromise;  // Error thrown here
}
```

**Browser errors are thrown when methods are called, not in constructor.**

---

## Summary: Code Architecture

### Node.js Architecture
```
User creates RE2 instance
    ↓
Constructor runs
    ↓
WASM wrapper created immediately (sync)
    ↓
Pattern validated immediately
    ↓
Ready to use immediately
    ↓
Methods execute directly (sync)
```

### Browser Architecture
```
User creates RE2 instance
    ↓
Constructor starts async init
    ↓
Constructor returns immediately
    ↓
User calls method
    ↓
Method awaits wrapperPromise
    ↓
First call: WASM loads & validates
    ↓
Subsequent calls: use cached WASM
    ↓
Methods return Promises
```

---

## Shared Code (95% identical)

Both implementations share:
- ✅ Same pattern translation logic (`translateRegExp()`)
- ✅ Same pattern escaping (`escapeRegExp()`)
- ✅ Same flag parsing
- ✅ Same helper methods (`getMaybeStickyIndex()`, `isMatchSuccessful()`, etc.)
- ✅ Same named groups handling
- ✅ Same replacement logic
- ✅ Same string properties (`source`, `flags`, etc.)

**Only difference is sync vs async execution!**

---

## Usage Impact

### For End Users

**Node.js:**
```javascript
const { RE2 } = require('re2-wasm');
const re = new RE2('\\d+', 'gu');
const result = re.exec('test 123');  // Works immediately
```

**Browser:**
```javascript
import { RE2 } from 're2-wasm';
const re = new RE2('\\d+', 'gu');
const result = await re.exec('test 123');  // Must await
```

### For TypeScript

**Node.js:**
```typescript
const re = new RE2('\\d+', 'gu');
const result: RE2ExecArray | null = re.exec('test 123');
```

**Browser:**
```typescript
const re = new RE2('\\d+', 'gu');
const result: RE2ExecArray | null = await re.exec('test 123');
```

---

## Why These Differences?

### Security & Performance
- Browsers require async WASM for non-blocking UI
- Prevents large WASM files from freezing the page
- Allows progressive loading and compilation

### Platform Constraints
- Node.js can load files synchronously from filesystem
- Browsers must fetch files over network asynchronously
- Browser WASM compilation happens async

### Design Trade-offs
- **Node.js**: Simple, direct, synchronous API
- **Browser**: Slightly more complex, but safe and non-blocking

---

## Migration Path

If you have code using the Node.js version and want to support browsers:

```javascript
// Before (Node.js only)
function validatePattern(text) {
  const re = new RE2(pattern, 'u');
  return re.test(text);
}

// After (Browser compatible)
async function validatePattern(text) {
  const re = new RE2(pattern, 'u');
  return await re.test(text);  // Add await
}
```

**That's it!** Just add `async/await`. The rest is identical.

---

## Key Takeaway

The implementations are **95% identical in logic**, but differ in **execution model**:
- **Node.js**: Synchronous, immediate
- **Browser**: Asynchronous, Promise-based

This difference is **necessary** because browsers require async WASM loading. The package handles this automatically via conditional exports, so users get the right version without configuration! 🎯
