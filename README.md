# Aura Calc

A tactile Liquid Glass mobile calculator built with **DartNative** and **DartNative Go**.

## Features

- **Three Curated Themes**: Sunset Amber, Cobalt Cyan, and Sage Charcoal — instant theme switching from an expanding Liquid Glass toolbar with color-reflected 5px tactile swatches.
- **Sculpted Tactile Keypad**: Top-lit gradient bevel rims, curved top/bottom inner highlights, subtle operator center glow, Lucide geometric operation icons (`÷`, `×`, `−`, `+`, `=`, `%`), and tuned haptic feedback.
- **Auto-Equal Mode Toggle**: Compact theme-matched mini switch on the top-left of `=` (toggle via long-press on `=` or direct tap).
  - **OFF (default)**: Type expressions in the main display and evaluate on `=`.
  - **ON**: Expressions appear live on the top line while the main result updates automatically as you type.
- **Expression Engine**: Operator precedence, parentheses with implicit multiplication, percentage, sign toggle (`±`), square root (`√x`), collapsible scientific strip (`x²`, `1/x`, `π`, `^`, `sin`, `cos`), unit converter, and calculation history.
- **Custom Typography & Branding**: Bundled **Yanone Kaffeesatz** & **Lucide** icon fonts, custom `1024×1024` tri-theme app icon (`assets/icon.png`), and matching splash screen (`assets/splash.png`).

## Running with DartNative Go

```bash
# Live dev server with hot reload
dngo start

# Static web preview bundle
dngo build preview --serve

# Run engine verification tests
dart run test/calculator_engine_test.dart
```
