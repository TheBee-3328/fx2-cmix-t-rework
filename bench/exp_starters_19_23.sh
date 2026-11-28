# Sourced for EXP19–23 (post-18 backlog).
_start_common() {
  # $1=exp $2=branch $3=commitmsg; patch already applied by caller
  local exp=$1 branch=$2 msg=$3
  CURRENT_EXP=$exp; CURRENT_LABEL=$exp; CURRENT_BRANCH=$branch
  if alive_run || alive_cmix; then PHASE=slices; write_state; return 0; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  git add -u
  git commit -m "$msg" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then
    nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 \
      || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else
    ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED $exp" | tee -a bench/campaign.log
}
start_exp19() {
  CURRENT_EXP=exp19; CURRENT_LABEL=exp19; CURRENT_BRANCH=exp/sse-beyond-19
  if alive_run || alive_cmix; then PHASE=slices; write_state; return; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  python3 - <<'P' || return 1
from pathlib import Path
p=Path('src/mixer/sse.cpp'); t=p.read_text()
# from baseline (7648)/(2560) style used by EXP05 was -48/-40; beyond = -56/-44
t2=t
for a,b in [
 ('static const int M_x1W0 = (7648-48) * (1);','static const int M_x1W0 = (7648-56) * (1);'),
 ('static const int M_x2W0 = (2560-40) * (1);','static const int M_x2W0 = (2560-44) * (1);'),
 ('static const int M_x1W0 = 7648 * (1);','static const int M_x1W0 = (7648-56) * (1);'),
 ('static const int M_x2W0 = 2560 * (1);','static const int M_x2W0 = (2560-44) * (1);'),
]:
  if a in t2: t2=t2.replace(a,b,1)
if t2==t:
  if 'M_x1W0 = (7648-56)' in t: print('already')
  else: raise SystemExit('sse markers missing for exp19')
else: p.write_text(t2); print('SSE -56/-44')
P
  git add src/mixer/sse.cpp; git commit -m "EXP19: SSE -56/-44" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp19" | tee -a bench/campaign.log
}
start_exp20() {
  CURRENT_EXP=exp20; CURRENT_LABEL=exp20; CURRENT_BRANCH=exp/bracket-up-20
  if alive_run || alive_cmix; then PHASE=slices; write_state; return; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  python3 - <<'P' || return 1
from pathlib import Path
p=Path('src/predictor.cpp'); t=p.read_text()
old='bracket_model_.emplace(manager_.bit_context_, 200, 10, 100000, vocab_);'
new='bracket_model_.emplace(manager_.bit_context_, 210, 10, 100000, vocab_);'
if old in t: p.write_text(t.replace(old,new,1)); print('bracket 200→210')
elif new in t: print('already')
else: raise SystemExit('bracket missing')
P
  git add src/predictor.cpp; git commit -m "EXP20: bracket 200→210" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp20" | tee -a bench/campaign.log
}
start_exp21() {
  CURRENT_EXP=exp21; CURRENT_LABEL=exp21; CURRENT_BRANCH=exp/mx6-lr-21
  if alive_run || alive_cmix; then PHASE=slices; write_state; return; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  python3 - <<'P' || return 1
from pathlib import Path
p=Path('src/predictor.cpp'); t=p.read_text()
old='AddMixer(0, manager_.mx6, 0.005);'; new='AddMixer(0, manager_.mx6, 0.0049);'
if old in t: p.write_text(t.replace(old,new,1)); print('mx6 0.005→0.0049')
elif new in t: print('already')
else: raise SystemExit('mx6 missing')
P
  git add src/predictor.cpp; git commit -m "EXP21: mx6 LR 0.005→0.0049" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp21" | tee -a bench/campaign.log
}
start_exp22() {
  CURRENT_EXP=exp22; CURRENT_LABEL=exp22; CURRENT_BRANCH=exp/indirect-ind2-22
  if alive_run || alive_cmix; then PHASE=slices; write_state; return; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  python3 - <<'P' || return 1
from pathlib import Path
p=Path('src/predictor.cpp'); t=p.read_text()
old='''  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind1,  manager_.bit_context_, delta, manager_.shared_map_);
  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind2,  manager_.bit_context_, delta, manager_.shared_map_);
  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind3,  manager_.bit_context_, delta, manager_.shared_map_);
  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind5,  manager_.bit_context_, delta, manager_.shared_map_);'''
new='''  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind1,  manager_.bit_context_, delta, manager_.shared_map_);
  // EXP22: ind2 dropped
  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind3,  manager_.bit_context_, delta, manager_.shared_map_);
  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind5,  manager_.bit_context_, delta, manager_.shared_map_);'''
if 'EXP22: ind2 dropped' in t: print('already')
elif old not in t: raise SystemExit('ind2 block missing')
else: p.write_text(t.replace(old,new,1)); print('dropped ind2')
P
  git add src/predictor.cpp; git commit -m "EXP22: drop DoubleIndirect ind2" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp22" | tee -a bench/campaign.log
}
start_exp23() {
  CURRENT_EXP=exp23; CURRENT_LABEL=exp23; CURRENT_BRANCH=exp/ppmd-26-23
  if alive_run || alive_cmix; then PHASE=slices; write_state; return; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  python3 - <<'P' || return 1
from pathlib import Path
# PPMD order: find common patterns
cands=list(Path('src').rglob('*.cpp'))+list(Path('src').rglob('*.h'))
changed=False
for p in cands:
  t=p.read_text(errors='ignore')
  if 'PPMD' not in t and 'ppmd' not in t: continue
  t2=t
  for a,b in [('order = 25','order = 26'),('order(25)','order(26)'),(', 25, ',', 26, '),('(25)','(26)')]:
    if a in t2 and 'EXP23' not in t2:
      t2=t2.replace(a,b,1); changed=True; break
  if t2!=t:
    p.write_text(t2); print('patched',p); break
if not changed:
  # try predictor emplace
  p=Path('src/predictor.cpp'); t=p.read_text()
  if 'ppmd' in t.lower():
    import re
    t2,n=re.subn(r'(ppmd[^\n]{0,80}?)25', r'\g<1>26', t, count=1, flags=re.I)
    if n: p.write_text(t2); print('ppmd 25→26 via re'); changed=True
if not changed: raise SystemExit('ppmd 25 marker missing')
P
  git add -u; git commit -m "EXP23: PPMD order 25→26" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp23" | tee -a bench/campaign.log
}
