<p align="center">
  <img src=".github/banner.jpg" alt="Aura Calc — Tactile Liquid Glass calculator built with DartNative" width="100%" />
</p>

<h1 align="center">Aura Calc</h1>

<p align="center">
  A tactile Liquid Glass mobile calculator built with <a href="https://dartnative.com"><strong>DartNative</strong></a> — rendering real native UIKit &amp; Android views from a single Dart codebase — and instantly previewable in <strong>DartNative Go</strong>.
</p>

<p align="center">
  <a href="https://auracalc-lyart.vercel.app"><strong>Preview in DartNative Go →</strong></a>
</p>

---

## Highlights

- **3 Liquid Glass Themes** — Instant switching between Sunset Amber, Cobalt Cyan, and Sage Charcoal.
- **Tactile Keypad** — Sculpted bevel keys, Lucide geometric symbols, and tuned haptic feedback.
- **Auto-Equal Mode** — Toggle live evaluation as you type or classic `=` evaluation right on the `=` key.
- **Scientific & Quick Tools** — Full expression engine with parentheses, scientific strip, unit converter, and history.
- **Custom Branding** — Bundled Yanone Kaffeesatz typography, tri-theme app icon, and launch splash screen.

---

## Preview on DartNative Go

### Instant Preview

Open **[auracalc-lyart.vercel.app](https://auracalc-lyart.vercel.app)** on a device with the **DartNative Go** app installed to launch Aura Calc immediately, or paste the URL directly into DartNative Go.

### Run Locally with DartNative Go

```bash
# Clone the repository
git clone https://github.com/crazidev/aura_calc.git
cd aura_calc

# Start the live dev server with hot reload
dngo start

# Or build and serve the static web preview bundle
dngo build preview --serve
```

---

## Run Natively with DartNative

To build and run Aura Calc as a true native iOS or Android app using the [DartNative CLI (`dn`)](https://dartnative.com/docs/getting-started/installation/):

```bash
# 1. Clone the repository
git clone https://github.com/crazidev/aura_calc.git
cd aura_calc

# 2. Generate the native iOS and Android project files
dn create .

# 3. Build and launch on a connected iOS/Android device or simulator
dn run
```

---

## Testing

```bash
dart run test/calculator_engine_test.dart
```

