# IDEAS — winner campaign queue

## Done / rejected
- [x] EXP05 SSE −48/−40 → **BEST** (1626996 / 524882)
- [x] EXP06–14 rejected (see LOG.md)
- [x] EXP15 bracket 200→190 → reject
- [x] EXP16 mx11 LR → reject
- [x] EXP17 SSE −36/−30 → reject
- [x] EXP18 drop ind3 → reject
- [x] EXP19 SSE −56/−44 → reject
- [x] EXP20 bracket 210 → reject
- [x] EXP21 mx6 LR → reject
- [x] EXP22 drop ind2 → reject
- [x] EXP23 PPMD order nudge → reject (patch may have been no-op)

## Next (wire as EXP24+ before relaunch)
- [ ] EXP24: asymmetric SSE — only M_x1W0 −48→−52 (keep M_x2W0 at best −40)
- [ ] EXP25: asymmetric SSE — only M_x2W0 −40→−44 (keep M_x1W0 at best −48)
- [ ] EXP26: mx17 LR 0.005→0.0049 (unused; not mx6/9/11)
- [ ] EXP27: wordscxt LR 0.005→0.0049
- [ ] EXP28: mx14 LR 0.005→0.0049
- [ ] EXP29: tiny match-model / sparse knob (one change; read DIAG first)

## Notes
- Prefer orthogonal knobs; one change per exp from `master`/`BEST`.
- `mx8` is 0.001 on tree — do not search for `mx8, 0.005`.
- After host restore: see `HANDOFF.md`.
