# Data boundary

What the app holds, where it lives, who can see it, and how a guardian removes it.
Stage 1 (today): **nothing leaves the tablet**. Every row marked "syncs" starts
only in a later stage, after the guardian turns sync on.

| Field | Where it lives | Who can see it | How the guardian removes it |
|---|---|---|---|
| Child name | Tablet only, in the browser's IndexedDB | The child, on that tablet | Settings -> switch child -> delete (trash icon); or import a backup without it |
| Age band (5 / 6-8 / 9-12) | Tablet only | The child | Same delete |
| Avatar choice | Tablet only | The child | Change it any time in the profile; delete removes it |
| Lesson progress, scores, attempts, streak | Tablet only today; syncs later if sync is on | Guardian (own children only), and the child on the tablet | Delete the child, which wipes the local record and the synced row |
| Language and sound settings | Tablet only | Nobody else | Toggle in settings; delete removes it |
| **Drawings** | Tablet only, always | The child | Delete the drawing in the drawing section, or delete the child |
| **Quran voice recordings** | Tablet only, always, unless the guardian explicitly turns on upload | The child and the guardian, on that device | Delete the recording, or delete the child |
| **Any raw audio** (speech practice, recordings) | Tablet only, always | Same as above | Same as above |
| Guardian sign-in (email or phone) | Supabase, later stage | Guardian only, never shown to the child | Delete the account, which deletes the children under it |
| Push subscription (device endpoint, language, timezone) | Supabase, later stage | Guardian; the push service needs it to deliver | Turning notifications off, or deleting the child |
| Notification log (sent at, type) | Supabase, later stage | Guardian | Deleted with the child; 30-day cap |

## Never collected, in any stage

Contacts, photos, location, microphone outside a recording the child starts,
device identifiers, advertising ids, analytics, browsing, anything from another app.
No ads, no chat, no purchases, no third-party trackers.

## Rules that hold in every stage

- **Notification text is generic on the lock screen**: "رحلة: وقت التعلّم" and
  nothing else. No child name, no lesson, no score, no streak.
- **The service_role key never ships in the app.** The PWA only ever holds the
  publishable key. The service key lives in the vault for schema and server work.
- **Deleting a child deletes everything**: local records immediately, synced rows
  and push subscriptions with it, backups within 30 days.
- **Export before delete**: the guardian can export the progress file first, and
  re-import it later. The export is a plain JSON file that never leaves their hands.
- **Access is guardian-scoped**: a signed-in guardian sees only the children they
  created. That is enforced in the database, not only in the app.

## Status

- Stage 1: every field above that is marked "tablet only" is implemented and
  verified; there are zero network calls in the app.
- Sync, guardian accounts and notifications are not built. They need the
  boundary above to stay true when they are.
