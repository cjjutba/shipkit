# 18 — Payments & Billing

> Stripe (or equivalent): subscriptions, one-time charges, webhooks, customer portal, invoices, taxes.

**Pattern family:** Billing

---

## Purpose

Billing is the highest-stakes module in any SaaS. Mistakes here cost money — yours OR the customer's. Treat with extra rigor.

**Default stack: Stripe.** It has the best docs, the best DX, the best edge case coverage. Don't roll your own.

---

## The Architecture

```
┌────────────────────────────────────────────────────────────┐
│ STRIPE                                                     │
│  ├─ Customer (one per User/Org)                            │
│  ├─ Subscription (the source of truth for plan + status)   │
│  ├─ Payment Methods                                        │
│  ├─ Invoices (auto-generated)                              │
│  └─ Webhooks → your backend                                │
└────────────────────────────────────────────────────────────┘
                          ↕
┌────────────────────────────────────────────────────────────┐
│ YOUR APP                                                   │
│  ├─ stripe_customer_id on Org (or User)                    │
│  ├─ subscription cache (status, plan, current_period_end)  │
│  ├─ feature flags derived from plan                        │
│  └─ webhook handlers (idempotent, signed)                  │
└────────────────────────────────────────────────────────────┘
```

**Stripe is the source of truth.** Your app caches what it needs for fast feature gating, but Stripe always wins on conflict.

---

## Subscription States You Must Handle

| State | What it means | Allow access? |
|---|---|---|
| `trialing` | In trial | Yes (with trial badge) |
| `active` | Paid, current | Yes |
| `past_due` | Payment failed, in retry | Yes, with warning + "update card" prompt |
| `unpaid` | Retries exhausted | No (read-only OR billing wall) |
| `canceled` | Self-canceled | Yes until `current_period_end`, then no |
| `incomplete` | First payment failed | No (let them retry) |
| `incomplete_expired` | First payment failed, expired | No |
| `paused` | Manually paused (rare) | No |

Map these states to in-app behavior consistently. ONE function answers "can this user use this feature".

```typescript
// lib/access.ts
export function hasFeatureAccess(org: Org, feature: Feature): boolean {
  const sub = org.subscriptionCache;
  if (!sub) return false;

  if (['active', 'trialing', 'past_due'].includes(sub.status)) {
    return planAllows(sub.plan, feature);
  }
  if (sub.status === 'canceled' && new Date(sub.currentPeriodEnd) > new Date()) {
    return planAllows(sub.plan, feature);
  }
  return false;
}
```

---

## Checkout Flow

```typescript
// POST /api/v1/billing/checkout
async createCheckout(@CurrentUser() user, @Body() { priceId }) {
  const org = await this.orgs.get(user.organizationId);

  let customerId = org.stripeCustomerId;
  if (!customerId) {
    const customer = await stripe.customers.create({
      email: user.email,
      metadata: { organizationId: org.id },
    });
    customerId = customer.id;
    await db.organization.update({ where: { id: org.id }, data: { stripeCustomerId: customerId } });
  }

  const session = await stripe.checkout.sessions.create({
    customer: customerId,
    mode: 'subscription',
    line_items: [{ price: priceId, quantity: 1 }],
    success_url: `${env.APP_URL}/app/settings/billing?status=success`,
    cancel_url: `${env.APP_URL}/app/settings/billing?status=cancel`,
    subscription_data: { trial_period_days: 14 },
    metadata: { organizationId: org.id },
  });

  return { url: session.url };
}
```

Frontend just opens `session.url`. NEVER handle card details yourself — that triggers PCI scope you don't want.

---

## Customer Portal (preferred over building your own UI)

Stripe Customer Portal handles: update card, change plan, cancel, see invoices.

```typescript
@Post('portal')
async portal(@CurrentUser() user) {
  const org = await this.orgs.get(user.organizationId);
  const session = await stripe.billingPortal.sessions.create({
    customer: org.stripeCustomerId!,
    return_url: `${env.APP_URL}/app/settings/billing`,
  });
  return { url: session.url };
}
```

Build your own only when Stripe Portal can't do what you need.

---

## Webhooks (the critical part)

Stripe sends events for everything. You MUST handle:

| Event | Action |
|---|---|
| `checkout.session.completed` | Confirm subscription, send welcome email |
| `customer.subscription.created` | Cache subscription |
| `customer.subscription.updated` | Update cache (status changes!) |
| `customer.subscription.deleted` | Mark canceled, expire access at period end |
| `invoice.payment_succeeded` | Cache, send receipt (Stripe sends one too) |
| `invoice.payment_failed` | Email user "update card", flag status |

```typescript
@Post('webhook')
@HttpCode(200)
async webhook(@Req() req: RawBodyRequest<Request>, @Headers('stripe-signature') sig: string) {
  let event: Stripe.Event;
  try {
    event = stripe.webhooks.constructEvent(req.rawBody, sig, env.STRIPE_WEBHOOK_SECRET);
  } catch (e) {
    throw new BadRequestException('Invalid signature');
  }

  // Idempotency check — Stripe might re-send
  const processed = await db.webhookEvent.findUnique({ where: { id: event.id }});
  if (processed) return { received: true };

  await db.webhookEvent.create({ data: { id: event.id, type: event.type }});

  switch (event.type) {
    case 'customer.subscription.created':
    case 'customer.subscription.updated':
      await this.syncSubscription(event.data.object as Stripe.Subscription);
      break;
    case 'customer.subscription.deleted':
      await this.cancelSubscription(event.data.object as Stripe.Subscription);
      break;
    case 'invoice.payment_failed':
      await this.notifyPaymentFailed(event.data.object as Stripe.Invoice);
      break;
    // ... other cases
  }
  return { received: true };
}
```

**Webhook rules:**
- ALWAYS verify signature
- ALWAYS idempotent (same event might arrive twice)
- ALWAYS return 200 quickly (do heavy work in a job if needed)
- ALWAYS log every event received
- NEVER trust the client about subscription status — only webhooks

---

## Feature Gating

In the UI, hide/disable features the user's plan doesn't include:

```typescript
const canAccess = useFeatureAccess('advanced-reports');
if (!canAccess) return <UpgradePrompt feature="advanced-reports" />;
```

In the API, enforce the same:

```typescript
@Get('advanced-reports')
@RequireFeature('advanced-reports')
async getReports() { ... }
```

The `@RequireFeature` guard checks `hasFeatureAccess(org, feature)`.

---

## Free Trials

Set `trial_period_days` on subscription creation. Stripe handles the timer.

Show trial countdown in UI (`subscription.trial_end`). At T-3 days, send reminder email.

---

## Proration & Plan Changes

Stripe handles proration. Don't compute prorations yourself.

User changes plan mid-cycle:
- Stripe creates a prorated invoice
- Webhook fires
- You update plan cache
- Customer sees immediate access change

---

## Failed Payments

Stripe auto-retries (configurable: usually 4 retries over 2-4 weeks).

Email user after each failure. After final retry: subscription goes `unpaid` → in-app: show billing-wall.

---

## Refunds

Generally: handle through Stripe Dashboard, not your app. Refund in Stripe → webhook → update cache.

If refunds are user-facing (rare): build a refund-request flow, but execute via Stripe.

---

## Tax (if applicable)

EU VAT, US sales tax, etc. — use Stripe Tax (paid feature, but handles compliance).

For EU B2B: collect VAT ID, validate via VIES, apply reverse charge.

---

## Invoices

Stripe auto-emails invoices. You can also:
- Show invoice list in your app (`stripe.invoices.list({ customer })`)
- Provide PDF download link from `invoice.invoice_pdf`

---

## Testing

Stripe has test mode + test cards. Set up:
- Test mode API keys for dev
- Webhook forwarding for local dev: `stripe listen --forward-to localhost:3000/api/v1/billing/webhook`
- Test card: `4242 4242 4242 4242` (always succeeds)
- Test failure: `4000 0000 0000 0341` (declines on charge)

Integration tests should use test mode, NOT mocks (test mode catches real Stripe behavior).

---

## Checklist

- [ ] Stripe customer created on first checkout
- [ ] `stripeCustomerId` stored on Org (or User)
- [ ] Checkout via Stripe Checkout (not custom form)
- [ ] Customer Portal used for self-service (don't rebuild)
- [ ] Webhook endpoint signature-verified
- [ ] Webhook handlers idempotent (using `event.id`)
- [ ] All 7 subscription states handled
- [ ] Feature gating: one `hasFeatureAccess()` function
- [ ] Frontend AND backend enforce feature gates
- [ ] Trial period configurable
- [ ] Trial-ending email at T-3 days
- [ ] Failed payment email
- [ ] Billing-wall UI when subscription unpaid
- [ ] Invoice list in user settings
- [ ] No card data ever touches your servers
- [ ] Test mode keys in dev, separate from prod
- [ ] Webhook forwarding configured for local dev
- [ ] Subscription cache refreshed on every webhook
- [ ] Plan changes propagate immediately
- [ ] Tax handling decided (Stripe Tax or manual)
- [ ] Backup: a daily reconciliation job that compares Stripe → DB

---

## Pitfalls

- **Trusting client about subscription** → user fakes "I'm on Pro". ALWAYS check server-side.
- **No webhook signature verification** → anyone can fake events, give themselves Pro.
- **Non-idempotent webhook** → Stripe retries on 500, side effects fire twice (double email, double provisioning).
- **Slow webhook (does heavy work inline)** → Stripe times out at 30s, marks failed, retries.
- **Building your own card form** → triggers full PCI compliance scope. Stripe Elements / Checkout = PCI scope minimization.
- **Hardcoding price IDs** → wrong env uses prod prices in dev. Use env vars.
- **No reconciliation** → cache drifts over time. Daily job that compares wins.
- **Forgetting `past_due`** → users in retry get cut off too early. Allow access with warning.
- **Tax not handled** → legal liability. Stripe Tax or manual + advice.

---

## Last Updated

YYYY-MM-DD — by `<project>`
