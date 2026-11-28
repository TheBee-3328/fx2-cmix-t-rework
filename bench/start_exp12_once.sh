#!/usr/bin/env bash
set -uo pipefail
export LC_ALL=C
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export PATH="$ROOT/bench/.localbin:$PATH"
export TMPDIR=/tmp
export DISCORD_WEBHOOK="$(cat bench/.discord_webhook 2>/dev/null || true)"
export GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME:-Michael Chobot}"
export GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL:-thebee3328@gmail.com}"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME"
export GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

# Clear stale lock (no campaign process)
rm -f bench/.campaign.lock

git checkout master
git checkout -B exp/sse-micro-12

python3 - <<'PY'
from pathlib import Path
p = Path('src/mixer/sse.cpp')
t = p.read_text()
t2 = t.replace('static const int M_x1W0 = (7648-48) * (1);',
               'static const int M_x1W0 = (7648-24) * (1);')
t2 = t2.replace('static const int M_x2W0 = (2560-40) * (1);',
                'static const int M_x2W0 = (2560-20) * (1);')
if t2 == t:
    if 'M_x1W0 = (7648-24)' in t:
        print('already patched')
    else:
        raise SystemExit('SSE micro patch markers not found')
else:
    p.write_text(t2)
    print('SSE micro -24/-20')
PY

git add src/mixer/sse.cpp
git commit -m "EXP12: SSE micro opposite -24/-20 from EXP05" || true

nix-shell -p clang llvm gnumake upx --run './bench/build.sh' >> bench/exp12_build.log 2>&1 \
  || ./bench/build.sh >> bench/exp12_build.log 2>&1

grep -q 'M_x1W0 = (7648-24)' src/mixer/sse.cpp

rm -rf bench/work bench/holdout_work
mkdir -p bench/work bench/holdout_work

cat > bench/.campaign_state <<'EOF'
CURRENT_EXP=exp12
CURRENT_LABEL=exp12
CURRENT_BRANCH=exp/sse-micro-12
PHASE=slices
EOF

nohup env PATH="$PATH" TMPDIR=/tmp LC_ALL=C ./bench/run.sh --label exp12 >> bench/exp12_run.log 2>&1 &
echo "run_pid=$!"

# Restart campaign + parent monitors
nohup env PATH="$PATH" TMPDIR=/tmp DISCORD_WEBHOOK="$DISCORD_WEBHOOK" LC_ALL=C \
  bash bench/campaign_loop.sh >> bench/campaign.stdout 2>&1 &
echo "camp_pid=$!"
nohup env PATH="$PATH" TMPDIR=/tmp DISCORD_WEBHOOK="$DISCORD_WEBHOOK" LC_ALL=C \
  bash bench/parent_10h.sh >> bench/parent_10h.log 2>&1 &
echo "parent_pid=$!"

python3 bench/status_discord.py started \
  --name "SSE micro opposite nudge" \
  --why "Half-step from EXP05 (−48/−40) toward stock (−24/−20). EXP08 (−72/−60) overshot."
echo "started|exp12" >> bench/.discord_seen_events

echo STARTED_EXP12
cat bench/.campaign_state
rg -n 'M_x1W0|M_x2W0' src/mixer/sse.cpp | head -5
