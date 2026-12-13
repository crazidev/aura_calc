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

- **Three Curated Themes** — Switch seamlessly between **Sunset Amber**, **Cobalt Cyan**, and **Sage Charcoal** from an expanding Liquid Glass toolbar with color-reflected tactile swatches.
- **Sculpted Tactile Keypad** — Top-lit gradient bevel rims, curved inner highlights, subtle operator glow, Lucide geometric symbols (`÷`, `×`, `−`, `+`, `=`, `%`), and tuned haptic feedback.
- **Auto-Equal Mode Toggle** — A compact, theme-matched mini switch mounted on the top-left of `=` (tap directly or long-press `=`):
  - **OFF (default):** Type expressions in the main display and evaluate on `=`.
  - **ON:** Expressions stream on the top line while the main result updates live as you type.
- **Expression Engine & Quick Tools** — Operator precedence, parentheses with implicit multiplication, percentage, sign toggle (`±`), square root (`√x`), collapsible scientific strip (`x²`, `1/x`, `π`, `^`, `sin`, `cos`), unit converter presets (`°C ↔ °F`, `km → mi`, `kg → lb`, `cm → in`), and calculation history.
- **Custom Typography & Branding** — Bundled **Yanone Kaffeesatz** & **Lucide** fonts, custom `1024×1024` tri-theme app icon (`assets/icon.png`), and matching launch splash screen (`assets/splash.png`).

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

