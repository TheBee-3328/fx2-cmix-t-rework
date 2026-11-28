# Winner Orchestrator — fx2-cmix-t-rework

Operational directive for the continuous Hutter-prize slice campaign.
**Reconstructed 2026-11-26** after host migration (original file was absent from the tree).
Source of truth for accept/reject and harness behavior: `bench/campaign_loop.sh`, CSVs, and git.
Documentation may lag; repository + measurements win.

## 0. Goal

Improve compressed totals on frozen 1MB screening slices **and** holdouts vs current best,
with roundtrip OK and RSS ≤110% of original baseline. Do not idle.

**Current best (do not lose):** EXP05 — slices **1626996** / holdout **524882** (tag/commit on master).

## 1. Setup (do once, in this order; never re-pick slices)

1. **Baseline tagged** — git tag `BASELINE` on the locked baseline commit (do not move).
2. **Slice manifest frozen** — `bench/slices.json` + `bench/slices/*.bin` + `bench/holdout/*.bin` (seed `0xC0FFEE42`). Never edit.
3. **T measured** — wall time for full screening set (~1800s compress) recorded in LOG/CSV.
4. **Judge built** — `bench/run.sh` (+ `bench/build.sh`); records RT, bytes, RSS to CSV.
5. **Baseline profiled** — baseline rows in `bench/results.csv` / `holdout_results.csv` with `roundtrip_ok=1`.

Setup status: **DONE** (see LOG.md bootstrap / baseline locked; `.baseline_locked` present).

## 2. Loop

1. Pick highest-ranked open idea in `IDEAS.md` (or `bench/pending/` queue).
2. Branch from current best master; apply one minimal change; build; run screening slices.
3. If slices cannot beat best → reject early only after full slices logged; still prefer completing holdout when already started.
4. On finished slices+holdout: **verdict** — accept iff **both** totals strictly &lt; best, `ROUNDTRIP=OK` on both, RSS ≤110% baseline.
5. Accept → merge to master, update `.best_totals`, STATUS/LOG/DIAG/IDEAS; Discord if configured.
6. Reject → restore master; next idea. Never idle: refill IDEAS from measurements/code/literature if thin.

Harness: `bench/campaign_loop.sh` + `bench/parent_10h.sh`.

## 3. Validation (every result)

1. Roundtrip (`cmp`) — never report a score without **ROUNDTRIP=OK**.
2. Determinism — same binary/inputs → same totals.
3. Judge / CSV rows written.
4. Hold-out slices — **never accept on development slices alone**.

## 4. Hard never

- Lose the best checkpoint or **move** the `BASELINE` tag.
- Edit the judge, slice manifest, slices, or datasets.
- Accept on screening slices alone.
- Apply a RAM cap unless operator says this is a **10 GB ceiling** test (else label **UNVERIFIED FOR 10 GB**).
- Kill a legitimate in-flight experiment.

## 5. Accept gate (numbers)

| | Baseline | Best (EXP05) | RSS cap (110% baseline) |
|--|--:|--:|--:|
| Screening total | 1627084 | **1626996** | 6396566 KB |
| Holdout total | 524904 | **524882** | 6394194 KB |

## 6. Docs to keep current

After every verdict: `STATUS.md`, `LOG.md`, `DIAG.md`, `IDEAS.md`, `HANDOFF.md`.
Discord via `bench/.discord_webhook` if present.

## 7. Queue ownership

Pending scripts live under `bench/pending/`. Campaign `pick_next` advances exp01→exp11 then idle (refill IDEAS).

## 8. Stop and ask (only these)

Stop and ask the operator only if:

1. Best checkpoint / `BASELINE` tag would be destroyed or force-moved.
2. Slice manifest / judge / datasets must change to continue.
3. Hardware/OS cannot run the judge (build broken with no workaround; disk full; sustained OOM with no reclaim path).
4. Accept gate or scoring definition is ambiguous after measurement conflict.
5. Operator explicitly says stop.

Otherwise: write blockers to `HANDOFF.md` and take the next unblocked task.
