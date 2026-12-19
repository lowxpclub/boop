# BOOP-SPIKE-0001: Shared lowxp.club account and NGO separation

**Status:** Proposed. Not approved to build. Nothing in the app or backend
changes until the user asks.

## Context

The user wants one lowxp.club account across every studio app. People choose
a username at sign-up and can link Google, Apple or email sign-in. The user
noted:

> "for boop, since it will be a non profit/ngo thing things might need to be
> a bit different."

The workspace proposal, options and open decisions live in workspace
`docs/SHARED-ACCOUNTS.md` (`../../../../docs/SHARED-ACCOUNTS.md` from this
file, when the workspace is present).

## How this affects boop.

- [BOOP-FEAT-0003](BOOP-FEAT-0003-phase-2-backend-auth.md) built Supabase Auth
  and a boop.-only `profiles` table with a unique `handle`. These haven't been
  deployed. A shared account would likely move the username and sign-in into
  a shared identity layer, keeping boop.'s animal, scan, SOS and verification
  data with boop.
- boop. holds location and safety data. Its
  [location privacy rules](../research/location-privacy.md) must still hold
  under any shared design. Those rules exist only in locally tested,
  undeployed migrations; the 72-hour cleanup job is not yet a verified
  end-to-end deletion guarantee, and does not cover backups, logs, photos or
  their metadata. Other apps, their admins and their bugs must not be
  able to reach boop.'s data.
- If an NGO runs boop., it may need to control its own data and project. One
  option: sign in with the shared account while boop.'s data lives in a
  separate project or database. A schema inside a shared database is not that
  separation.

## Third-party suggestions (not requirements)

Another agent proposed specifics for boop.:
- a public photo bucket;
- broad database grants;
- 150 m fuzzing and an hourly 72-hour purge;
- 500 m animal matching;
- QR/NFC tags and collar recommendations;
- particular NGO payment, account and IP arrangements.

These are not the user's decisions. The bucket and grants conflict with
boop.'s current least-privilege design. Its SQL must not be deployed. Product
ideas stay gated by
[BOOP-EPIC-0001](../epics/BOOP-EPIC-0001-later-phases.md).

## Open questions

- Is boop. run by an NGO? If so, who owns its data, project, app-store
  listing and brand? No NGO is assumed to exist yet.
- Should boop. use shared identity with separate data, or a shared database?
- Should boop.'s current `handle` rules become the studio username rules?
- Do guests stay, and how do they upgrade to a full account?
- How do donations or payments, IP and licensing, and data controller roles
  work? These need a written agreement and India-qualified legal and CA
  (chartered accountant) advice.
- What do the DPDP Rules, 2025 require, and when, given their phased
  timeline?

## Remaining work

- Decide ownership and architecture first, then a short design with a threat
  model.
- boop. is not in production (user, 2026-12-19), so production
  compatibility doesn't constrain the design: BOOP-FEAT-0003's auth and
  `profiles` design can still be reworked or replaced. Before changing it,
  check for tester accounts, any hosted or test backend, and local or test
  data, and update the migrations, tests and code that rely on it. This does
  not approve changing or deleting anything now.
- Deploying BOOP-FEAT-0003 as-is would create the first boop.-only user base,
  which would then need migrating. Settle the shared design before creating
  the hosted project.
