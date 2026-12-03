# SUBMIT PACK — Tavern Quest Board (Gnome Tavern Hackathon)

Status: DEPLOYED + lifecycle verified on Onyx (2026-12-04). Remaining: public repo push, demo video, DoraHacks submission.
Deadline: **Friday 18 December 2026, 01:00 UTC = 08:00 WIB**.

## Project name
Tavern Quest Board

## One-liner
A tavern quest board on Gno.land: post a quest with a test-GNOT reward escrowed in the realm, take a quest, get paid when the patron confirms the work — no keeper holds the coins.

## Short description (for the DoraHacks form)
Tavern Quest Board is a single Gno realm that runs a fantasy tavern's quest board on the Gno.land Onyx testnet. A patron posts a quest and attaches a ugnot reward, which stays escrowed in the realm itself. Any adventurer can accept the quest; when the patron confirms completion, the realm pays the escrow out in full and records the adventurer in an on-chain hall of fame (quests completed + ugnot earned). Open quests can be cancelled by the poster, and expired quests can be reclaimed by anyone, so funds are never stuck. The whole board renders natively in gnoweb — no custom frontend — and every step emits indexable events.

## Long description
See README.md ("How it works", API table, security notes). Highlights for judges:

- **Real escrow, push-payment done right.** Posting follows the canonical
  Gno inbound-payment pattern — `IsUserCall()` guard paired with the
  `OriginSend()` amount check — which is the only pattern that proves the
  checked coins actually reached the realm (the Gno docs call out the
  intermediate-realm and `maketx run` bypasses of the naive version).
- **Complete lifecycle, no stuck funds.** Post → accept → complete, plus
  cancel-while-open and reclaim-after-deadline paths; every terminal state
  settles the escrow exactly once.
- **Usable without a frontend.** A sanitized gnoweb `Render` shows open
  quests, quests in progress, per-quest pages, and a hall-of-fame
  leaderboard.
- **Tested.** 16 filetests cover validation, the happy path with real
  balance assertions, authorization failures, expiry/refund paths,
  rendering, and markdown sanitization — all passing. The suite uses
  filetests (a separate caller package) because the realm's payment
  guard reads `cur.Previous()`, which in-package unit tests cannot set
  to a user call; this is the pattern the gno repo itself uses for such
  realms.

## Links
- Public repo: <TO BE CREATED — push ~/workspace/gnome-hackathon/repo/>
- Deployed realm (Onyx testnet): gno.land/r/nym-tavernquest777/tavernquests
- Deployment link: https://onyx.testnets.gno.land/r/nym-tavernquest777/tavernquests
- Deployer: g1mumj747ygja6t5cx72mdduw6p2n4epg05gh2kg (namespace nym-tavernquest777, namereg tx AGBwHzcFlZOe24zzyq1ppm2cKwQoCl82DbnTKXNyNGo=)
- Deploy tx: s+53s2dhPIlla70EF7x8U7FRE63MsSFBYwH6ksEx+HU=
- On-chain lifecycle proof: quest #1 posted (5,000,000 ugnot escrow) → accepted tx smxGjiipNq8iPfyeVMLw9h3AO7P/naTDlAoOVxwT5wM= → completed tx /y6b4BjXj465wZVtEqyYJjSLqzK1e696SbDjaLML6jk=; TotalPaid = 5,000,000
- Demo video: <TO BE RECORDED — required by the hackathon rules>

## Submission requirements checklist (from the official page)
- [x] Live deployment on the Gno.land testnet + deployment link
- [ ] Public code repository
- [x] Genuine Gno component (a realm) — deployed
- [x] README explaining the project
- [ ] Demo video showing the project in action
- [x] Short description of the project (above)

## Open items before submission
1. Push the repo public (browser-create + connector push-files).
2. Record the demo video (gnoweb board + the on-chain lifecycle).
3. Submit on DoraHacks before 18 Dec 2026 08:00 WIB.
