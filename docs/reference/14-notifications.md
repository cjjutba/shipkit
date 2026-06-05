# 14 — In-App Notifications

> Notification bell, channels (in-app / email / push), preferences, real-time delivery, mark-read.

**Pattern family:** Notifications

---

## Purpose

When users need to be informed of events (someone @mentioned them, assignment changed, deadline approaching), the notification system delivers across channels reliably.

---

## The Model

```typescript
type Notification = {
  id: string;
  recipientId: string;
  type: string;          // 'x.assigned' | 'comment.mention' | etc.
  payload: Record<string, unknown>;
  channels: ('in_app' | 'email' | 'push')[]; // where it was sent
  status: 'unread' | 'read' | 'archived';
  link?: string;         // where to navigate on click
  createdAt: Date;
  readAt?: Date;
};

type NotificationPreference = {
  userId: string;
  type: string;
  channels: { in_app: boolean; email: boolean; push: boolean };
};
```

---

## The Dispatch Pipeline

```
EVENT (e.g., "X assigned to user Y")
    ↓
Notification Service
    ├─ Look up preferences (user Y, type "x.assigned")
    ├─ For each enabled channel:
    │   ├─ in_app  → insert Notification row + emit WS event
    │   ├─ email   → enqueue email job (templated)
    │   └─ push    → enqueue push job (Expo / Web Push)
    └─ Aggregate dedup (within 5min window, don't re-send same type)
```

---

## Templates per Notification Type

Each notification type has:
- An in-app rendering (icon, title, summary, link)
- An email template (subject + body)
- A push template (title + body, deeplink)

```typescript
// notifications/templates/x.assigned.ts
export const xAssignedTemplate = {
  type: 'x.assigned',
  inApp: (payload: { xName: string; assignerName: string; xId: string }) => ({
    icon: 'UserPlus',
    title: `${payload.assignerName} assigned you "${payload.xName}"`,
    link: `/app/x/${payload.xId}`,
  }),
  email: (payload) => ({
    subject: `You've been assigned to ${payload.xName}`,
    react: <XAssignedEmail {...payload} />,
  }),
  push: (payload) => ({
    title: 'New assignment',
    body: payload.xName,
    data: { link: `/app/x/${payload.xId}` },
  }),
};
```

Centralize templates so changing copy means changing one file.

---

## The Notification Bell

```typescript
export function NotificationBell() {
  const { data: unread } = useUnreadCount();
  const [open, setOpen] = useState(false);

  return (
    <Popover open={open} onOpenChange={setOpen}>
      <PopoverTrigger asChild>
        <Button variant="ghost" size="icon" aria-label="Notifications">
          <Bell />
          {unread > 0 && <Badge>{unread > 99 ? '99+' : unread}</Badge>}
        </Button>
      </PopoverTrigger>
      <PopoverContent className="w-96 p-0">
        <NotificationList onClose={() => setOpen(false)} />
      </PopoverContent>
    </Popover>
  );
}
```

```typescript
export function NotificationList({ onClose }: Props) {
  const { data, fetchNextPage, hasNextPage } = useInfiniteNotifications();
  const markRead = useMarkRead();

  return (
    <div>
      <div className="p-3 border-b flex items-center justify-between">
        <h3>Notifications</h3>
        <Button variant="ghost" size="sm" onClick={() => markAllRead.mutate()}>Mark all read</Button>
      </div>
      <div className="max-h-96 overflow-y-auto">
        {data?.pages.flatMap(page => page.data).map(n => (
          <NotificationItem key={n.id} notification={n} onClick={() => {
            markRead.mutate(n.id);
            navigate(n.link!);
            onClose();
          }} />
        ))}
        {hasNextPage && <Button variant="ghost" onClick={() => fetchNextPage()}>Load more</Button>}
      </div>
    </div>
  );
}
```

---

## Real-Time Updates

When a new notification is created server-side, emit a WebSocket event:

```typescript
// Server, after creating notification
rt.emit({
  type: 'notification:created',
  entity: 'notification',
  payload: notification,
  recipientId: notification.recipientId,
}, { rooms: [`user:${notification.recipientId}`] });
```

```typescript
// Frontend handler
registerHandler('notification:created', (event) => {
  queryClient.invalidateQueries({ queryKey: ['notifications'] });
  queryClient.invalidateQueries({ queryKey: ['notifications', 'unread-count'] });

  // Optionally: toast for high-priority types
  if (HIGH_PRIORITY_TYPES.includes(event.payload.type)) {
    toast.info(event.payload.title);
  }
});
```

---

## Preferences UI

```typescript
// /app/settings/notifications
<table>
  <thead>
    <tr>
      <th>Type</th>
      <th>In-app</th>
      <th>Email</th>
      <th>Push</th>
    </tr>
  </thead>
  <tbody>
    {NOTIFICATION_TYPES.map(t => (
      <tr key={t.id}>
        <td><div className="font-medium">{t.label}</div><div className="text-sm text-gray-500">{t.description}</div></td>
        <td><Switch checked={prefs[t.id].in_app} onCheckedChange={(v) => updatePref(t.id, 'in_app', v)} /></td>
        <td><Switch checked={prefs[t.id].email} onCheckedChange={(v) => updatePref(t.id, 'email', v)} /></td>
        <td><Switch checked={prefs[t.id].push} onCheckedChange={(v) => updatePref(t.id, 'push', v)} /></td>
      </tr>
    ))}
  </tbody>
</table>
```

Default to sensible defaults (in-app always on; email for important; push opt-in).

---

## Aggregation / Throttling

If user gets 50 "@mentioned" notifications in a comment thread, don't send 50 emails. Aggregate:

```
"You were mentioned 12 times in [thread title] in the last 5 minutes."
```

Strategy:
- Insert all 50 in-app notifications (don't lose any)
- Email job checks: if N similar pending in last 5min, batch
- Send digest email instead of individual

---

## Email Templates

Use React Email (`@react-email/components`) for templating. Same JSX, rendered to HTML.

```typescript
import { Html, Body, Container, Heading, Button, Text } from '@react-email/components';

export function XAssignedEmail({ xName, assignerName, link }: Props) {
  return (
    <Html>
      <Body>
        <Container>
          <Heading>{assignerName} assigned you a task</Heading>
          <Text>"{xName}" is now in your queue.</Text>
          <Button href={link}>View task</Button>
        </Container>
      </Body>
    </Html>
  );
}
```

Render server-side, send via Resend / Postmark / SES.

---

## Push Notifications (mobile)

Use Expo Notifications (RN) or Web Push (browser):

```typescript
// Backend: send via Expo
import { Expo } from 'expo-server-sdk';
const expo = new Expo();

await expo.sendPushNotificationsAsync([{
  to: user.expoPushToken,
  title: 'New assignment',
  body: payload.xName,
  data: { link: payload.link },
}]);
```

Token management:
- Frontend registers token on login
- Backend stores per-device
- Send to all valid tokens; clear invalid (Expo returns receipts)

---

## Checklist

- [ ] Notification entity in DB (recipient, type, payload, status)
- [ ] Preferences entity (per user, per type, per channel)
- [ ] Templates centralized per type
- [ ] Bell shows unread count
- [ ] List paginated (infinite scroll)
- [ ] Mark read on click + "mark all read"
- [ ] Real-time updates via WebSocket
- [ ] Email channel templated with React Email
- [ ] Push channel (if mobile) with token management
- [ ] Aggregation/throttling for spammy types
- [ ] User can unsubscribe from email types (link in every email)
- [ ] Preferences UI in settings
- [ ] Defaults sensible (in-app on, email on for important, push opt-in)
- [ ] Archived state for old notifications
- [ ] Background job clears notifications >90 days

---

## Pitfalls

- **No preferences** → users overwhelmed, mark all as spam
- **No unsubscribe link in emails** → CAN-SPAM violation
- **No aggregation** → 50 emails for one thread
- **In-app and email always together** → user gets both, redundant
- **No real-time** → users refresh constantly to see new
- **Dead push tokens not cleaned up** → ever-growing send list, throttled
- **Notification creates side effects** → marking read shouldn't trigger anything beyond updating the row

---

## Last Updated

YYYY-MM-DD — by `<project>`
