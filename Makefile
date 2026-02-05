# Common source files
RE2_SOURCES = wrap/re2_wrap.cc deps/re2/re2/bitstate.cc deps/re2/re2/compile.cc deps/re2/re2/dfa.cc deps/re2/re2/filtered_re2.cc deps/re2/re2/mimics_pcre.cc deps/re2/re2/nfa.cc deps/re2/re2/onepass.cc deps/re2/re2/parse.cc deps/re2/re2/perl_groups.cc deps/re2/re2/prefilter.cc deps/re2/re2/prefilter_tree.cc deps/re2/re2/prog.cc deps/re2/re2/re2.cc deps/re2/re2/regexp.cc deps/re2/re2/set.cc deps/re2/re2/simplify.cc deps/re2/re2/stringpiece.cc deps/re2/re2/tostring.cc deps/re2/re2/unicode_casefold.cc deps/re2/re2/unicode_groups.cc deps/re2/util/rune.cc deps/re2/util/strutil.cc

# Common emscripten flags
COMMON_FLAGS = --bind -s WASM=1 -I deps/re2

# Node.js specific flags
NODE_FLAGS = -s NODEJS_CATCH_EXIT=0 -s NODEJS_CATCH_REJECTION=0 -s ENVIRONMENT=node -s WASM_ASYNC_COMPILATION=0

# Browser specific flags - use MODULARIZE for better compatibility
BROWSER_FLAGS = -s ENVIRONMENT=web -s MODULARIZE=1 -s EXPORT_ES6=1 -s EXPORT_NAME="createRE2Module" -s SINGLE_FILE=1

all: wasm/re2.js wasm/re2.browser.js

wasm/re2.js: $(RE2_SOURCES)
	mkdir -p wasm
	emcc $(COMMON_FLAGS) $(NODE_FLAGS) -o wasm/re2.js $(RE2_SOURCES)

wasm/re2.browser.js: $(RE2_SOURCES)
	mkdir -p wasm
	emcc $(COMMON_FLAGS) $(BROWSER_FLAGS) -o wasm/re2.browser.js $(RE2_SOURCES)

clean:
	rm -rf wasm/*.js wasm/*.wasm

