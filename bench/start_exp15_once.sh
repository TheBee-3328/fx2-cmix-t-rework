#!/usr/bin/env bash
set -uo pipefail
export LC_ALL=C
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
export PATH="$ROOT/bench/.localbin:$PATH" TMPDIR=/tmp
export DISCORD_WEBHOOK="$(cat bench/.discord_webhook 2>/dev/null||true)"
export GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME:-Michael Chobot}"
export GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL:-thebee3328@gmail.com}"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
rm -f bench/.campaign.lock
git checkout master
git checkout -B exp/bracket-nudge-15
# Bracket model: limit 200→190 (small capacity nudge)
python3 - <<'PY'
from pathlib import Path
p=Path('src/predictor.cpp')
t=p.read_text()
old='bracket_model_.emplace(manager_.bit_context_, 200, 10, 100000, vocab_);'
new='bracket_model_.emplace(manager_.bit_context_, 190, 10, 100000, vocab_);'
if new in t: print('already')
elif old not in t: raise SystemExit('marker missing')
else: p.write_text(t.replace(old,new,1)); print('bracket 200→190')
PY
git add src/predictor.cpp
git commit -m "EXP15: bracket model limit 200→190" || true
nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >>bench/exp15_build.log 2>&1 || ./bench/build.sh >>bench/exp15_build.log 2>&1
grep -q '190, 10, 100000' src/predictor.cpp
rm -rf bench/work bench/holdout_work; mkdir -p bench/work bench/holdout_work
cat >bench/.campaign_state <<'S'
CURRENT_EXP=exp15
CURRENT_LABEL=exp15
CURRENT_BRANCH=exp/bracket-nudge-15
PHASE=slices
S
nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label exp15 >>bench/exp15_run.log 2>&1 &
echo run=$!
# ensure single campaign
for p in $(ps auxww | awk '/[b]ash bench\/campaign_loop\.sh/{print $2}'); do kill $p 2>/dev/null; done
sleep 1; rm -f bench/.campaign.lock
nohup env PATH="$PATH" TMPDIR=/tmp DISCORD_WEBHOOK="$DISCORD_WEBHOOK" LC_ALL=C bash bench/campaign_loop.sh >>bench/campaign.stdout 2>&1 &
echo camp=$!
# parent if missing
ps auxww | awk '/[b]ash bench\/parent_10h\.sh/{print $2}' | grep -q . || \
  nohup env PATH="$PATH" TMPDIR=/tmp DISCORD_WEBHOOK="$DISCORD_WEBHOOK" LC_ALL=C bash bench/parent_10h.sh >>bench/parent_10h.log 2>&1 &
python3 bench/status_discord.py started --name "Bracket model limit nudge" --why "Small bracket capacity 200→190 on EXP05 best."
echo "started|exp15" >>bench/.discord_seen_events
echo OK
