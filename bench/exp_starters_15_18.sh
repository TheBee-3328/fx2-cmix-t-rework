# Sourced by campaign_loop for EXP15–18.
start_exp15() {
  CURRENT_EXP=exp15; CURRENT_LABEL=exp15; CURRENT_BRANCH=exp/bracket-nudge-15
  if alive_run || alive_cmix; then PHASE=slices; write_state; return; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  python3 - <<'P' || return 1
from pathlib import Path
p=Path('src/predictor.cpp'); t=p.read_text()
old='bracket_model_.emplace(manager_.bit_context_, 200, 10, 100000, vocab_);'
new='bracket_model_.emplace(manager_.bit_context_, 190, 10, 100000, vocab_);'
if old in t: p.write_text(t.replace(old,new,1)); print('bracket 200→190')
elif new in t: print('already')
else: raise SystemExit('bracket marker missing')
P
  git add src/predictor.cpp; git commit -m "EXP15: bracket 200→190" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp15" | tee -a bench/campaign.log
}
start_exp16() {
  CURRENT_EXP=exp16; CURRENT_LABEL=exp16; CURRENT_BRANCH=exp/mx11-lr-16
  if alive_run || alive_cmix; then PHASE=slices; write_state; return; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  python3 - <<'P' || return 1
from pathlib import Path
p=Path('src/predictor.cpp'); t=p.read_text()
old='AddMixer(0, manager_.mx11, 0.005);'; new='AddMixer(0, manager_.mx11, 0.0049);'
if old in t: p.write_text(t.replace(old,new,1)); print('mx11 0.005→0.0049')
elif new in t: print('already')
else: raise SystemExit('mx11 missing')
P
  git add src/predictor.cpp; git commit -m "EXP16: mx11 LR 0.005→0.0049" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp16" | tee -a bench/campaign.log
}
start_exp17() {
  CURRENT_EXP=exp17; CURRENT_LABEL=exp17; CURRENT_BRANCH=exp/sse-mid-17
  if alive_run || alive_cmix; then PHASE=slices; write_state; return; fi
  git checkout master 2>/dev/null || true
  git checkout -B "$CURRENT_BRANCH" 2>/dev/null || git checkout "$CURRENT_BRANCH"
  python3 - <<'P' || return 1
from pathlib import Path
p=Path('src/mixer/sse.cpp'); t=p.read_text()
t2=t.replace('static const int M_x1W0 = (7648-48) * (1);','static const int M_x1W0 = (7648-36) * (1);')
t2=t2.replace('static const int M_x2W0 = (2560-40) * (1);','static const int M_x2W0 = (2560-30) * (1);')
if t2==t:
  if 'M_x1W0 = (7648-36)' in t: print('already')
  else: raise SystemExit('sse markers missing')
else: p.write_text(t2); print('SSE -36/-30')
P
  git add src/mixer/sse.cpp; git commit -m "EXP17: SSE -36/-30" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp17" | tee -a bench/campaign.log
}
start_exp18() {
  CURRENT_EXP=exp18; CURRENT_LABEL=exp18; CURRENT_BRANCH=exp/indirect-ind3-18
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
  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind2,  manager_.bit_context_, delta, manager_.shared_map_);
  // EXP18: ind3 dropped
  indirect_ns_models_.emplace_back(manager_.nonstationary_, manager_.ind5,  manager_.bit_context_, delta, manager_.shared_map_);'''
if 'EXP18: ind3 dropped' in t: print('already')
elif old not in t: raise SystemExit('ind3 block missing')
else: p.write_text(t.replace(old,new,1)); print('dropped ind3')
P
  git add src/predictor.cpp; git commit -m "EXP18: drop DoubleIndirect ind3" >/dev/null 2>&1 || true
  if command -v nix-shell >/dev/null; then nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true
  else ./bench/build.sh >>"bench/${CURRENT_LABEL}_build.log" 2>&1 || true; fi
  rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
  PHASE=slices; write_state
  nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label "$CURRENT_LABEL" >>"bench/${CURRENT_LABEL}_run.log" 2>&1 &
  echo "$(date -Iseconds) STARTED exp18" | tee -a bench/campaign.log
}
