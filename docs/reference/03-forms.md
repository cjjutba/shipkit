# 03 — Form Patterns

> Canonical form construction: validation, field components, error display, submission, dirty/submitting/disabled states.

**Pattern family:** Forms
**Stack assumption:** React Hook Form + Zod (or stack equivalent)

---

## Purpose

Every form in the app uses the same library, the same validation approach, the same field components, the same error UX. Users build muscle memory; agents follow one pattern.

---

## The Pattern (canonical)

### 1. The Schema is the Source of Truth

Zod schemas live in `features/<entity>/schemas.ts`. They serve BOTH client validation AND TypeScript types.

```typescript
// features/<entity>/schemas.ts
import { z } from 'zod';

export const createXSchema = z.object({
  name: z.string().trim().min(1, 'Name is required').max(120),
  email: z.string().email('Enter a valid email'),
  vatNumber: z.string().regex(/^BE\d{10}$/, 'Use format BE + 10 digits').optional(),
  status: z.enum(['DRAFT', 'ACTIVE']),
  startDate: z.coerce.date(),
  tags: z.array(z.string()).default([]),
});
export type CreateXInput = z.infer<typeof createXSchema>;
```

The same schema goes to the backend as a DTO (via shared types or zod-to-OpenAPI). Single source of truth.

### 2. Form Setup

```typescript
const form = useForm<CreateXInput>({
  resolver: zodResolver(createXSchema),
  defaultValues: {
    name: '',
    email: '',
    status: 'DRAFT',
    startDate: new Date(),
    tags: [],
  },
  mode: 'onBlur',      // validate on blur (less noisy than onChange)
  reValidateMode: 'onChange', // re-validate as user fixes
});
```

### 3. Field Components

Every form field uses a project-standard component that wraps the input + label + error in one. Never construct labels/errors manually.

```typescript
// Pattern (component varies per stack but shape is constant):
<TextField
  name="email"
  label={t('x.email', 'Email')}
  description={t('x.email.hint', 'We use this to send notifications')}
  control={form.control}
  required
  autoComplete="email"
/>

<CommonSelect
  name="status"
  label={t('x.status', 'Status')}
  control={form.control}
  options={[
    { value: 'DRAFT', label: t('x.status.draft', 'Draft') },
    { value: 'ACTIVE', label: t('x.status.active', 'Active') },
  ]}
/>
```

### 4. Submission

```typescript
async function onSubmit(values: CreateXInput) {
  // Mutation handles toast + cache; we just await + navigate
  const created = await mutateAsync(values);
  navigate(`/app/x/${created.id}`);
}

<form onSubmit={form.handleSubmit(onSubmit, onInvalid)}>
  …fields…
  <Button type="submit" disabled={form.formState.isSubmitting}>
    {form.formState.isSubmitting ? 'Saving…' : 'Save'}
  </Button>
</form>
```

### 5. Submission Failure Handler

```typescript
function onInvalid(errors: FieldErrors<CreateXInput>) {
  // Focus first error
  const first = Object.keys(errors)[0];
  if (first) form.setFocus(first as keyof CreateXInput);
  toast.error(t('common.fixErrors', 'Please fix the highlighted errors'));
}
```

---

## Why This Pattern

- **One library** (RHF) — fast, minimal re-renders, great TS inference
- **Zod-as-truth** — no duplication between validation and types
- **Field components** — consistent label/error/spacing; one place to change
- **`mode: 'onBlur'`** — less noisy than onChange; user finishes typing before seeing red
- **`reValidateMode: 'onChange'`** — once an error appears, it clears as soon as user fixes
- **Await + navigate** — predictable; no race conditions; no double-submits

---

## Field Type Decision Tree

| Data | Use |
|---|---|
| Short text | `<TextField type="text" />` |
| Long text | `<TextField type="textarea" rows={4} />` |
| Email | `<TextField type="email" autoComplete="email" />` |
| Phone | `<TextField type="tel" />` (locale-formatted via library) |
| Password | `<PasswordField />` (show/hide toggle, strength meter for signup) |
| Number | `<NumberField step="..." />` |
| Currency | `<CurrencyField currency="EUR" />` |
| Date | `<DatePicker />` (locale-aware; NEVER native input) |
| Date+time | `<DateTimePicker />` |
| Date range | `<DateRangePicker />` |
| Single choice <6 options | `<RadioGroup />` |
| Single choice ≥6 options | `<CommonSelect />` |
| Multiple choice | `<MultiSelect />` or `<CheckboxGroup />` |
| Boolean | `<Switch />` (preferred) or `<Checkbox />` |
| File upload | `<FileUpload />` (drag+drop, see `17-file-upload.md`) |
| Tags / chips | `<TagInput />` |
| Rich text | `<RichTextEditor />` (only when truly needed) |

---

## Server-Side Validation Errors

When server returns 422 with field errors:

```typescript
// In the mutation hook's onError:
onError: (error) => {
  if (error instanceof ApiValidationError) {
    error.fields.forEach(({ field, message }) => {
      form.setError(field as keyof CreateXInput, { type: 'server', message });
    });
    form.setFocus(error.fields[0].field as keyof CreateXInput);
    return;
  }
  toast.error(humanizeError(error));
}
```

The server is the ultimate validator. Client validation is for UX speed only.

---

## Dirty State / Unsaved Changes

For long forms (edit pages especially):

```typescript
const { formState: { isDirty } } = form;
useBeforeUnload(isDirty, t('common.unsavedWarning', 'You have unsaved changes'));
```

Or with React Router's `useBlocker` for in-app navigation.

---

## Checklist

- [ ] Zod schema in `features/<entity>/schemas.ts`
- [ ] Type inferred from schema, not manually written
- [ ] `useForm` with `zodResolver`
- [ ] Default values satisfy the schema
- [ ] `mode: 'onBlur'`, `reValidateMode: 'onChange'`
- [ ] Every field uses project's standard field component (no native inputs except where appropriate)
- [ ] Every field has a label (visible or aria-labelled)
- [ ] Required fields marked with `required` prop AND visual indicator
- [ ] Helper text for non-obvious fields
- [ ] Submit button shows pending state
- [ ] Cancel button next to Submit
- [ ] Form sections grouped in `CollapsibleSection` (per project convention)
- [ ] Long forms have unsaved-changes warning
- [ ] Server validation errors mapped to fields
- [ ] First error gets focus on submit failure
- [ ] No native `<select>` — use `CommonSelect`
- [ ] No native `<input type="date">` for locale-sensitive dates
- [ ] All strings via `t()` if i18n
- [ ] Submit handler awaits mutation, then navigates/closes
- [ ] Keyboard: `Enter` in any field submits; `Esc` cancels (in modals)
- [ ] No autofocus on page load (annoying for keyboard users); autofocus first field is OK

---

## Pitfalls

- **Default values out of sync with schema** → "field is required" on render. Defaults MUST satisfy schema.
- **Submitting non-awaited mutation** → button reset, user double-clicks, double-create. Always await.
- **Server errors not mapped to fields** → user sees generic toast, doesn't know which field. Map them.
- **Reset on submit failure** → loses user's input. NEVER reset on failure.
- **Hardcoded strings** → break i18n. Wrap.
- **Native `<select>`** → looks different on every OS, no styling, no keyboard parity. Always `CommonSelect`.
- **Showing errors on every keystroke from page load** → onChange mode is noisy. Use onBlur + reValidate.

---

## Related Patterns

- `01-create-page.md` — create flow uses this form pattern
- `04-mutations.md` — submit triggers mutations
- `05-error-handling.md` — server error → field mapping
- `10-accessibility.md` — labels, focus, announcements

---

## Last Updated

YYYY-MM-DD — by `<project>`
