#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "=== 1. Running VK (VimKombat) full MK I & II test suite ==="
vim -Nu NONE -i NONE -Es \
  --cmd "set rtp+=$ROOT_DIR" \
  --cmd "let g:vk_test_out = '$TMP_DIR/unit.log'" \
  -c "runtime plugin/vk.vim" \
  -S "$ROOT_DIR/tests/test_vk.vim" || {
    cat "$TMP_DIR/unit.log" 2>/dev/null || true
    exit 1
  }
cat "$TMP_DIR/unit.log"

echo ""
echo "=== 2. Sample VK (VimKombat) MK I & II Matchups ==="
vim -Nu NONE -i NONE -Es \
  --cmd "set rtp+=$ROOT_DIR" \
  --cmd "let g:vk_data_dir = '$TMP_DIR/demo'" \
  -c "runtime plugin/vk.vim" \
  -c "let st = vk#engine#new_state('demo', 1700090000, {'player_fighter': 'raiden', 'ai_fighter': 'kunglao'}) | let st.wins.player = 5 | let st.wins.ai = 1 | let st.wins.streak = 4 | let st.wins.best_streak = 4" \
  -c "call vk#engine#apply_player_event(st, {'tier': 3, 'move': 'special_1', 'eff': 100, 'label': 'big motion'}, 1700090001) | let st.projectile.step = 3 | let f1 = vk#window#build_frame(st, 82, 13, 2)" \
  -c "call writefile(['--- RAIDEN vs KUNG LAO (LIGHTNING BOLT!) ---'] + f1.lines, '$TMP_DIR/demo.txt')" \
  -c "let st2 = vk#engine#new_state('demo2', 1700090010, {'player_fighter': 'reptile', 'ai_fighter': 'shangtsung'}) | let st2.p2.hp = 5 | call vk#engine#apply_player_event(st2, {'tier': 5, 'move': 'super', 'eff': 100, 'label': ':w'}, 1700090011) | call vk#engine#tick(st2, 1700090016)" \
  -c "let f2 = vk#window#build_frame(st2, 82, 13, 4) | call writefile(['', '--- REPTILE FATALITY (ZATERRAN ACID MELT!) ---'] + f2.lines, '$TMP_DIR/demo.txt', 'a')" \
  -c "qall!"
cat "$TMP_DIR/demo.txt"
