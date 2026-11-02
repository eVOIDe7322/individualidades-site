# Edge Functions

`admin-invite` is the controlled email/password invitation path for RQ-003. It validates the caller through Auth and the persisted System Admin RPC, authorizes the normalized email through the same admin RPC, sends the invitation with the server-only service key, and records a confirmed invitation operation. Failures return a generic message; provider details, account lookup results, tokens, and credentials never reach the browser.

`admin-list-access` serves the read-only RQ-023 access directory. It revalidates the caller with Auth and the persisted System Admin RPC, queries only allowlist-derived fields, and uses the server-only service key to match invitation/confirmation state for those allowlisted emails. It does not return Auth metadata or audit events, and its response is not cacheable. No user can list the directory through direct table access.

Allowlist mutation and Auth email delivery span two services and are not a distributed transaction. If delivery or its audit confirmation fails after allowlisting, an administrator must inspect the account and audit state before retrying. Supabase Auth rejects invitations for an existing confirmed account; this endpoint does not call public signup and does not deliberately create a second account.

Core operations must apply identity, current allowlist, membership, and revision checks. Server composition selects a system-specific validator using trusted Sheet/system version metadata. RPG modules cannot replace central authorization or import renderer/React code into Edge Functions.
