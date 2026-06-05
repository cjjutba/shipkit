# 10 — Accessibility (WCAG 2.1 AA Baseline)

> Keyboard nav, ARIA, focus, screen reader, contrast, motion. Bake in from gold-standard; never bolt on after.

**Pattern family:** Accessibility

---

## Purpose

The legal baseline (WCAG 2.1 AA) AND the right thing to do. Bonus: accessible apps are better apps for everyone — keyboard users, mobile users, slow networks, future-you.

---

## The Big Five (do these and you've handled 80%)

### 1. Keyboard Navigation

Every interactive element MUST be reachable and usable from keyboard only.

- `Tab` moves forward through focusable elements in DOM order
- `Shift+Tab` moves backward
- `Enter` activates buttons and links
- `Space` activates buttons and toggles checkboxes
- `Esc` closes modals/dropdowns
- Arrow keys for radio groups, menus, tab lists

```typescript
// Good: button is keyboard-accessible by default
<button onClick={onSubmit}>Submit</button>

// Bad: div is not
<div onClick={onSubmit}>Submit</div>

// If you MUST use a div (rarely):
<div
  role="button"
  tabIndex={0}
  onClick={onSubmit}
  onKeyDown={(e) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault();
      onSubmit();
    }
  }}
>Submit</div>
```

### 2. Labels for Every Input

Every form input has an associated label. Visible OR aria-labelled.

```typescript
// Good: explicit association
<label htmlFor="email">Email</label>
<input id="email" type="email" />

// Good: visually hidden label (search bar)
<label htmlFor="search" className="sr-only">Search</label>
<input id="search" type="search" placeholder="Search…" />

// Good: aria-label when no visible label
<button aria-label="Close dialog"><X /></button>

// Bad: placeholder as label
<input placeholder="Email" /> {/* placeholder disappears when typing */}
```

### 3. Focus Management

Focus must be visible. Focus must go where the user expects.

```css
/* Don't remove the outline without replacement! */
*:focus-visible {
  outline: 2px solid theme('colors.primary.500');
  outline-offset: 2px;
}
```

**Modal opens:** focus the first interactive element (or close button)
**Modal closes:** return focus to the trigger that opened it
**Form submission fails:** focus the first invalid field
**Navigating to new page:** focus moves to main heading (or top of content)

```typescript
// Modal focus trap (use a library; React Aria, Radix, etc. handle this)
import { Dialog } from '@radix-ui/react-dialog';
// Radix handles focus trap + restore automatically. USE IT.
```

### 4. Color Contrast

Text: ≥4.5:1 (small text) or ≥3:1 (large text 18pt+)
UI components (icons, borders): ≥3:1

Tools:
- Browser devtools have a contrast checker built in
- Test in actual lighting (sun glare reveals contrast issues)
- Don't rely on color alone (red error → also icon + text)

### 5. Screen Reader Friendly

- Use semantic HTML (`<button>`, `<nav>`, `<main>`, `<article>`, `<h1>`-`<h6>`)
- Heading hierarchy is meaningful (skim a page with just headings — make sense?)
- Live regions announce dynamic content
- Don't ARIA what semantic HTML gives you for free

```typescript
// Toast announcements
<div role="status" aria-live="polite">Saved</div>

// Error announcements (more urgent)
<div role="alert" aria-live="assertive">Failed to save</div>

// Loading announcement
<div role="status">
  <span className="sr-only">Loading users…</span>
  <Spinner />
</div>
```

---

## Component Patterns

### Buttons

```typescript
// Icon-only button MUST have aria-label
<button aria-label="Delete user"><Trash /></button>

// Button with both icon and text — icon is decorative
<button>
  <Trash aria-hidden="true" />
  <span>Delete</span>
</button>

// Loading button — announce the state
<button disabled aria-busy={isPending}>
  {isPending && <Spinner aria-hidden="true" />}
  {isPending ? 'Saving…' : 'Save'}
</button>
```

### Forms

```typescript
// Field with error
<div>
  <label htmlFor="email">Email</label>
  <input
    id="email"
    type="email"
    aria-invalid={!!error}
    aria-describedby={error ? 'email-error' : undefined}
  />
  {error && <p id="email-error" role="alert">{error}</p>}
</div>

// Required indicator: visual AND programmatic
<label htmlFor="name">Name <span aria-hidden="true">*</span></label>
<input id="name" required aria-required="true" />
```

### Modals / Dialogs

```typescript
// Use a library (Radix, React Aria) — DON'T roll your own
import * as Dialog from '@radix-ui/react-dialog';

<Dialog.Root>
  <Dialog.Trigger>Open</Dialog.Trigger>
  <Dialog.Portal>
    <Dialog.Overlay />
    <Dialog.Content>
      <Dialog.Title>Edit profile</Dialog.Title>
      <Dialog.Description>Update your information.</Dialog.Description>
      {/* content */}
      <Dialog.Close>Cancel</Dialog.Close>
    </Dialog.Content>
  </Dialog.Portal>
</Dialog.Root>
```

Radix handles: focus trap, focus restore, ESC to close, ARIA roles, click outside.

### Tables

```typescript
<table>
  <caption className="sr-only">Users in your organization</caption>
  <thead>
    <tr>
      <th scope="col">Name</th>
      <th scope="col">Email</th>
      <th scope="col">Role</th>
      <th scope="col"><span className="sr-only">Actions</span></th>
    </tr>
  </thead>
  <tbody>
    {users.map((u) => (
      <tr key={u.id}>
        <th scope="row">{u.name}</th>
        <td>{u.email}</td>
        <td>{u.role}</td>
        <td>
          <button aria-label={`Edit ${u.name}`}>Edit</button>
        </td>
      </tr>
    ))}
  </tbody>
</table>
```

### Navigation

```typescript
<nav aria-label="Main">
  <ul>
    <li><a href="/">Home</a></li>
    <li><a href="/x" aria-current={location.pathname === '/x' ? 'page' : undefined}>X</a></li>
  </ul>
</nav>
```

---

## Motion & Animation

```css
@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after {
    animation-duration: 0.01ms !important;
    transition-duration: 0.01ms !important;
  }
}
```

Respect users who've requested less motion. Vestibular issues are real.

For framer-motion / similar:
```typescript
const shouldReduceMotion = useReducedMotion();
const variants = shouldReduceMotion ? { initial: {}, animate: {} } : { initial: {opacity: 0}, animate: {opacity: 1} };
```

---

## Touch Targets

On mobile, every tappable element ≥44x44px (Apple HIG / WCAG 2.5.5). Use padding even if the icon is small.

```css
.icon-button {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 44px;
  min-height: 44px;
}
```

---

## Skip Links (for keyboard users)

```typescript
// First focusable element on the page
<a href="#main-content" className="sr-only focus:not-sr-only">Skip to content</a>
…
<main id="main-content">…</main>
```

---

## Testing Accessibility

### Automated (catches ~30% of issues)
- `axe-core` via `@axe-core/playwright` or `vitest-axe`
- Lighthouse a11y score (should be 100)

### Manual (catches the rest)
- **Keyboard test:** unplug mouse, navigate every flow
- **Screen reader:** VoiceOver (Mac) Cmd+F5; NVDA (Windows) free download
- **Color blindness sim:** browser devtools
- **High contrast mode:** Windows / OS settings
- **Zoom to 200%:** does layout still work?

---

## Checklist

- [ ] Every interactive element keyboard-accessible
- [ ] Focus visible (don't remove outline without replacement)
- [ ] Focus trapped in modals; restored on close
- [ ] Every input has an associated label
- [ ] Heading hierarchy correct (h1 once, no skipped levels)
- [ ] Color contrast ≥4.5:1 (text) ≥3:1 (UI)
- [ ] Information not conveyed by color alone
- [ ] Form errors associated with fields (`aria-describedby`)
- [ ] Loading/success/error states announced (`role="status"` / `"alert"`)
- [ ] Icon-only buttons have `aria-label`
- [ ] Touch targets ≥44x44px on mobile
- [ ] `prefers-reduced-motion` respected
- [ ] Skip link to main content
- [ ] Page titles unique and descriptive
- [ ] `lang` attribute on `<html>`
- [ ] Image alts: meaningful for content; empty `alt=""` for decorative
- [ ] No keyboard traps
- [ ] Lighthouse a11y score 100
- [ ] axe-core passing in CI
- [ ] Manual keyboard walkthrough completed per module
- [ ] Manual screen reader test for critical flows

---

## Pitfalls

- **`outline: none` without replacement** → keyboard users can't see focus.
- **div as button** → not focusable, no keyboard support.
- **Placeholder as label** → disappears when typing, low contrast.
- **`aria-hidden` on focusable elements** → screen reader skips, keyboard still lands. Don't.
- **Tab order via positive `tabindex`** → breaks natural order. Use `tabindex="0"` or `"-1"` only.
- **Modal without focus trap** → keyboard escapes to background.
- **Animations that can't be disabled** → vestibular issues triggered.
- **Color-only indicators** ("red means error") → invisible to colorblind users.
- **Touch targets <44px** → frustrating on mobile.
- **Lighthouse 100 = accessible** → false. Lighthouse catches some; manual testing catches the rest.

---

## Resources

- WCAG 2.1: https://www.w3.org/WAI/WCAG21/quickref/
- Radix UI (accessible primitives): https://www.radix-ui.com/
- React Aria (Adobe's a11y primitives): https://react-spectrum.adobe.com/react-aria/
- axe DevTools (browser extension): https://www.deque.com/axe/devtools/
- WebAIM contrast checker: https://webaim.org/resources/contrastchecker/

---

## Related Patterns

- `06-states.md` — state announcements
- `03-forms.md` — labels, errors, focus
- `05-error-handling.md` — error announcement

---

## Last Updated

YYYY-MM-DD — by `<project>`
