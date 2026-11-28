# Diagnostics

## Machine / build

- Host resume 2026-11-26: Nix + clang ZEN2 (`bench/build.sh`), SEED=923, UPDATE_LIMIT=3000.
- Peak RSS baseline ~5.54 GB (5815060 KB screening). Label: **UNVERIFIED FOR 10 GB** (no RAM cap applied).
- T (screening): ~1800–1870 s compress for 10×1MB; holdout ~550–580 s.

## Frozen slices

- Manifest: `bench/slices.json` seed `0xC0FFEE42` / 3237998146.
- 10×1MB screening + 3×1MB holdout. **Do not regenerate.**

## What worked

- **EXP05** opposite SSE weight nudge: `M_x1W0 (7648−48)`, `M_x2W0 (2560−40)`.
  - Screening −88 B, holdout −22 B vs original baseline.
  - Further opposite (−72/−60, EXP08) **regressed** past best → landscape peaked near −48/−40.

## What failed (do not repeat blindly)

- Coarse mixer LR cuts (EXP01, EXP09) → both sets worse.
- PPMD mem −200 (EXP03) → noop on these slices.
- Dropping match `{13,2}` (EXP04/07) → holdout worse (or screening worse on SSE best).
- Same-direction SSE bump (EXP02) → screening −2, holdout flat → reject (need **both** strict).

## Profiling notes

- Indirect / match ablations are the remaining ANALYSIS #4 path with slice visibility.
- FXCM APM schedules need longer contexts than 1MB cold-start.

## Open measurement questions

1. Does full `AddDoubleIndirect` removal free bits or lose mid-file contexts? → EXP10.
2. Order-24 PPMD vs mem nudge: prior sensitivity? → EXP11.

## 2026-11-26 harness notes (resume host)

- Host PATH has no `python3`; `campaign_loop` `csv_val` silently returned empty → stuck on PHASE=slices after EXP10 CSV write.
- `pgrep -f '/cmix '` matched bwrap bind path `.../agent/cmix /tmp/...` → false `alive_cmix`.
- Fix: PATH via `bench/.localbin/python3`; pgrep pattern `fx2-cmix-t-rework/cmix `.

## EXP10 result
Full `AddDoubleIndirect` removal: screening +616 B, holdout +146 B vs EXP05 best.
Indirect channels still earn their keep on 1MB slices. Prefer partial ablations (ind5-only) next if order nudge fails.
