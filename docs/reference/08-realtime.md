# 08 — Real-time Sync

> WebSocket / SSE patterns: event shape, dispatch, cross-client sync, optimistic reconciliation, own-action dedup, reconnection.

**Pattern family:** Real-time

---

## Purpose

When changes by one user must appear instantly for other users (or the same user on another device), real-time sync delivers it. Done right, it's invisible. Done wrong, it's a debugging nightmare.

**Skip this entire doc if your app doesn't need real-time.** Polling with TanStack Query refetch intervals covers 80% of "feels live" needs.

---

## When You Need Real-Time

| Use case | Real-time worth it? |
|---|---|
| Chat / comments | Yes |
| Multi-user editing (cursor sharing) | Yes (CRDT territory — separate concern) |
| Live dashboards | Often yes |
| Notification bell | Yes (or polling 30s) |
| Status updates that change frequently | Yes |
| Anything updating <1/minute | Polling is fine |
| Anything single-user | No |

---

## The Architecture

```
┌──────────────────────────────────────────────────────────┐
│  Backend                                                 │
│  ├─ Event dispatcher (after every mutation)              │
│  │    emits { type, entity, payload, opId } to rooms     │
│  │                                                       │
│  └─ Socket gateway (Socket.io / native ws)               │
│       - Auth on connect (JWT verification)               │
│       - Join rooms by user, org, resource                │
│       - Rate-limited                                     │
└──────────────────────────────────────────────────────────┘
                          ↓ ↑
┌──────────────────────────────────────────────────────────┐
│  Frontend                                                │
│  ├─ Connection manager                                   │
│  │    - Connect on app mount; reconnect with backoff     │
│  │    - Heartbeat (ping every 30s)                       │
│  │                                                       │
│  ├─ Event router                                         │
│  │    - Dispatch events by type to handlers              │
│  │    - Skip events with own opId (dedup)                │
│  │                                                       │
│  ├─ Handlers (per entity type)                           │
│  │    - Update TanStack Query cache (setQueryData)       │
│  │    - Show toast for cross-user actions                │
│  │                                                       │
│  └─ Offline queue (optional, for writes while offline)   │
└──────────────────────────────────────────────────────────┘
```

---

## The Event Shape (standardize)

EVERY real-time event has the same envelope:

```typescript
type RtEvent<T = unknown> = {
  type: string;          // e.g., 'x:created' | 'x:updated' | 'x:deleted'
  entity: string;        // e.g., 'x'
  payload: T;            // the resource (or its delta)
  opId: string;          // operation ID — for dedup
  actorId: string;       // user who caused it
  timestamp: string;     // ISO 8601
  organizationId: string;// tenant scope
};
```

Standardize at the gateway layer. Every event in your app conforms.

---

## Backend — Event Dispatch

After every mutation, dispatch:

```typescript
// services/xService.ts (backend)
async update(id: string, dto: UpdateXDto, user: AuthUser) {
  const updated = await db.x.update({ where: { id }, data: dto });

  await this.rt.emit({
    type: 'x:updated',
    entity: 'x',
    payload: updated,
    opId: user.opId, // came from X-Op-Id header set by frontend
    actorId: user.id,
    timestamp: new Date().toISOString(),
    organizationId: user.organizationId,
  }, {
    rooms: [`org:${user.organizationId}`, `x:${updated.id}`],
  });

  return updated;
}
```

Rooms strategy:
- `user:<userId>` — events just for this user (notifications)
- `org:<orgId>` — broad org events (anyone in this org sees)
- `<entity>:<id>` — targeted per-resource (only watchers see)

Subscribe sparingly; the more rooms, the more chatter.

---

## Frontend — Connection Manager

```typescript
// realtime/connection.ts
let socket: Socket | null = null;
let reconnectTimer: number | null = null;
let backoff = 1000;

export function connect(token: string) {
  socket = io(import.meta.env.VITE_WS_URL, {
    auth: { token },
    reconnection: true,
    reconnectionDelay: 1000,
    reconnectionDelayMax: 30000,
  });

  socket.on('connect', () => { backoff = 1000; });
  socket.on('disconnect', scheduleReconnect);
  socket.on('event', dispatchEvent);
}

function scheduleReconnect() {
  if (reconnectTimer) return;
  reconnectTimer = window.setTimeout(() => {
    reconnectTimer = null;
    backoff = Math.min(backoff * 2, 30_000);
    connect(authStore.getState().token!);
  }, backoff);
}

export function disconnect() {
  socket?.disconnect();
  socket = null;
}
```

Connect on app mount (after auth), disconnect on logout.

---

## Frontend — Event Router

```typescript
// realtime/router.ts
import { ownActionTracker } from './own-action-tracker';

const handlers = new Map<string, (event: RtEvent) => void>();

export function registerHandler(type: string, handler: (event: RtEvent) => void) {
  handlers.set(type, handler);
}

export function dispatchEvent(event: RtEvent) {
  // Own-action dedup
  if (ownActionTracker.has(event.opId)) {
    ownActionTracker.remove(event.opId);
    return;
  }

  const handler = handlers.get(event.type);
  if (!handler) {
    console.warn(`[rt] No handler for event type: ${event.type}`);
    return;
  }
  handler(event);
}
```

---

## Own-Action Tracker (the dedup magic)

When you mutate, you optimistically update. Then your mutation reaches the server, which broadcasts an event. Without dedup, your client receives its own event and "double-applies" the change.

```typescript
// realtime/own-action-tracker.ts
const ownOps = new Set<string>();

export const ownActionTracker = {
  add: (opId: string) => {
    ownOps.add(opId);
    // Auto-cleanup after 30s (in case event never arrives)
    setTimeout(() => ownOps.delete(opId), 30_000);
  },
  has: (opId: string) => ownOps.has(opId),
  remove: (opId: string) => ownOps.delete(opId),
};
```

In your mutation hook:

```typescript
mutationFn: async (input) => {
  const opId = nanoid();
  ownActionTracker.add(opId);
  return xService.update(input, { headers: { 'X-Op-Id': opId } });
}
```

The backend echoes `opId` in the event. Your router sees it, skips it. Other clients see the event normally.

---

## Frontend — Handler (per entity)

```typescript
// features/x/realtime.ts
import { registerHandler } from '@/realtime/router';
import { queryClient } from '@/lib/queryClient';
import { toast } from '@/lib/toast';

registerHandler('x:created', (event) => {
  queryClient.invalidateQueries({ queryKey: ['x', 'list'] });
});

registerHandler('x:updated', (event) => {
  const x = event.payload as X;
  queryClient.setQueryData(['x', 'detail', x.id], x);
  queryClient.setQueriesData<XListResponse>({ queryKey: ['x', 'list'] }, (old) => {
    if (!old) return old;
    return { ...old, data: old.data.map((i) => i.id === x.id ? x : i) };
  });

  if (event.actorId !== currentUserId()) {
    toast.info(`${event.actorName} updated ${x.name}`);
  }
});

registerHandler('x:deleted', (event) => {
  const { id } = event.payload as { id: string };
  queryClient.setQueriesData<XListResponse>({ queryKey: ['x', 'list'] }, (old) => {
    if (!old) return old;
    return { ...old, data: old.data.filter((i) => i.id !== id) };
  });
  queryClient.removeQueries({ queryKey: ['x', 'detail', id] });
});
```

---

## Offline Queue (advanced, optional)

For "works offline" apps:

```typescript
// realtime/offline-queue.ts
const queue: PendingOperation[] = JSON.parse(localStorage.getItem('rt:queue') ?? '[]');

export function enqueue(op: PendingOperation) {
  queue.push(op);
  persist();
}

window.addEventListener('online', flush);

async function flush() {
  while (queue.length) {
    const op = queue[0];
    try {
      await op.execute();
      queue.shift();
      persist();
    } catch (e) {
      if (isPermanent(e)) {
        toast.error(`Couldn't sync ${op.description}: ${humanizeError(e)}`);
        queue.shift();
      } else {
        break; // try again later
      }
    }
  }
}
```

Use for: comments, status changes, anything that's safe to apply locally and sync later. NOT for: anything with side effects (payments, emails).

---

## Checklist

- [ ] Event envelope standardized (`type`, `entity`, `payload`, `opId`, `actorId`, `timestamp`, `organizationId`)
- [ ] Backend: auth on connect (JWT verification)
- [ ] Backend: rooms used to scope events (no global broadcasts)
- [ ] Backend: rate limiting on events per connection
- [ ] Frontend: connect on app mount, disconnect on logout
- [ ] Frontend: exponential backoff reconnect
- [ ] Frontend: heartbeat (ping/pong every 30s)
- [ ] Frontend: own-action dedup via `opId`
- [ ] Frontend: per-entity handler registered
- [ ] Cache updated via `setQueryData` + invalidate (consistency)
- [ ] Cross-user actions show toast; own actions don't
- [ ] Offline → graceful degradation (toast banner; queue if offline-first)
- [ ] On reconnect → refetch any active queries (stale data may have arrived)
- [ ] All events have a tenant scope (no cross-org leakage)
- [ ] No event without an `opId` (mandatory for dedup)
- [ ] Connection state shown subtly in UI (small dot in corner)

---

## Pitfalls

- **No own-action dedup** → double-apply your own changes; lists glitch.
- **Broadcasting to too many** → wastes bandwidth; events get noisy. Scope rooms tightly.
- **No reconnect logic** → user goes offline once, never gets events again.
- **Trusting WebSocket as primary** → events can drop. Always invalidate-on-reconnect for active queries.
- **Showing toast for own actions** → "You updated X" spam.
- **No `opId` on mutations** → can't dedup; receive every event including your own.
- **Mutating cache imperatively (not via setQueryData)** → React doesn't re-render.
- **Permissive room joining** → users join rooms they shouldn't see. Validate room membership on join.

---

## Related Patterns

- `04-mutations.md` — `opId` is generated in the mutation hook
- `05-error-handling.md` — reconnect errors, dropped events

---

## Last Updated

YYYY-MM-DD — by `<project>`
