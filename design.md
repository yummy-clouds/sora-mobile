# Design System — Warm Neobrutalism

## 1. Design Philosophy

Build the application using **Warm Neobrutalism (Brutalist Pop)**.

The design should feel:
- Bold, modern, and developer-focused.
- Minimal but visually distinctive.
- Functional rather than unnecessarily decorative.
- Friendly and approachable, without looking childish.
- Inspired by the provided cloud-and-code logo.

### Core Design Principles

1. Strong visual hierarchy.
2. Thick, high-contrast borders.
3. Hard shadows with zero blur.
4. Warm neutral backgrounds.
5. Burnt-orange accents for important interactions.
6. Bold typography and clear spacing.
7. Responsive layouts across all screen sizes.
8. No horizontal overflow or broken layouts.
9. Consistent styling across every page and component.

**Important:** Do not blindly implement conventional neon neobrutalism. The logo's warm earthy palette is the primary brand identity. Neon colors should only be introduced if a specific functional requirement justifies them.

---

## 2. Brand Color Palette

Use the following color tokens consistently throughout the application.

### Primary Colors

| Token | Hex | Purpose |
|---|---|---|
| `--color-background` | `#FDF8E6` | Main application background |
| `--color-surface` | `#FFF9E8` | Cards, panels, modals |
| `--color-foreground` | `#321D12` | Primary text and borders |
| `--color-primary` | `#A35627` | Primary buttons and brand accents |
| `--color-primary-hover` | `#873F1D` | Hover states |
| `--color-secondary` | `#ECB580` | Secondary accents |
| `--color-accent` | `#DCA16D` | Highlights and decorative elements |

### Supporting Colors

| Token | Hex | Purpose |
|---|---|---|
| `--color-muted` | `#8A7769` | Secondary text |
| `--color-border` | `#321D12` | Strong component borders |
| `--color-soft` | `#F4E8CF` | Subtle backgrounds |
| `--color-white` | `#FFFFFF` | Contrast surfaces |
| `--color-success` | `#477A46` | Success indicators |
| `--color-danger` | `#B83B32` | Errors and destructive actions |
| `--color-warning` | `#C47B27` | Warning indicators |

### Optional Pop Accents

Use these sparingly, only where additional contrast is needed.

- Lime: `#C8F169`
- Electric Blue: `#4D9FFF`

Do not allow these colors to overpower the original warm brand identity.

### CSS Variables

```css
:root {
  --color-background: #FDF8E6;
  --color-surface: #FFF9E8;
  --color-foreground: #321D12;

  --color-primary: #A35627;
  --color-primary-hover: #873F1D;

  --color-secondary: #ECB580;
  --color-accent: #DCA16D;

  --color-muted: #8A7769;
  --color-border: #321D12;
  --color-soft: #F4E8CF;

  --color-white: #FFFFFF;
  --color-success: #477A46;
  --color-danger: #B83B32;
  --color-warning: #C47B27;

  --border-width: 2px;
  --border-radius: 12px;

  --shadow-brutal:
    5px 5px 0px var(--color-foreground);

  --shadow-brutal-sm:
    3px 3px 0px var(--color-foreground);

  --shadow-brutal-lg:
    7px 7px 0px var(--color-foreground);
}
```

---

## 3. Visual Styling

### Borders

- Use solid, dark espresso borders.
- Default border thickness: 2px.
- Important cards and containers can use 3px borders.
- Avoid thin, low-contrast borders.
- Maintain consistent border thickness across similar components.

Example:

```css
.card {
  background: var(--color-surface);
  border: 2px solid var(--color-border);
  border-radius: 12px;
  box-shadow: var(--shadow-brutal);
}
```

### Shadows

Use hard, offset shadows.

- No blur.
- No excessive transparency.
- No conventional soft Material UI shadows.
- Use consistent shadow direction.

Interactive elements can slightly move when hovered or pressed.

```css
.button {
  border: 2px solid var(--color-foreground);
  box-shadow: 4px 4px 0 var(--color-foreground);
  transition: transform 120ms ease,
              box-shadow 120ms ease;
}

.button:hover {
  transform: translate(2px, 2px);
  box-shadow: 2px 2px 0 var(--color-foreground);
}

.button:active {
  transform: translate(4px, 4px);
  box-shadow: none;
}
```

### Border Radius

Use moderate rounding rather than fully rounded interfaces.

- Cards: 12px.
- Buttons: 8px.
- Inputs: 8px.
- Badges: 6px.
- Modals: 14px.

Avoid making every element pill-shaped.

---

## 4. Typography

Typography should be bold, readable, and modern.

### Recommended Fonts

- Primary: Space Grotesk.
- Secondary: Inter.
- Monospace: JetBrains Mono.

Use Space Grotesk for headings and prominent labels.

Use Inter for body text, descriptions, and form content.

Use JetBrains Mono for code snippets, technical metadata, and developer-oriented elements.

### Typography Scale

| Element | Desktop | Mobile |
|---|---|---|
| H1 | 40–48px | 28–34px |
| H2 | 30–36px | 24–28px |
| H3 | 22–26px | 20–22px |
| Body | 16px | 14–16px |
| Small text | 13–14px | 12–13px |

Use font weights between 400 and 800.

Avoid excessively small text.

---

## 5. Component Design

### Buttons

Primary buttons:
- Burnt-orange background.
- Cream or white text.
- 2px dark border.
- Hard shadow.
- Bold typography.

Secondary buttons:
- Cream background.
- Dark text.
- Dark border and shadow.

Disabled buttons:
- Reduced contrast.
- No hover animation.
- Clearly communicate disabled state.

### Cards

Cards should:
- Have a cream or white background.
- Use a dark 2px border.
- Have a hard shadow.
- Maintain consistent padding.
- Use clear heading and content hierarchy.

Do not overcrowd cards with unnecessary information.

### Input Fields

- Cream or white background.
- 2px dark border.
- Dark text.
- Clear focus state.
- Proper label and error message spacing.

Focused inputs should use a visible accent outline or offset shadow.

### Navigation

- Keep navigation simple and recognizable.
- Use the same color palette.
- Clearly indicate the active navigation item.
- Ensure navigation remains usable on mobile.
- Use a mobile menu when the desktop navigation cannot fit.

### Modals and Dialogs

- Center within the visible viewport.
- Use a dark border and hard shadow.
- Limit width according to screen size.
- Allow internal scrolling when content is taller than the viewport.
- Never allow modal content to create page-level horizontal overflow.

---

## 6. Responsive Design — Critical Requirement

**The application MUST be fully responsive. Prevent horizontal overflow at all costs.**

The current application has width and height overflow issues. Fix these at the layout and component levels instead of hiding them with random CSS workarounds.

Every page must adapt automatically to the available viewport dimensions.

### Required Breakpoints

```css
/* Mobile */
@media (max-width: 480px) {}

/* Large mobile / small tablets */
@media (min-width: 481px) and (max-width: 767px) {}

/* Tablets */
@media (min-width: 768px) and (max-width: 1023px) {}

/* Desktop */
@media (min-width: 1024px) and (max-width: 1439px) {}

/* Large desktop */
@media (min-width: 1440px) {}
```

Use responsive CSS Grid, Flexbox, `minmax()`, `clamp()`, and relative units.

Do not rely on fixed pixel widths for primary page layouts.

### Global Overflow Prevention

Apply these foundational rules:

```css
*,
*::before,
*::after {
  box-sizing: border-box;
}

html {
  width: 100%;
  min-height: 100%;
  overflow-x: clip;
}

body {
  width: 100%;
  min-width: 0;
  min-height: 100vh;
  margin: 0;
  overflow-x: clip;
}

#root {
  width: 100%;
  min-width: 0;
  min-height: 100vh;
}

img,
video,
canvas,
svg {
  max-width: 100%;
}

input,
textarea,
select,
button {
  max-width: 100%;
  font: inherit;
}
```

Do not use `overflow-x: hidden` as the only solution to layout overflow. Identify and correct the actual element causing the problem.

### Width Management

- Never set primary containers to arbitrary fixed widths.
- Use `width: 100%` and `max-width` where appropriate.
- Use `min-width: 0` on flex and grid children.
- Use `minmax(0, 1fr)` for flexible grid columns.
- Ensure long strings, URLs, and code snippets wrap or scroll within their own containers.
- Avoid `width: 100vw` for ordinary page containers because it can include scrollbar width.
- Use `width: 100%` instead.

Example:

```css
.page-container {
  width: 100%;
  max-width: 1440px;
  margin-inline: auto;
  padding-inline: clamp(16px, 4vw, 48px);
}

.responsive-grid {
  display: grid;
  grid-template-columns:
    repeat(auto-fit, minmax(min(100%, 280px), 1fr));
  gap: 24px;
}

.flex-child {
  min-width: 0;
}
```

### Height Management

- Avoid fixed heights for content containers.
- Prefer `min-height` over `height`.
- Let content expand naturally.
- Use `min-height: 100dvh` for viewport-height application shells.
- For scrollable sections, explicitly define the available height and use `min-height: 0` on nested flex children.
- On mobile, account for changing browser viewport height.
- Ensure sticky headers and footers do not cover content.

Example:

```css
.app-layout {
  min-height: 100vh;
  min-height: 100dvh;
  display: flex;
  flex-direction: column;
}

.main-content {
  flex: 1;
  min-width: 0;
  min-height: 0;
}
```

### Responsive Behavior

**Mobile:**
- Single-column layouts where appropriate.
- No unnecessary sidebars.
- Collapse desktop navigation into a mobile menu.
- Reduce card padding.
- Stack buttons when necessary.
- Make tables horizontally scrollable inside their own wrapper.
- Prevent text and buttons from extending beyond the viewport.

**Tablet:**
- Use two-column layouts when sufficient space exists.
- Allow navigation to adapt.
- Keep cards and forms proportionate.

**Desktop:**
- Use multi-column layouts where useful.
- Maintain a readable maximum content width.
- Avoid excessively stretched content.
- Keep consistent spacing and visual hierarchy.

### Responsive Images and Media

- Images must maintain their aspect ratios.
- Use `object-fit: contain` for logos.
- Use `object-fit: cover` for photographic cards.
- Never allow images to force a container wider than the viewport.

---

## 7. Logo Usage

The supplied cloud-and-code logo is the primary brand asset.

Preserve:
- Its original cream background.
- Dark espresso cloud outline.
- Burnt-orange orbit.
- Code symbol.
- Original aspect ratio.

Do not distort, stretch, recolor, or unnecessarily decorate the logo.

Use `object-fit: contain`.

For dark backgrounds, use a suitable alternate logo asset only if one is provided.

---

## 8. Spacing System

Use a consistent spacing scale based on multiples of 4px.

| Token | Value |
|---|---|
| `space-1` | 4px |
| `space-2` | 8px |
| `space-3` | 12px |
| `space-4` | 16px |
| `space-5` | 20px |
| `space-6` | 24px |
| `space-8` | 32px |
| `space-10` | 40px |
| `space-12` | 48px |
| `space-16` | 64px |

Use consistent spacing between sections, cards, buttons, and form elements.

---

## 9. Interaction and Animation

Keep interactions fast and purposeful.

- Use subtle hover transitions.
- Use small translations for brutalist button interactions.
- Avoid excessive animation.
- Avoid unnecessary parallax.
- Use clear loading, success, and error states.
- Maintain keyboard accessibility.

Respect `prefers-reduced-motion`.

```css
@media (prefers-reduced-motion: reduce) {
  *,
  *::before,
  *::after {
    scroll-behavior: auto !important;
    animation-duration: 0.01ms !important;
    transition-duration: 0.01ms !important;
  }
}
```

---

## 10. Accessibility

- Maintain sufficient text/background contrast.
- Use semantic HTML.
- Provide labels for inputs.
- Include visible keyboard focus indicators.
- Do not communicate errors through color alone.
- Ensure buttons and links have meaningful labels.
- Make interactive elements usable with a keyboard.
- Provide appropriate alternative text for images.

---

## 11. Development Rules for the AI Agent

Before modifying or creating UI components, inspect the existing project structure and identify its current styling approach.

Follow these rules:

1. Use the existing framework and architecture.
2. Do not unnecessarily replace working components.
3. Reuse existing components wherever possible.
4. Centralize colors, spacing, borders, and shadows.
5. Avoid duplicated CSS.
6. Do not introduce unnecessary UI libraries.
7. Maintain existing application functionality.
8. Apply this design system consistently across all pages.
9. Do not introduce arbitrary fixed widths or heights.
10. Do not use inline styles as a substitute for a consistent design system.
11. Keep desktop and mobile layouts equally usable.
12. Test all major components at different viewport sizes.

### Mandatory Overflow Testing

After implementing changes, verify the application at these viewport sizes:

| Device | Width | Height |
|---|---:|---:|
| Small mobile | 320px | 640px |
| Standard mobile | 375px | 812px |
| Large mobile | 430px | 932px |
| Tablet | 768px | 1024px |
| Laptop | 1366px | 768px |
| Desktop | 1440px | 900px |
| Large desktop | 1920px | 1080px |

Check for:

- Horizontal scrolling.
- Content extending beyond viewport boundaries.
- Cards wider than their parent containers.
- Broken grid and flex layouts.
- Text overflowing buttons and cards.
- Images exceeding their containers.
- Modals extending outside the viewport.
- Navigation elements overlapping.
- Footer and header positioning issues.
- Nested scroll containers behaving incorrectly.

Use this browser-side check during development:

```js
const hasHorizontalOverflow =
  document.documentElement.scrollWidth >
  document.documentElement.clientWidth;

console.log(
  "Horizontal overflow:",
  hasHorizontalOverflow
);
```

To identify the elements responsible:

```js
const overflowingElements = [
  ...document.querySelectorAll("*")
].filter((element) => {
  const rect = element.getBoundingClientRect();

  return (
    rect.right > window.innerWidth + 1 ||
    rect.left < -1
  );
});

console.log("Overflowing elements:", overflowingElements);
```

Fix the root cause rather than merely concealing the overflow.

---

## 12. Final Design Direction

The final application should communicate:

**Cloud Engineering × Developer Culture × Warm Neobrutalism**

The design should feel like a modern developer product with a distinctive identity.

Prioritize:
- Cream backgrounds.
- Espresso typography and outlines.
- Burnt-orange primary interactions.
- Peach secondary highlights.
- Thick borders.
- Hard shadows.
- Strong typography.
- Clean spacing.
- Fully responsive layouts.

The logo and application must feel like parts of the same product.

**Most Important Acceptance Criteria:**

1. Every page follows the same visual identity.
2. No horizontal overflow at any supported viewport.
3. No accidental fixed-width or fixed-height layout breakage.
4. Components resize naturally according to available screen space.
5. All existing functionality remains intact.
6. The application remains usable on mobile, tablet, laptop, and desktop.

Do not consider the design implementation complete until both visual consistency and responsive behavior have been verified.