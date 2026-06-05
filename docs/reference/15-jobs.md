# 15 — Background Jobs

> Queues, workers, retries, idempotency, scheduling, monitoring.

**Pattern family:** Background jobs

---

## Purpose

When work is too slow, too unreliable, or too periodic to live in a request/response cycle, move it to a background job. Done right, jobs are invisible and reliable.

---

## When to Use a Job

| Work | Job? |
|---|---|
| Send transactional email | Yes (always) |
| Generate PDF / large export | Yes |
| Webhook fan-out to >1 recipient | Yes |
| Image processing / video encoding | Yes |
| Sync to external API | Yes |
| Periodic cleanup / cron tasks | Yes (scheduler) |
| Reindex for search | Yes |
| Quick DB write (<100ms) | No, inline is fine |

---

## The Stack

**BullMQ + Redis** is the Shipkit default.

- Battle-tested, fast, simple API
- Built-in retries, scheduling, rate limiting, priority
- BullBoard UI for monitoring
- Works with NestJS (`@nestjs/bullmq`) and standalone

Alternatives: Inngest (managed, function-style), Trigger.dev (managed, type-safe), pg-boss (Postgres-only).

---

## Job Definition

```typescript
// jobs/x/send-x-summary.job.ts
export const sendXSummaryJob = {
  name: 'x.send-summary' as const,
  schema: z.object({
    xId: z.string().uuid(),
    recipientId: z.string().uuid(),
  }),
  // Default options for this job type
  options: {
    attempts: 3,
    backoff: { type: 'exponential', delay: 1000 },
    removeOnComplete: { count: 1000 },
    removeOnFail: { count: 5000 },
  },
};

export type SendXSummaryData = z.infer<typeof sendXSummaryJob.schema>;
```

## Job Producer (enqueue)

```typescript
// services/x.service.ts
async createDailyDigest(...) {
  // ...
  await this.queue.add(sendXSummaryJob.name, { xId, recipientId } satisfies SendXSummaryData);
}
```

## Job Consumer (worker)

```typescript
// workers/send-x-summary.worker.ts
@Processor(sendXSummaryJob.name)
export class SendXSummaryWorker extends WorkerHost {
  async process(job: Job<SendXSummaryData>) {
    const data = sendXSummaryJob.schema.parse(job.data); // re-validate
    const x = await db.x.findUnique({ where: { id: data.xId } });
    const user = await db.user.findUnique({ where: { id: data.recipientId } });
    if (!x || !user) throw new Error('Resource gone'); // permanent failure, won't retry

    await this.email.send({ to: user.email, template: xSummary(x) });
  }

  @OnWorkerEvent('failed')
  onFailed(job: Job, error: Error) {
    logger.error({ jobId: job.id, name: job.name, error }, 'Job failed');
    if (job.attemptsMade >= (job.opts.attempts ?? 1)) {
      Sentry.captureException(error, { extra: { job: job.toJSON() }});
    }
  }
}
```

---

## Idempotency (mandatory)

Every job MUST be safe to run multiple times. The same job will run twice eventually (retry, replay, manual rerun).

Strategies:
- Check before mutation: "is this email already sent?"
- Idempotency key in external API call
- Database constraint catches duplicates (unique index)

```typescript
async process(job: Job<SendInvoiceData>) {
  const sent = await db.emailLog.findUnique({ where: { jobId: job.id }});
  if (sent) return; // already done, skip

  await this.email.send({...});
  await db.emailLog.create({ data: { jobId: job.id, recipientId, sentAt: new Date() }});
}
```

---

## Retries & Backoff

```typescript
{
  attempts: 5,
  backoff: { type: 'exponential', delay: 1000 }, // 1s, 2s, 4s, 8s, 16s
}
```

Pick retry count based on what's failing:
- External API (might be temporarily down): 5+ retries
- Internal DB write: 3 retries
- Idempotent webhook send: 3 retries
- Non-idempotent: 1 attempt (don't retry; alert instead)

---

## Scheduled Jobs (cron)

```typescript
// Repeating job
await queue.add(
  'x.daily-cleanup',
  {},
  { repeat: { pattern: '0 2 * * *', tz: 'Europe/Brussels' } } // 2am daily, Belgian time
);
```

Schedule from a single bootstrap location (NOT inside controllers) — easy to audit.

---

## Job Priorities

```typescript
await queue.add('email', data, { priority: 1 }); // high
await queue.add('email', data, { priority: 10 }); // low
```

Use sparingly. Most jobs are equal priority.

---

## Rate Limiting

For jobs that hit external APIs:

```typescript
const worker = new Worker('external-api', processor, {
  limiter: { max: 10, duration: 1000 }, // 10/s
});
```

Stays within API rate limits without complex client-side logic.

---

## Monitoring

**BullBoard** — drop-in UI for inspecting queues:

```typescript
import { createBullBoard } from '@bull-board/api';
import { BullMQAdapter } from '@bull-board/api/bullMQAdapter';
import { ExpressAdapter } from '@bull-board/express';

const serverAdapter = new ExpressAdapter();
serverAdapter.setBasePath('/admin/queues');

createBullBoard({
  queues: queues.map(q => new BullMQAdapter(q)),
  serverAdapter,
});

app.use('/admin/queues', adminGuard, serverAdapter.getRouter());
```

Gates behind admin auth. Use it for: stuck jobs, failure rates, retry inspection.

**Sentry** — capture job failures (especially after final retry).

**Custom metrics** — emit to Prometheus / Datadog / your APM:
- jobs_processed_total{job}
- jobs_failed_total{job}
- job_duration_seconds{job}

---

## Job Naming

Convention: `<entity>.<action>` (lowercase, dot-separated)

```
x.send-summary
billing.charge-invoice
search.reindex-x
webhook.dispatch
```

Searchable, consistent.

---

## What NOT to Put in Jobs

- User-facing real-time responses (use server-action / API)
- Anything that needs to complete before responding to user
- Anything with strict ordering across users (use message queue patterns)

Jobs are eventual. If the user must see the result instantly, do it inline.

---

## Checklist

- [ ] BullMQ + Redis configured (or alternative chosen)
- [ ] One file per job (`name`, `schema`, `options`)
- [ ] Producer always uses the typed name
- [ ] Worker re-validates input with Zod
- [ ] Idempotency strategy per job (check-before, or unique constraint)
- [ ] Retries configured (count + backoff appropriate to job)
- [ ] Failed jobs logged + Sentry-captured after final retry
- [ ] Scheduled jobs in a single bootstrap location
- [ ] BullBoard mounted at `/admin/queues` (admin auth)
- [ ] Rate limiting for external-API jobs
- [ ] Job naming convention followed (`entity.action`)
- [ ] No user-facing critical-path work in jobs
- [ ] Removed completed jobs (`removeOnComplete`) to keep Redis small
- [ ] Workers run in separate process from API (separate scaling)
- [ ] Graceful shutdown (drain worker before terminating)
- [ ] Job timeout set (`jobs that don't finish in N min are failed`)

---

## Pitfalls

- **Non-idempotent jobs** → retries cause duplicates (double-charged, double-emailed). Always idempotent.
- **No retry limit** → poison-pill job retries forever, fills Redis.
- **`removeOnComplete: false`** → Redis fills with completed jobs, slows down.
- **Workers in same process as API** → can't scale workers separately; one OOMs, both die.
- **Schedule jobs from request handlers** → hard to audit, easy to duplicate.
- **No BullBoard or equivalent** → can't diagnose stuck queues.
- **Job that needs user context but no user passed** → fails. Pass IDs, look up inside job.
- **Long-running job blocks queue** → use concurrency or split into smaller jobs.

---

## Last Updated

YYYY-MM-DD — by `<project>`
