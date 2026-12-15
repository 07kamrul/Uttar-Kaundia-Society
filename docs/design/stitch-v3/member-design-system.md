---
name: "Uttar Kaundia Society — Civic Portal"
description: "A refined, accessible, and responsive civic-modern design system for the Uttar Kaundia Housing Owners Welfare Society member portal."
---

## Overview

Uttar Kaundia Society is a bilingual (Bengali-first, English-supported) housing and land-owners welfare society portal. The visual language balances civic authority with everyday approachability: calm warm-ivory surfaces, deep botanical forest green for primary trust and actions, crisp tonal layering instead of heavy borders, and generous breathing room across desktop and mobile viewports.

Target audience: Land and property owners of Uttar Kaundia Mouza managing dues, plot records, neighbor directories, boundary maps, and society governance from both desktop browsers and mobile phones.

Style: **Civic Modern / Editorial Minimalism** — clear typographic hierarchy, scannable status indicators, high-contrast surfaces, and zero visual clutter.

## Colors

The palette is anchored in a deep botanical forest green (`#00331E` / `#164A32`) representing land stewardship and institutional trust, paired with warm off-white surfaces (`#F9FAF6`) and subtle sage-tinted neutral containers (`#F3F4F0`, `#EDEEEA`). A muted warm gold (`#8A6D2B`) marks society heritage accents sparingly, while semantic status colors (`success`, `warning`, `error`) are reserved strictly for verification and payment states.

- **Primary:** Deep forest green for primary CTAs, active navigation indicators, and key identity badges.
- **Surfaces:** Layered warm-neutral containers (`surface-container-lowest` `#FFFFFF` for elevated cards on `surface` `#F9FAF6`) to separate content cleanly without heavy dark divider bars.
- **Contrast:** Every section header uses high-contrast ink on light or tonal surfaces rather than dark text on dark bars.

```yaml
colors:
  accent-gold: "#8A6D2B"
  success: "#1D6B44"
  on-success: "#FFFFFF"
  success-container: "#D2F4DF"
  on-success-container: "#0B3D24"
  warning: "#9A4A05"
  on-warning: "#FFFFFF"
  warning-container: "#FEF3C7"
  on-warning-container: "#6B3100"
  light:
    primary: "#00331E"
    on-primary: "#FFFFFF"
    primary-container: "#164A32"
    on-primary-container: "#D2E8D8"
    secondary: "#4F6356"
    on-secondary: "#FFFFFF"
    secondary-container: "#CFE5D5"
    on-secondary-container: "#22342A"
    tertiary: "#4B1D1F"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#663234"
    on-tertiary-container: "#FFDAD9"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F9FAF6"
    on-background: "#191C1A"
    surface: "#F9FAF6"
    surface-dim: "#D9DAD6"
    surface-bright: "#F9FAF6"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F3F4F0"
    surface-container: "#EDEEEA"
    surface-container-high: "#E7E9E5"
    surface-container-highest: "#E1E3DF"
    on-surface: "#191C1A"
    surface-variant: "#DCE5DC"
    on-surface-variant: "#414943"
    outline: "#717972"
    outline-variant: "#C0C9C1"
    inverse-surface: "#2E312F"
    inverse-on-surface: "#F0F1ED"
    inverse-primary: "#9DD2B2"
  dark:
    primary: "#9DD2B2"
    on-primary: "#003822"
    primary-container: "#164A32"
    on-primary-container: "#D2E8D8"
    secondary: "#B6CCBC"
    on-secondary: "#22342A"
    secondary-container: "#384B3F"
    on-secondary-container: "#D2E8D8"
    tertiary: "#FEB3B4"
    on-tertiary: "#512124"
    tertiary-container: "#663234"
    on-tertiary-container: "#FFDAD9"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#111412"
    on-background: "#E1E3DF"
    surface: "#111412"
    surface-dim: "#111412"
    surface-bright: "#373A37"
    surface-container-lowest: "#0C0F0D"
    surface-container-low: "#191C1A"
    surface-container: "#1D201E"
    surface-container-high: "#282B28"
    surface-container-highest: "#333533"
    on-surface: "#E1E3DF"
    surface-variant: "#414943"
    on-surface-variant: "#C0C9C1"
    outline: "#8A938C"
    outline-variant: "#414943"
    inverse-surface: "#E1E3DF"
    inverse-on-surface: "#2E312F"
    inverse-primary: "#36684E"
```

## Typography

**Red Hat Display** anchors page titles, greetings, and financial figures with geometric clarity, while **Commissioner** handles body copy, Bengali-paired UI labels, and form controls with generous x-height and open counters. **Reddit Mono** is reserved for member IDs (`UKAMKS-1`), khatian/dag plot numbers, and tabular numeric codes. Every screen loads `Noto Sans Bengali` alongside these families as the script fallback so Bengali glyphs render with balanced weight and line height.

```yaml
typography:
  display-lg:
    fontFamily: "Red Hat Display"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Red Hat Display"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Red Hat Display"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Red Hat Display"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 30px
    letterSpacing: 0px
  headline-sm:
    fontFamily: "Red Hat Display"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Commissioner"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Commissioner"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-sm:
    fontFamily: "Commissioner"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Commissioner"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Commissioner"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Commissioner"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Commissioner"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  label-md:
    fontFamily: "Commissioner"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.1px
  label-sm:
    fontFamily: "Commissioner"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
  mono-sm:
    fontFamily: "Reddit Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

The portal uses a **Responsive App Shell**:
- **Desktop (`>= 1024px` / `lg:`):** Fixed-top utility header (`64px`), persistent left navigation rail (`260px`) with member summary card, and a fluid main content canvas (`max-w-7xl`) with `24px`–`32px` gutters.
- **Tablet & Mobile (`< 1024px`):** Collapsible slide-out navigation drawer triggered from the top bar, paired with a sticky bottom navigation bar for the 5 primary destinations (`হোম`, `পেমেন্ট`, `আমার জমি`, `সংগঠন`, `প্রোফাইল`). Multi-column grids collapse cleanly to `1` column on mobile (`390px`) and `2`–`3` columns on tablet/desktop.

A strict `4px` / `8px` base grid governs all padding and gaps.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 32px
  page-margin: 24px
```

## Elevation & Depth

Hierarchy relies on **tonal surface layering** (`surface` `#F9FAF6` → `surface-container-low` `#F3F4F0` → `surface-container-lowest` `#FFFFFF`) paired with subtle `1px` `outline-variant` borders and ultra-soft ambient shadows (`0 1px 3px rgba(25, 28, 26, 0.04)`) on interactive cards. Nested containers never exceed two levels deep.

## Shapes

Friendly, structured geometry: generous `16px` (`rounded-lg`) corners on primary cards, `12px` (`rounded-md`) on inputs, navigation items, and quick-action tiles, and `9999px` (`rounded-full`) on status pills, language toggles, and avatars.

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 20px
  full: 9999px
```

## Motion & Micro-interaction

Interactions are crisp, calm, and purposeful. Hover states and tab switches respond in `120ms`, while mobile drawers and modals enter smoothly over `220ms` with a decelerating curve. Only `transform`, `opacity`, and color properties animate.

```yaml
motion:
  state-change:
    duration: 120ms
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

- **Tone:** Respectful, clear, civic, and reassuring. Bengali is the primary interface language with natural, concise phrasing; English labels remain available via the header language toggle.
- **Terminology:** Consistent domain terms across all screens — `সদস্য আইডি` (Member ID), `খতিয়ান নং` (Khatian No.), `সিএস/আরএস দাগ` (CS/RS Dag), `শতাংশ` (Decimal), `বকেয়া` (Due), `পরিশোধিত` (Paid).
- **Action Labels:** Verb-led and outcome-clear (`পেমেন্ট করুন`, `সব পেমেন্ট দেখুন`, `নতুন সম্পত্তির আবেদন`, `সীমানা ম্যাপ দেখুন`).
- **Numbers & Dates:** Use `tabular-nums` for currency (`৳ ০`, `৳ ৫০০.০০`), plot numbers, and phone numbers (`+৮৮০ ১৭৫৮ ২৯০৪২৯`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
