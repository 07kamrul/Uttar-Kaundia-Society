---
name: "Uttar Kaundia Civic Emerald"
description: "Calm, trustworthy modern civic design system for Uttar Kaundia Residential Landowners' Welfare Society, built for older landowners on mid-range Android phones and executive committee admins on laptops."
---

## Overview

**Uttar Kaundia Civic Emerald** is the design system for **উত্তর কাউন্দিয়া আবাসন মালিক কল্যাণ সোসাইটি** (Uttar Kaundia Residential Landowners' Welfare Society). It blends the clarity and authority of a well-made public civic service with the warmth and reassurance of a friendly community banking app, rooted in residential land and greenery.

The primary user is a 55-year-old plot owner using a mid-range Android phone on a slow mobile connection who needs to finish any task—checking status, paying monthly dues, or viewing land records—in under a minute without help. Executive committee administrators use the same system on laptops to review applications, verify payments, and govern society records.

### Do's and Don'ts
- **Do** keep every touch target at least `48px` tall (`44px` minimum in dense admin tables).
- **Do** place input labels above the field—never use placeholder-only inputs.
- **Do** pair every icon with a clear text label.
- **Do** format currency with `৳` before the amount, Bangla digits (`০১২৩৪৫৬৭৮৯`), and thousands separators (e.g. `৳ ১২,০০০`), using `tabular-nums`.
- **Don't** use stock photos of people, emojis as icons, heavy gradients, or glassmorphism (`backdrop-blur`).
- **Don't** rely on color alone to convey status; pair status colors with text labels and outlined icons.

## Colors

Warm cream (`#FAF8F1`) grounds the experience like official paper, while pure white cards (`#FFFFFF`) with crisp `1px` borders (`#E2DBC5`) separate information cleanly. Deep emerald (`#1F3D2A`) anchors primary actions and civic trust, while warm gold (`#A9791E` / `#8A611A`) is reserved strictly for highlights, pending verification states, and badges. Error red (`#9C3A2C`) signals dues and validation issues.

```yaml
colors:
  light:
    background: "#FAF8F1"
    on-background: "#1A2A20"
    surface: "#FFFFFF"
    on-surface: "#1A2A20"
    on-surface-variant: "#47564A"
    outline: "#E2DBC5"
    placeholder: "#78826F"
    primary: "#1F3D2A"
    on-primary: "#FFFFFF"
    primary-hover: "#2E5138"
    primary-container: "#E5EDE1"
    on-primary-container: "#1F3D2A"
    gold: "#A9791E"
    on-gold: "#1A1A1A"
    gold-strong: "#8A611A"
    on-gold-strong: "#FFFFFF"
    gold-container: "#F1E4C3"
    on-gold-container: "#5C400D"
    error: "#9C3A2C"
    on-error: "#FFFFFF"
    error-container: "#F4E1DA"
    on-error-container: "#9C3A2C"
  dark:
    background: "#10140D"
    on-background: "#EEF0E5"
    surface: "#181D14"
    on-surface: "#EEF0E5"
    on-surface-variant: "#C2CAB6"
    outline: "#2C3324"
    placeholder: "#78826F"
    primary: "#8FC397"
    on-primary: "#10140D"
    primary-hover: "#ACCFB4"
    primary-container: "#1F3D2A"
    on-primary-container: "#C8EBD0"
    gold: "#DDBB68"
    on-gold: "#10140D"
    gold-strong: "#F6BD5D"
    on-gold-strong: "#10140D"
    gold-container: "#432C00"
    on-gold-container: "#FFDEAD"
    error: "#E2917E"
    on-error: "#10140D"
    error-container: "#4A262B"
    on-error-container: "#FFDAD6"
```

## Typography

**Hind Siliguri** (`400`, `600`, `700`) serves both Bangla and English copy with generous counters and crisp legibility on mid-range screens. All numbers—especially currency amounts (`৳ ১২,০০০`), dates, and member IDs—use `tabular-nums`. **JetBrains Mono** is reserved for technical identifiers like transaction IDs (`TrxID`) and permission keys.

```yaml
typography:
  headline-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Hind Siliguri"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: 0px
  headline-sm:
    fontFamily: "Hind Siliguri"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  kpi-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 38px
    letterSpacing: 0px
    fontFeature: "'tnum' 1"
  body-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 18px
    fontWeight: 400
    lineHeight: 28px
    letterSpacing: 0px
  body-md:
    fontFamily: "Hind Siliguri"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-sm:
    fontFamily: "Hind Siliguri"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

The layout follows a **Fluid Grid** on mobile (`390px`, single-column stack with `16px` page padding and `56px` fixed bottom navigation bar) and a **12-column Fixed-Max-Width Grid** (`1200px` max content width) on desktop (`1280px`) alongside a `260px`–`272px` left sidebar. All spacing strictly adheres to an `8px` grid (with `4px` half-steps for micro-gaps).

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 48px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy is established primarily through surface contrast (`#FFFFFF` cards resting on `#FAF8F1` warm cream) and crisp `1px` borders (`#E2DBC5`), paired with soft, understated ambient shadows (`0 2px 8px rgba(26, 42, 32, 0.05)`) on interactive cards and floating controls. No heavy drop shadows, no neon glows, and no glassmorphism.

## Shapes

Generous, friendly rounding softens the civic structure without feeling playful: `16px` (`lg`) for cards, `12px` (`md`) for buttons and form inputs, and `9999px` (`full`) for status chips, segmented controls, and floating help pills.

```yaml
rounded:
  sm: 8px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is calm, immediate, and restrained. Button presses and focus rings respond within `100ms`, while bottom sheets and drawers glide in over `220ms` with smooth deceleration. Nothing loops decoratively, and `prefers-reduced-motion` is honored.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Warm, respectful, and direct—like a helpful society secretary speaking clearly to an elder landowner. Avoid bureaucratic jargon.
- **Language & numerals:** Bangla is primary (`বাংলা | English` toggle in header). Always use Bangla digits (`০১২৩৪৫৬৭৮৯`) and place `৳` before amounts with a space and thousands separator (`৳ ১,৫০০`).
- **Action labels:** Name the outcome with a clear verb (`পেমেন্ট করুন`, `আবেদন জমা দিন`, `সব পেমেন্ট দেখুন`).
- **Error & empty states:** State what happened calmly and provide a single clear recovery action (`তথ্য লোড করা যায়নি।` + `আবার চেষ্টা করুন`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
