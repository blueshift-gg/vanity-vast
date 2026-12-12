#!/usr/bin/env bash
# Usage: ./launch.sh <offer_id> <base_pubkey> <owner_program> <pattern> [pattern...]
# Example: ./launch.sh 1234567 <WALLET> BPFLoaderUpgradeab1e11111111111111111111111 Foo... ...Bar Baz...Qux
set -euo pipefail
IMAGE=${IMAGE:?set IMAGE to your pushed image, e.g. ghcr.io/blueshift-gg/vanity:0.10.1}
OFFER=$1 BASE=$2 OWNER=$3; shift 3

PATTERNS=""
for p in "$@"; do PATTERNS+=" --pattern $p"; done

vastai create instance "$OFFER" \
  --image "$IMAGE" --disk 10 --ssh --direct \
  --onstart-cmd "tmux new -d -s grind 'vanity grind --base $BASE --owner $OWNER$PATTERNS --num-gpus \$(nvidia-smi -L | wc -l) ${VANITY_FLAGS:-} 2>&1 | tee /root/vanity.log'"
