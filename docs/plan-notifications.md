# Notifications plan (not built yet)

Decided 2026-12-23 with the owner. Stage 1 ships no notifications; this is the
architecture the later stages build on, so nothing in stage 1 blocks it.

## Shape

Web Push (VAPID), sent from Supabase, never from the browser.

1. **Subscription** — the app asks the browser for a push subscription after a
   child finishes a lesson or a streak day, never on first paint. The endpoint
   plus its `p256dh` and `auth` keys go to Supabase.
2. **Table** `push_subscriptions` (one row per device and child):
   `id`, `child_id` (uuid), `endpoint` (text, unique), `p256dh`, `auth`,
   `locale` (ar/en), `timezone`, `enabled` (bool), `created_at`, `last_seen_at`.
   Index on `child_id` and on `enabled`. A row is deleted when the child is
   deleted, so no orphan data.
3. **Sender** — a Supabase Edge Function `send-reminder` (Deno) that reads the
   table, signs a VAPID request with the private key held in the function's
   secrets, and posts the payload. It prunes subscriptions that answer 404/410.
4. **Schedule** — `pg_cron` + `pg_net` call the function on a timer (daily
   nudge, weekly recap). This is what makes delivery work with the app closed.
5. **Service worker** — `web/sw.js` gains `push` and
   `notificationclick` handlers. Tap opens the app at the child's home screen
   or the station the reminder is about. Payloads stay tiny and carry no
   personal content.

## Honest limits (tell the owner, not the child)

- **Android Chrome**: works, including with the app closed.
- **iPad / iPhone**: only after the PWA is added to the home screen, iOS 16.4+.
  In Safari as a normal tab, no push at all.
- **Desktop Chrome/Edge**: works. Firefox: works.
- **Anything scheduled** (daily reminder, streak warning) needs the server; a
  closed tab cannot wake itself. Local-only reminders would need the app open.
- A notification is a nudge, not a lesson: no content that matters is delivered
  only by notification, because the app must stay fully usable offline.

## What it needs from the owner

1. **Supabase**: an access token that can deploy Edge Functions and run
   migrations (the current vault token is database read-only), or he deploys
   the function himself from the dashboard.
2. **VAPID keys**: one pair, generated once, private key stored as a Supabase
   function secret, public key in the client. I can generate them; he only has
   to paste the private key into Supabase.
3. **A decision**: which nudges, at what time, and whether they are per child.
   Default proposal: one gentle daily nudge at a parent-chosen time, one weekly
   progress recap, nothing else.

## Privacy

No ads, no tracking, no third-party push service beyond the browser's own push
endpoint. The subscription row holds a device endpoint and a language, nothing
about what the child did. Deleting a child removes their subscriptions.
