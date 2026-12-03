# Tavern Quest Board

A quest board for a fantasy tavern, implemented as a single Gno realm on
Gno.land. Patrons pin quests to the board with a test-GNOT reward escrowed
in the realm itself; adventurers take quests, and the patron releases the
escrow when the work is done. No keeper, no middleman — the realm holds
the coins and the rules.

Built for the **Gnome Tavern Hackathon** (DoraHacks × Gno.land, Onyx
testnet, deadline 18 Dec 2026 08:00 WIB). Solo entry.

## How it works

1. **Post a quest** — `PostQuest(title, details, durationBlocks)` with
   ugnot attached (`-send`). The attached amount becomes the escrowed
   reward. The quest is valid until `current block + durationBlocks`.
2. **Take a quest** — `AcceptQuest(id)`. First come, first served; the
   poster cannot take their own quest.
3. **Get paid** — the poster calls `CompleteQuest(id)` and the full
   escrow is transferred to the adventurer. The realm keeps a hall of
   fame: quests completed and ugnot earned per adventurer.
4. **No stuck coins** — a patron can `CancelQuest(id)` while a quest is
   still open (full refund), and anyone can call `ReclaimExpired(id)`
   after an unfinished quest's deadline to refund the poster.

The board renders in gnoweb with no custom frontend: open quests, quests
in progress, and the hall of fame. `Render("quest/<id>")` shows one quest
in full. User-supplied titles/details are sanitized before rendering.

### API

| Function | Who | What |
|---|---|---|
| `PostQuest(cur realm, title, details string, durationBlocks int64) string` | any user, with `-send <reward>ugnot` | Posts a quest, returns its ID |
| `AcceptQuest(cur realm, id uint64)` | any user except the poster | Takes an open quest |
| `CompleteQuest(cur realm, id uint64)` | the poster | Pays the escrow to the adventurer |
| `CancelQuest(cur realm, id uint64)` | the poster | Withdraws an open quest, refunds the escrow |
| `ReclaimExpired(cur realm, id uint64)` | anyone | Refunds the poster after the deadline |
| `QuestCount() int` / `TotalPaid() int64` / `GetQuest(id) string` | read-only | Board statistics and per-quest summary |
| `Render(path string) string` | gnoweb | The board UI |

Events emitted: `QuestPosted`, `QuestAccepted`, `QuestCompleted`,
`QuestCancelled`, `QuestExpired` (indexable via the tx indexer).

### Security notes

- The payment check in `PostQuest` follows the canonical Gno pattern:
  `cur.Previous().IsUserCall()` (direct EOA call only) paired with
  `unsafe.OriginSend()` for the amount. Either check alone is unsafe —
  an intermediate realm or a `maketx run` script can consume the
  send-envelope before it reaches the realm; together they guarantee
  the checked coins actually landed in the realm.
- Payouts use a `BankerTypeRealmSend` banker constructed from the live
  `cur` realm value, so only this realm can spend its escrow.
- Authorization for completion/cancellation is the immediate caller
  (`cur.Previous().Address()`), never `tx.origin`.
- Quest records are never handed out as pointers to other realms; the
  public read API returns strings.

## Layout

```
gnowork.toml             workspace file (makes the filetests resolve the
                         realm package locally)
tavernquests/
  tavernquests.gno       the realm
  gnomod.toml
  filetests/             16 filetests (own package, gno.land/r/nym-tavernquest777/main)
    z_*.gno              lifecycle, refunds, error cases, rendering
```

## Run the tests

Requires a Gno toolchain built from source (see "Status" below):

```bash
cd tavernquests
gno test .
```

The tests are **filetests**, not `_test.gno` unit tests, on purpose: the
realm's payment guard reads `cur.Previous()`, which an in-package test
can never set to a user call. The filetests call the realm from a
separate `main` package after switching to a user realm — the same
pattern the gno repo itself uses for realms with this guard. They cover:
posting validation (no reward, bad duration, empty title), the full
post → accept → complete lifecycle with real balance assertions, cancel +
refund, deadline expiry + reclaim, authorization failures (own-accept,
double-accept, completion by a non-poster, reclaim too early, second
reclaim), unknown-quest handling, board/quest rendering, and markdown
sanitization of user text. **All 16 pass.**

## Try it locally (gnodev)

```bash
gnodev ./tavernquests   # serves gnoweb on http://localhost:8888
```

## Deploy to Onyx testnet

Onyx gates realm deployment by namespace: the first path segment after
`r/` must be your registered username in `gno.land/r/sys/users`, claimed
through `gno.land/r/sys/namereg/v0` (names look like `nym-<letters><3 digits>`).

```bash
# 1. Create a testnet-only key and fund it at https://faucet.gno.land (ONYX-1)
gnokey add tavern-deployer

# 2. Claim your namespace (free on Onyx at the time of writing)
gnokey maketx call -pkgpath gno.land/r/sys/namereg/v0 -func Register \
  -args nym-<yourname>000 -chainid onyx-1 \
  -remote https://rpc.onyx.testnets.gno.land:443 tavern-deployer

# 3. Deploy under your namespace
gnokey maketx addpkg \
  -pkgpath "gno.land/r/nym-<yourname>000/tavernquests" \
  -pkgdir ./tavernquests \
  -gas-fee 10000000ugnot -gas-wanted 100000000 -broadcast \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 \
  tavern-deployer

# 4. Post the first quest
gnokey maketx call \
  -pkgpath "gno.land/r/nym-<yourname>000/tavernquests" \
  -func PostQuest \
  -args "Clear the cellar" -args "The tavern cellar is full of bugs. Squash them." -args 10080 \
  -send 5000000ugnot \
  -gas-fee 1000000ugnot -gas-wanted 20000000 -broadcast \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 \
  tavern-deployer
```

## Status (honest, 2026-12-04)

- ✅ Toolchain built from the official gnolang/gno source, pinned at
  commit `67e7dbf08dcf12ed9d3f38240377a5d76397530d` (Go 1.25.9).
- ✅ **All 16 filetests pass** (`gno test .` → ok).
- ✅ **Deployed to the Onyx testnet** at
  [`gno.land/r/nym-tavernquest777/tavernquests`](https://onyx.testnets.gno.land/r/nym-tavernquest777/tavernquests)
  — addpkg tx `s+53s2dhPIlla70EF7x8U7FRE63MsSFBYwH6ksEx+HU=`.
- ✅ **Full lifecycle executed on-chain:** quest #1 "Clear the cellar
  rats" posted with 5,000,000 ugnot escrowed, accepted by a second
  account (tx `smxGjiipNq8iPfyeVMLw9h3AO7P/naTDlAoOVxwT5wM=`) and
  completed (tx `/y6b4BjXj465wZVtEqyYJjSLqzK1e696SbDjaLML6jk=`);
  `TotalPaid()` reads 5,000,000 and the adventurer's balance increased
  by exactly the reward.
- ⏳ Demo video and DoraHacks submission are the remaining steps
  (deadline 18 Dec 2026 08:00 WIB).
- ⏸️ Deployment additionally needs a faucet claim from
  https://faucet.gno.land, whose web form presents an hCaptcha
  challenge — that claim likely needs a human in a browser even after
  the toolchain is built.

Nothing in this repository has touched mainnet; everything targets the
Onyx testnet (`onyx-1`) with testnet funds only.
