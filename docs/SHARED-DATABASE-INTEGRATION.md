# Android shared database integration

The Android app will use the Mehran Solar Service REST API hosted by the WordPress site. It must not connect directly to MySQL and must not package database credentials.

API base (planned): `https://mehransolarservice.com/wp-json/mss/v1`

## App integration requirements
- Keep website content reading separate from authenticated business API calls.
- Add a typed API client with HTTPS-only base URL, bounded timeouts, JSON error handling, pagination, and safe token storage using Android Keystore-backed secure storage.
- Customer and staff sessions must be separate. Customer screens must never expose staff operations; staff screens must enforce server-side roles in addition to UI visibility.
- Do not store passwords in preferences or logs. Never log bearer tokens or personal customer data.
- Handle expired access tokens with refresh-token rotation; sign out safely if refresh fails.
- Customer booking, job tracking, quotation decisions and account profile must read/write server records, not local-only mock data.
- Staff dashboard, assignments, job updates, quotations, stock and reports must use staff endpoints.
- Offline mode may cache read-only views but must queue no financial or status writes until a server confirms them.

## Acceptance tests
1. Customer creates a booking in Android; same record appears in website/Manager.
2. Website creates a booking; Android and Manager show it.
3. Manager updates job status; Android customer timeline reflects it.
4. Android customer cannot read another customer's jobs/quotations.
5. Technician cannot access owner reports or unassigned jobs.
6. A quotation retains its original saved rates after price-list changes.
7. API unavailable/unauthorized responses never appear as false success in UI.

No production API is assumed available until server implementation is deployed and these tests pass.
