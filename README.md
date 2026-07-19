# kaappi-math

Math and statistics library for [Kaappi Scheme](https://github.com/kaappi/kaappi),
written in Zig. Demonstrates the [Zig extension](https://kaappi-lang.org/guide/zig-extensions/)
pattern.

No external dependencies. Pure math functions compiled to a shared library.

## Install

```bash
thottam install kaappi-math
```

Or build from source (requires [Zig](https://ziglang.org/download/) —
the Makefile runs `zig build-lib`):

```bash
make
cp libkaappi_math.dylib ~/.kaappi/lib/   # libkaappi_math.so on Linux
kaappi --lib-path ./lib tests/test-math.scm
```

The copy step is what `thottam install` does for you: kaappi's `ffi-open`
looks in `~/.kaappi/lib/` for installed libraries. Setting
`DYLD_LIBRARY_PATH` instead does not work on macOS — the notarized
release binary's hardened runtime ignores it. Release binaries before
v0.16.0 cannot load locally built libraries at all (they lack the
`disable-library-validation` entitlement), so if `ffi-open` still fails
after copying, check `kaappi --version` and upgrade.

## Usage

```scheme
(import (kaappi math))

;; Scalar operations
(lerp 0 100 0.5)        ;=> 50.0
(clamp 15 0 10)          ;=> 10.0
(deg->rad 180)           ;=> 3.14159...
(rad->deg 3.14159)       ;=> 180.0

;; Vector operations (any dimension)
(vec-dot '(1 2 3) '(4 5 6))       ;=> 32.0
(vec-magnitude '(3 4))             ;=> 5.0
(vec-distance '(0 0) '(3 4))      ;=> 5.0
(vec-normalize '(3 4))             ;=> (0.6 0.8)

;; Statistics
(mean '(1 2 3 4 5))               ;=> 3.0
(std-dev '(2 4 4 4 5 5 7 9))      ;=> 2.0
(variance '(2 4 4 4 5 5 7 9))     ;=> 4.0

;; Full statistics summary
(statistics '(1 2 3 4 5))
;=> ((count . 5) (mean . 3.0) (std-dev . 1.414...)
;    (variance . 2.0) (min . 1.0) (max . 5.0) (sum . 15.0))
```

## API

### Scalar

| Procedure | Description |
|-----------|-------------|
| `(lerp a b t)` | Linear interpolation: a + (b - a) * t |
| `(clamp x lo hi)` | Clamp x to [lo, hi] |
| `(deg->rad d)` | Degrees to radians |
| `(rad->deg r)` | Radians to degrees |

### Vectors

Vectors are plain lists of numbers. Any dimension works.

| Procedure | Description |
|-----------|-------------|
| `(vec-dot a b)` | Dot product |
| `(vec-magnitude v)` | Length (L2 norm) |
| `(vec-distance a b)` | Euclidean distance |
| `(vec-normalize v)` | Unit vector |

### Statistics

| Procedure | Description |
|-----------|-------------|
| `(mean lst)` | Arithmetic mean |
| `(std-dev lst)` | Population standard deviation |
| `(variance lst)` | Population variance |
| `(statistics lst)` | Full summary as association list |

## Architecture

The library uses Kaappi's FFI to call Zig-compiled native code:

- **`src/math.zig`** — Zig implementation with `export fn` (C ABI)
- **`lib/kaappi/math/ffi.sld`** — low-level FFI bindings
- **`lib/kaappi/math.sld`** — high-level Scheme API

Statistics use an accumulator pattern: the Zig side maintains running
sums, and the Scheme side feeds values one at a time. This avoids the
4-parameter FFI limit while keeping numerical computation in native code.

## License

MIT
