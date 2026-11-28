# HANDOFF — fx2-cmix-t-rework winner campaign

**Why:** host reinstall. Resume from GitHub on a new machine.
**Repo:** https://github.com/TheBee-3328/fx2-cmix-t-rework  
**Rules:** `WINNER_ORCHESTRATOR.md` — never lose BEST, never move BASELINE, no accept without RT+holdout, never edit judge/slices/holdout.

---

## Best vs baseline (authoritative)

| | slices (bytes) | holdout (bytes) | ref |
|---|---:|---:|---|
| **BASELINE** | **1,627,084** | **524,904** | tag `BASELINE` = `05691a953d76f91acdb46d066cd97d1962b893c0` |
| **BEST (EXP05 SSE −48/−40)** | **1,626,996** | **524,882** | tag `BEST` = `d4d43f8952a9245d2956d04d16d78e6d45d60348` |
| **Δ** | **−88** | **−22** | RT=OK; RSS ≤110% of 5815060 / 5812904 KB |

`bench/.best_totals`:
```
BEST_S=1626996
BEST_H=524882
```

**Accept:** both totals **strictly &lt;** best, `roundtrip_ok=1` slices+holdout, RSS OK. Screening alone never enough.

---

## Status at freeze (2026-11-28)

- Campaign **idle** after **EXP23 reject**. Queue empty — refill `IDEAS.md` before relaunch.
- **Accepted:** only **EXP05**. **Rejected:** EXP01–04 (pre), EXP06–23 (post).
- CSVs: `bench/results.csv`, `bench/holdout_results.csv`. Verdicts: `bench/.expNN_verdict`. Log: `LOG.md`.

### Post-best rejects (vs BEST)

| exp | idea | slices | Δs | holdout | Δh |
|-----|------|------:|---:|------:|---:|
| 15 | bracket 200→190 | 1627085 | +89 | 524905 | +23 |
| 16 | mx11 LR →0.0049 | 1627089 | +93 | 524907 | +25 |
| 17 | SSE −36/−30 | 1627084 | +88 | 524904 | +22 |
| 18 | drop ind3 | 1627193 | +197 | 524929 | +47 |
| 19 | SSE −56/−44 | 1627084 | +88 | 524905 | +23 |
| 20 | bracket 200→210 | 1627085 | +89 | 524906 | +24 |
| 21 | mx6 LR →0.0049 | 1627086 | +90 | 524905 | +23 |
| 22 | drop ind2 | 1627086 | +90 | 524905 | +23 |
| 23 | PPMD order nudge | 1627086 | +90 | 524905 | +23 |

EXP23 tip may equal `master` (auto-patch weak) — verify future patches with `git diff master` after start.

---

## Resume on new machine

### 1. Clone + verify tags
```bash
git clone https://github.com/TheBee-3328/fx2-cmix-t-rework
cd fx2-cmix-t-rework
git fetch --tags origin
git checkout master
git rev-parse BEST BASELINE
# expect BEST=d4d43f89…  BASELINE=05691a95…
```

### 2. Secrets (NOT in git)
- `bench/.discord_webhook` is **in the repo** (forced add for reinstall). After clone it should already be present; chmod 600. (Ends in `6470`, not Prometheus `5132`.)
- Optional restore `bench/.best_totals` (content above).

### 3. Toolchain
```bash
# nix preferred
nix-shell -p clang llvm gnumake upx python3 time
export TMPDIR=/tmp
export PATH="$PWD/bench/.localbin:$PATH"   # optional wrappers
./bench/build.sh
# binary ./cmix — always pass: --transformer models/6m-q4-fp32.tfwc2
```

### 4. Required data (in tree if push included them; else restore backup)
- `bench/slices/s00.bin`…`s09.bin` (10×1MB)
- `bench/holdout/h00.bin`…`h02.bin` (3×1MB)
- `models/6m-q4-fp32.tfwc2`
- `dictionary/english.dic`
- **Do not edit** judge, slice, or holdout bytes.

### 5. RAM
Peak ~5.8 GB. If you cannot run the 10GB-class path, mark **UNVERIFIED FOR 10 GB**.

### 6. Restart orchestrator (after wiring EXP24+)
```bash
export PATH="$PWD/bench/.localbin:$PATH" TMPDIR=/tmp
export DISCORD_WEBHOOK="$(cat bench/.discord_webhook)"
# extend pick_next + starters first (see below)
nohup bash bench/parent_10h.sh >>bench/parent.stdout 2>&1 &
nohup bash bench/campaign_loop.sh >>bench/campaign.stdout 2>&1 &
```

`campaign_loop.sh` sources:
- `bench/exp_starters_15_18.sh`
- `bench/exp_starters_19_23.sh`

**Before leaving idle:** add `exp23) start_exp24 ;;` … and new starter fns.  
**Footgun:** `mx8` LR on master is **0.001**, not 0.005. Nudge unused 0.005 mixers (`mx14`–`mx17`, `wordscxt`); skip already-tried mx9/mx11/mx6.

`alive_cmix` must match `fx2-cmix-t-rework/cmix ` (path + trailing space).

---

## Next ideas (queue was empty)

1. Asymmetric SSE (only `M_x1W0` or only `M_x2W0`) from BEST.
2. Unused mixer LR 0.005→0.0049 (`mx14`/`mx15`/`mx16`/`mx17`/`wordscxt`).
3. Smaller structural match/sparse/bracket change than ±10.
4. Re-read `DIAG.md` before another blind ablation.
5. One knob at a time from `master`/`BEST`.

Update `IDEAS.md` before launch.

---

## Hard rules

- Never delete/move `BASELINE`; only fast-forward `BEST` on true accept.
- Never report without roundtrip OK.
- Never edit judge/slices/holdout.
- Never accept on slices alone.
- Discord → correct gitignored webhook only.

---

## Key paths

| path | role |
|------|------|
| `WINNER_ORCHESTRATOR.md` | forever rules |
| `STATUS.md` / `LOG.md` / `IDEAS.md` / `DIAG.md` | status / log / queue / diag |
| `bench/campaign_loop.sh` | forever orchestrator |
| `bench/parent_10h.sh` | Discord progress |
| `bench/run.sh` | slice/holdout harness |
| `bench/results.csv`, `holdout_results.csv` | scores |
| `bench/exp_starters_*.sh` | EXP15+ starters |

**Not in git:** `bench/.discord_webhook`, `.campaign_state`, locks, `bench/work/`, `holdout_work/`.
