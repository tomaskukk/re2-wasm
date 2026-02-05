# Using re2-wasm with Bundlers

This guide shows how to use re2-wasm with popular JavaScript bundlers.

## Webpack

### Configuration

In your `webpack.config.js`, you need to configure Webpack to handle WASM files:

```javascript
module.exports = {
  // ... other config
  experiments: {
    asyncWebAssembly: true,
  },
  module: {
    rules: [
      {
        test: /\.wasm$/,
        type: 'webassembly/async',
      },
    ],
  },
};
```

### Usage

```javascript
import {RE2} from 're2-wasm';

async function validateEmail(email) {
  const emailPattern = '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$';
  const re = new RE2(emailPattern, 'u');
  return await re.test(email);
}

validateEmail('user@example.com').then(isValid => {
  console.log('Email is valid:', isValid);
});
```

## Vite

Vite handles WASM files automatically with ES modules. No special configuration needed!

### Usage

```javascript
import {RE2} from 're2-wasm';

// Use directly in your Vue/React/Svelte components
export async function useRegex(pattern, flags) {
  const re = new RE2(pattern, flags);

  return {
    test: async str => await re.test(str),
    exec: async str => await re.exec(str),
    match: async str => await re.match(str),
  };
}
```

## Rollup

Add the `@rollup/plugin-wasm` plugin:

```bash
npm install --save-dev @rollup/plugin-wasm
```

### Configuration

```javascript
// rollup.config.js
import wasm from '@rollup/plugin-wasm';

export default {
  // ... other config
  plugins: [
    wasm({
      sync: [], // Don't force sync loading
    }),
  ],
};
```

## Parcel

Parcel 2+ handles WASM files automatically. Just import and use:

```javascript
import {RE2} from 're2-wasm';

// Use in your application
const re = new RE2('\\d+', 'gu');
re.exec('test 123').then(result => console.log(result));
```

## esbuild

esbuild doesn't natively support WASM imports, but you can use a plugin:

```bash
npm install --save-dev esbuild-plugin-wasm
```

```javascript
// build.js
const esbuild = require('esbuild');
const wasmPlugin = require('esbuild-plugin-wasm');

esbuild.build({
  entryPoints: ['src/index.js'],
  bundle: true,
  outfile: 'dist/bundle.js',
  plugins: [wasmPlugin()],
});
```

## React Example

```jsx
import React, {useState, useEffect} from 'react';
import {RE2} from 're2-wasm';

function RegexValidator() {
  const [pattern, setPattern] = useState('\\d+');
  const [input, setInput] = useState('test 123');
  const [matches, setMatches] = useState(null);

  useEffect(() => {
    async function testRegex() {
      try {
        const re = new RE2(pattern, 'gu');
        const result = await re.exec(input);
        setMatches(result);
      } catch (error) {
        console.error('Invalid regex:', error);
        setMatches(null);
      }
    }
    testRegex();
  }, [pattern, input]);

  return (
    <div>
      <input
        value={pattern}
        onChange={e => setPattern(e.target.value)}
        placeholder="Regex pattern"
      />
      <input
        value={input}
        onChange={e => setInput(e.target.value)}
        placeholder="Test string"
      />
      <div>Matches: {matches ? JSON.stringify(matches) : 'No matches'}</div>
    </div>
  );
}

export default RegexValidator;
```

## Vue Example

```vue
<template>
  <div>
    <input v-model="pattern" placeholder="Regex pattern" />
    <input v-model="testString" placeholder="Test string" />
    <div v-if="matches">Matches: {{ matches }}</div>
    <div v-else>No matches</div>
  </div>
</template>

<script>
import {ref, watch} from 'vue';
import {RE2} from 're2-wasm';

export default {
  setup() {
    const pattern = ref('\\d+');
    const testString = ref('test 123');
    const matches = ref(null);

    watch(
      [pattern, testString],
      async () => {
        try {
          const re = new RE2(pattern.value, 'gu');
          matches.value = await re.exec(testString.value);
        } catch (error) {
          console.error('Invalid regex:', error);
          matches.value = null;
        }
      },
      {immediate: true}
    );

    return {pattern, testString, matches};
  },
};
</script>
```

## Common Issues

### WASM file not found

If you get errors about the WASM file not being found, make sure your bundler is configured to:

1. Copy WASM files to the output directory
2. Handle the correct MIME type for WASM files
3. Support async WASM loading

### TypeScript errors

If using TypeScript, make sure you have the type definitions:

```json
{
  "compilerOptions": {
    "moduleResolution": "node",
    "esModuleInterop": true
  }
}
```

### Server MIME types

When serving your application, ensure your server sends the correct MIME type for WASM files:

- Apache: Add to `.htaccess`:

  ```apache
  AddType application/wasm .wasm
  ```

- Nginx: Add to config:

  ```nginx
  types {
    application/wasm wasm;
  }
  ```

- Node.js/Express:
  ```javascript
  app.use(
    express.static('public', {
      setHeaders: (res, path) => {
        if (path.endsWith('.wasm')) {
          res.set('Content-Type', 'application/wasm');
        }
      },
    })
  );
  ```
