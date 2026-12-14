---
name: "Uttor Kaundia Society — Admin Design System"
description: "Smart, civic-grade administration and committee portal design system for Uttor Kaundia Housing Owners' Welfare Society across web and mobile."
---

## Overview

Uttor Kaundia Society Admin is a **Corporate / Modern** civic governance and financial administration platform built for society committee members, treasurers, and super-admins. The interface balances institutional trust and transparency with effortless daily workflows across both desktop web and mobile apps.

The visual language preserves the society's signature heritage palette—deep forest green and warm gold on crisp, sun-warmed parchment surfaces—while upgrading information hierarchy, progressive disclosure, touch-friendly controls, and scannable data density.

## Colors

The palette pairs a deep **Forest Green** primary (`#032514` / `#1A3B28`) representing civic trust and stability with a warm **Heritage Gold** secondary (`#765A0A` / `#FFD87F`) for committee highlights, active states, and pending-action banners. Surfaces sit on warm parchment (`#FAF9F6`) with crisp white cards (`#FFFFFF`) for clear visual separation without heavy borders.

- **Primary:** Deep forest green for primary actions, active navigation pills, and key headers.
- **Secondary:** Warm heritage gold for approval banners, subtle active accents, and committee badges.
- **Semantic Status:** Distinct green (`success`), amber (`warning`), and crimson (`error`) tokens reserved strictly for transaction states, approvals, and destructive actions.

```yaml
colors:
  success: "#146C2E"
  on-success: "#FFFFFF"
  success-container: "#D3F5DC"
  on-success-container: "#0B461B"
  warning: "#8C5A00"
  on-warning: "#FFFFFF"
  warning-container: "#FFEFD2"
  on-warning-container: "#5A3800"
  light:
    primary: "#032514"
    on-primary: "#FFFFFF"
    primary-container: "#1A3B28"
    on-primary-container: "#D4FADE"
    secondary: "#765A0A"
    on-secondary: "#FFFFFF"
    secondary-container: "#FFD87F"
    on-secondary-container: "#3F2E00"
    tertiary: "#37141A"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#50292E"
    on-tertiary-container: "#FFD9DC"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FAF9F6"
    on-background: "#1A1C1A"
    surface: "#FAF9F6"
    surface-dim: "#DADAD7"
    surface-bright: "#FAF9F6"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F4F4F0"
    surface-container: "#EEEEEA"
    surface-container-high: "#E8E8E5"
    surface-container-highest: "#E3E3DF"
    on-surface: "#1A1C1A"
    surface-variant: "#DEE4DC"
    on-surface-variant: "#424843"
    outline: "#727972"
    outline-variant: "#C2C8C1"
    inverse-surface: "#2F312F"
    inverse-on-surface: "#F1F1ED"
    inverse-primary: "#AACFB5"
    shadow: "#000000"
    scrim: "#000000"
  dark:
    primary: "#AACFB5"
    on-primary: "#153724"
    primary-container: "#1A3B28"
    on-primary-container: "#D4FADE"
    secondary: "#E7C26B"
    on-secondary: "#3F2E00"
    secondary-container: "#6B5100"
    on-secondary-container: "#FFEFD2"
    tertiary: "#F3B7BD"
    on-tertiary: "#4B252A"
    tertiary-container: "#50292E"
    on-tertiary-container: "#FFD9DC"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#121412"
    on-background: "#E3E3DF"
    surface: "#121412"
    surface-dim: "#121412"
    surface-bright: "#383A37"
    surface-container-lowest: "#0D0F0D"
    surface-container-low: "#1A1C1A"
    surface-container: "#1E201E"
    surface-container-high: "#292A28"
    surface-container-highest: "#333533"
    on-surface: "#E3E3DF"
    surface-variant: "#424843"
    on-surface-variant: "#C2C8C1"
    outline: "#8C928C"
    outline-variant: "#424843"
    inverse-surface: "#E3E3DF"
    inverse-on-surface: "#2F312F"
    inverse-primary: "#446650"
    shadow: "#000000"
    scrim: "#000000"
```

## Typography

**Hind Siliguri** serves both `headline` and `body` roles, delivering crisp, modern Bengali letterforms with generous counters and balanced Latin/numeric glyphs for bilingual admin workflows. **Source Code Pro** is used for `mono` identifiers such as fee keys, account numbers, routing codes, and audit log action tokens. Currency figures and metrics always use `tabular-nums`.

```yaml
typography:
  display-md:
    fontFamily: "Hind Siliguri"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-md-mobile:
    fontFamily: "Hind Siliguri"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 26px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.25px
  headline-lg-mobile:
    fontFamily: "Hind Siliguri"
    fontSize: 22px
    fontWeight: 700
    lineHeight: 30px
    letterSpacing: 0px
  headline-md:
    fontFamily: "Hind Siliguri"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Hind Siliguri"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Hind Siliguri"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 21px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Hind Siliguri"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Hind Siliguri"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Hind Siliguri"
    fontSize: 11px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
  mono-md:
    fontFamily: "Source Code Pro"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "Source Code Pro"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

The desktop web app uses a persistent `260px` left navigation rail paired with a fluid main workspace (max-width `1280px` content container) and `24px` page gutters. Mobile app screens use a `390px` single-column layout with `16px` horizontal padding, sticky top contextual header, and a bottom navigation bar (`4`–`5` primary destinations) plus a "More" drawer for secondary admin tools.

Spacing follows a strict `4px` base grid (`4px`, `8px`, `12px`, `16px`, `24px`, `32px`, `48px`). Internal component padding (`8px`–`16px`) stays smaller than card/section gaps (`16px`–`24px`).

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 48px
  page-margin: 24px
```

## Elevation & Depth

Hierarchy relies on **tonal surface layering** (`surface` `#FAF9F6` → `surface-container-low` `#F4F4F0` → `surface-container-lowest` `#FFFFFF`) paired with subtle `1px` `outline-variant` borders rather than heavy drop shadows. Modals, drawers, and floating sheets use a soft ambient shadow (`0 12px 32px rgba(3, 37, 20, 0.12)`) over a `scrim` backdrop.

## Shapes

Corners are approachable yet structured: `8px` (`DEFAULT`) for inputs and secondary buttons, `12px` (`md`) for cards and list rows, `16px` (`lg`) for modals and metric panels, and `9999px` (`full`) for status badges, filter pills, and language toggles.

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is crisp, purposeful, and understated. Interactive controls respond immediately (`100ms`), while modals and drawers decelerate smoothly (`250ms`). No decorative loops or layout-shifting animations are permitted.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 250ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Clear, respectful, and civic-minded in Bengali (`বাংলা`), using polite imperative verbs (`যোগ করুন`, `সংরক্ষণ করুন`, `পরবর্তী`, `বাতিল করুন`) rather than generic labels.
- **Bilingual clarity:** Primary UI copy is in Bengali (`বাংলা`), with English technical identifiers (keys, bank codes, audit event names) rendered in `mono-md` / `mono-sm` for unambiguous admin auditing.
- **Numbers & currency:** Use `৳` (Taka) prefix with `tabular-nums` formatting (`৳ ১,৫০০` or `৳ 1,500` consistent per view).
- **Empty & error states:** Always explain why a list is empty and provide one clear next action button.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
