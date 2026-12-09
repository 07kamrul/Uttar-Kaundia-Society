---
name: "Uttar Kaundia Society — Civic Heritage"
description: "A warm, trustworthy, and modern civic registration design system pairing deep forest emerald with heritage cream and gold accents."
---

## Overview

The Uttar Kaundia Abashon Malik Kalyan Society design system balances **official civic authority** with **approachable, everyday clarity** for property owners and residents completing multi-step registration. Inspired by institutional heritage and modern digital public services, it uses a **Corporate / Modern** foundation softened by warm cream paper surfaces, deep forest emerald actions, and crisp typographic hierarchy in Bangla (`Hind Siliguri`).

## Colors

The palette anchors on **Deep Forest Emerald** (`#082716` / `#1F3D2A`) for primary actions and active progress, **Warm Heritage Gold** (`#7F5700` / `#FFC564`) for official emblems and subtle highlights, and **Warm Cream** (`#FAF9F6`) with pure white (`#FFFFFF`) elevated form cards so long-form inputs remain effortless to scan.

- **Primary:** Deep forest emerald for primary buttons, active step indicators, and selected toggles.
- **Secondary:** Warm heritage gold for official society badges, seals, and subtle highlights.
- **Surface Hierarchy:** Warm cream canvas (`surface`) supporting crisp white form cards (`surface-container-lowest`) and subtle tonal recesses (`surface-container-low`) for read-only or secondary summary states.

```yaml
colors:
  success: "#1F5132"
  on-success: "#FFFFFF"
  success-container: "#E5EDE1"
  on-success-container: "#183624"
  light:
    primary: "#082716"
    on-primary: "#FFFFFF"
    primary-container: "#1F3D2A"
    on-primary-container: "#FFFFFF"
    secondary: "#7F5700"
    on-secondary: "#FFFFFF"
    secondary-container: "#FFEEDA"
    on-secondary-container: "#432C00"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FAF9F6"
    on-background: "#1A1C1A"
    surface: "#FAF9F6"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F4F4F0"
    surface-container: "#EEEEEA"
    surface-container-high: "#E8E8E5"
    on-surface: "#1A1C1A"
    on-surface-variant: "#424843"
    outline: "#727972"
    outline-variant: "#C2C8C1"
  dark:
    primary: "#ACCFB4"
    on-primary: "#183624"
    primary-container: "#1F3D2A"
    on-primary-container: "#D6FADE"
    secondary: "#F6BD5D"
    on-secondary: "#432C00"
    secondary-container: "#8E6200"
    on-secondary-container: "#FFE9CC"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#121412"
    on-background: "#E3E3DF"
    surface: "#121412"
    surface-container-lowest: "#0D0F0D"
    surface-container-low: "#1A1C1A"
    surface-container: "#1E201E"
    surface-container-high: "#292A28"
    on-surface: "#E3E3DF"
    on-surface-variant: "#C2C8C1"
    outline: "#8C928B"
    outline-variant: "#424843"
```

## Typography

**Hind Siliguri** serves both headline and body roles, chosen for its clean geometric-humanist Bangla glyphs, generous counters, and crisp legibility at form label sizes. **Spline Sans Mono** handles structured identifiers such as NID digits, phone country codes, and registration dates with tabular precision.

```yaml
typography:
  headline-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.2px
  headline-md:
    fontFamily: "Hind Siliguri"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: 0px
  headline-sm:
    fontFamily: "Hind Siliguri"
    fontSize: 17px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Hind Siliguri"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Hind Siliguri"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 20px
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
    fontFamily: "Spline Sans Mono"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

A **Fixed-Max-Width Grid** (max `1152px`) on desktop pairs a sticky `280px` progress rail with a spacious main form canvas (`1fr`), collapsing cleanly to a single column on mobile and tablet. An `8px` base spacing grid (with a `4px` micro-step) keeps field groups, section cards, and page margins aligned.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 40px
  page-margin: 24px
```

## Elevation & Depth

Hierarchy relies on **tonal surface separation** and **low-contrast hairline outlines** (`outline-variant`) rather than heavy drop shadows. Form cards sit on pure white (`surface-container-lowest`) with a `1px` `outline-variant` border over the warm cream canvas, while interactive focus states use a crisp `2px` primary ring.

## Shapes

Generous yet disciplined rounding (`12px` for cards, `8px` for form inputs and buttons, `9999px` for status pills and avatar previews) creates an approachable, modern civic feel.

```yaml
rounded:
  sm: 6px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions are crisp and immediate. Button hovers, toggle switches, and focus rings respond within `120ms`, while progressive-disclosure panels (such as expanding the permanent address section) enter smoothly in `200ms` with deceleration. All motion respects `prefers-reduced-motion`.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Respectful, clear, and reassuring — formal enough for an official housing society, warm enough that any homeowner can complete it without assistance.
- **Language & Script:** Primary UI in natural, everyday Bangla (`বাংলা`), keeping universally recognized abbreviations (`NID`, `WhatsApp`, `JPG/PNG`) clear and scannable.
- **Action labels:** Verb-led and specific to the next step (e.g., `পরবর্তী: সম্পত্তির তথ্য`, `খসড়া সংরক্ষণ করুন`, `ছবি তুলুন বা বেছে নিন`).
- **Progressive disclosure:** Keep defaults smart (pre-filled `ঢাকা / ঢাকা / সাভার`, collapsed duplicate permanent address when identical to present address) and show inline helper hints only where format matters (`১০, ১৩ বা ১৭ সংখ্যার NID`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Select** → `@components/select.html` — `select-native`, `select-custom`
