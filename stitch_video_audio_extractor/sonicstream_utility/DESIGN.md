---
name: SonicStream Utility
colors:
  surface: '#131315'
  surface-dim: '#131315'
  surface-bright: '#39393b'
  surface-container-lowest: '#0e0e10'
  surface-container-low: '#1b1b1d'
  surface-container: '#1f1f21'
  surface-container-high: '#2a2a2c'
  surface-container-highest: '#353437'
  on-surface: '#e4e2e4'
  on-surface-variant: '#c1c6d7'
  inverse-surface: '#e4e2e4'
  inverse-on-surface: '#303032'
  outline: '#8b90a0'
  outline-variant: '#414755'
  surface-tint: '#adc6ff'
  primary: '#adc6ff'
  on-primary: '#002e69'
  primary-container: '#4b8eff'
  on-primary-container: '#00285c'
  inverse-primary: '#005bc1'
  secondary: '#c2c1ff'
  on-secondary: '#1800a7'
  secondary-container: '#3630bf'
  on-secondary-container: '#b1b1ff'
  tertiary: '#42e355'
  on-tertiary: '#00390a'
  tertiary-container: '#00a82f'
  on-tertiary-container: '#003208'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#d8e2ff'
  primary-fixed-dim: '#adc6ff'
  on-primary-fixed: '#001a41'
  on-primary-fixed-variant: '#004493'
  secondary-fixed: '#e2dfff'
  secondary-fixed-dim: '#c2c1ff'
  on-secondary-fixed: '#0c006b'
  on-secondary-fixed-variant: '#332dbc'
  tertiary-fixed: '#70ff76'
  tertiary-fixed-dim: '#42e355'
  on-tertiary-fixed: '#002204'
  on-tertiary-fixed-variant: '#005313'
  background: '#131315'
  on-background: '#e4e2e4'
  surface-variant: '#353437'
typography:
  display:
    fontFamily: Inter
    fontSize: 34px
    fontWeight: '700'
    lineHeight: 41px
    letterSpacing: -0.02em
  headline:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.01em
  subhead:
    fontFamily: Inter
    fontSize: 17px
    fontWeight: '600'
    lineHeight: 22px
  body-lg:
    fontFamily: Inter
    fontSize: 17px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Inter
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 20px
  label-caps:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.05em
  mono-data:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '500'
    lineHeight: 18px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 4px
  margin-main: 20px
  gutter: 12px
  stack-sm: 8px
  stack-md: 16px
  stack-lg: 24px
---

## Brand & Style

The design system is anchored in the **Corporate / Modern** aesthetic, specifically tailored for the high-performance expectations of iOS utility software. It evokes a sense of "technical precision" and "unwavering reliability." The target audience consists of content creators, students, and professionals who require a frictionless, tool-like experience where the interface recedes to highlight the task at hand.

The visual language balances the density of a functional tool with the elegance of modern mobile design. It utilizes a refined "Utilitarian Modernism" approach—avoiding decorative flourishes in favor of clear information hierarchy, high-quality micro-interactions, and a logical flow that mirrors the technical process of data conversion.

## Colors

The palette is optimized for a dark-mode-first utility experience, reducing eye strain during precise tasks. 

- **Primary & Secondary:** A range of deep "Midnight" blues and "Slate" grays form the foundation of the interface, providing a stable, professional backdrop.
- **Accent:** A vibrant "Electric Blue" (#007AFF) is reserved exclusively for primary actions like "Convert" or "Download," ensuring high affordance.
- **Semantic:** Success states use a technical green, while warnings utilize a cautious amber to maintain the "instrument panel" feel.
- **Surfaces:** Backgrounds use a true black (#000000) for OLED efficiency, with elevated containers using varied shades of slate gray to define hierarchy.

## Typography

The design system utilizes **Inter** for its exceptional legibility and "San Francisco-adjacent" functional clarity. The typographic scale is highly disciplined:

- **Display & Headlines:** Used for page titles and large file names, using tight letter-spacing for a modern look.
- **Body:** Follows standard iOS sizing for familiarity and comfort.
- **Label Caps:** Small, all-caps labels are used for metadata headers (e.g., BITRATE, FORMAT) to create a distinct visual separator from user data.
- **Mono-data:** While using Inter, numeric data such as timestamps and file sizes should utilize tabular figures to ensure alignment in lists.

## Layout & Spacing

This design system employs a **Fluid Grid** model centered on an 4px base unit, aligning with iOS standard behaviors. 

- **Side Margins:** A generous 20px margin is maintained on the horizontal axis to provide breathing room and prevent accidental edge-taps.
- **Vertical Rhythm:** Content blocks are separated by 16px or 24px units depending on information density.
- **Safe Areas:** Strict adherence to iOS safe areas for the Home Indicator and Status Bar is required.
- **Content Grouping:** Use 8px spacing for related metadata (e.g., a file name and its size) and 16px for unrelated list items.

## Elevation & Depth

Hierarchy is established through **Tonal Layers** and subtle **Glassmorphism**.

- **Level 0 (Base):** Deep black (#000000) for the main application background.
- **Level 1 (Cards/Lists):** Dark Slate (#1C1C1E) surfaces that sit flush but are distinguished by color contrast.
- **Level 2 (Modals/Overlays):** Use a semi-transparent blur effect (SystemThinMaterialDark) to maintain context of the underlying task.
- **Depth Markers:** No heavy drop shadows are used. Instead, depth is conveyed via 0.5pt inner borders (strokes) in a slightly lighter gray to define the edges of interactive containers.

## Shapes

The shape language is **Rounded**, following the "Squircle" aesthetic prevalent in high-end utility apps. 

- **Primary Containers:** 1rem (16px) corner radius for file cards and main action areas.
- **Buttons:** 0.5rem (8px) for standard buttons, though primary action buttons (Convert) may use a pill-shape (full rounding) to draw maximum attention.
- **Form Inputs:** 8px corner radius to maintain a structural, reliable feel.
- **Iconography:** Symbols should be contained within rounded-square enclosures or treated as "naked" SF Symbols for a clean look.

## Components

- **Primary Action Button:** The "Convert" button is the focal point. It uses a solid Primary Blue background with white text, using a subtle gradient or inner glow to suggest "high energy" and readiness.
- **File Cards:** Used to list videos ready for conversion. These include a thumbnail placeholder with 4px rounding, a clear title, and a "Mono-data" metadata row for file size/duration.
- **Progress Bars:** Thin, high-contrast tracks with a Primary Blue fill and a secondary glow effect during active conversion.
- **Format Chips:** Segmented controls or horizontal scroll chips for selecting output (MP3, WAV, AAC). Selected states use the Secondary Blue.
- **Status Indicators:** Small, circular pips next to files: Blue for "Queued," Green for "Completed," and Slate for "Draft."
- **Input Fields:** Minimalist design with a clear 1pt bottom border or a subtle dark inset background, using clear placeholder text in a muted gray.