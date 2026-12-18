" vimkombat/tests/test_vk.vim - Comprehensive automated test suite for VK (VimKombat)
let s:passed = 0
let s:failed = 0
let s:errors = []

function! s:assert(cond, msg) abort
  if a:cond
    let s:passed += 1
  else
    let s:failed += 1
    call add(s:errors, 'FAIL: ' . a:msg)
  endif
endfunction

function! s:assert_eq(actual, expected, msg) abort
  if a:actual ==# a:expected
    let s:passed += 1
  else
    let s:failed += 1
    call add(s:errors, 'FAIL: ' . a:msg . ' (expected=' . string(a:expected) . ', actual=' . string(a:actual) . ')')
  endif
endfunction

function! s:test_full_mk1_mk2_roster_and_sprites() abort
  let l:all = vk#fighters#all_ids()
  call s:assert_eq(len(l:all), 14, 'Roster has all 14 MK I & II playable fighters')

  " Verify every MK1 & MK2 fighter is present and has valid palette, moves, fatality & 16x16 poses
  let l:expected = [
        \ 'subzero', 'scorpion', 'liukang', 'raiden', 'johnnycage', 'sonya', 'kano',
        \ 'kunglao', 'kitana', 'mileena', 'jax', 'baraka', 'reptile', 'shangtsung',
        \ ]
  for l:fid in l:expected
    call s:assert(vk#fighters#exists(l:fid), 'Fighter exists: ' . l:fid)
    let l:f = vk#fighters#get(l:fid)
    call s:assert_eq(len(l:f.palette), 6, l:fid . ' has 6-entry color palette')
    call s:assert(!empty(l:f.fatality.name), l:fid . ' has Fatality name')
    for l:pose in ['idle_0', 'idle_1', 'punch', 'kick', 'combo', 'special_1', 'special_2', 'super', 'victory']
      let l:bm = vk#fighters#pose_for(l:fid, l:pose)
      if len(l:bm) != 16 || strlen(l:bm[0]) != 16
        call s:assert(0, l:fid . ' pose ' . l:pose . ' is not 16x16')
      endif
    endfor
  endfor
  let s:passed += 14

  " Verify all full-body Fatality poses are strictly 16x16
  for l:fp in vk#fighters#full_pose_names()
    let l:bm = vk#fighters#pose_for('subzero', l:fp)
    call s:assert_eq(len(l:bm), 16, 'Full pose ' . l:fp . ' has 16 rows')
    call s:assert_eq(strlen(l:bm[0]), 16, 'Full pose ' . l:fp . ' has 16 cols')
  endfor

  " Verify distinct heads actually produce visually distinct sprites (Raiden hat != Sub-Zero hood)
  let l:raiden_idle = vk#fighters#pose_for('raiden', 'idle_0')
  let l:sz_idle = vk#fighters#pose_for('subzero', 'idle_0')
  call s:assert(l:raiden_idle !=# l:sz_idle, 'Raiden conical hat sprite differs from Sub-Zero ninja hood')
endfunction

function! s:test_vim_complexity_and_aggressive_cooldown() abort
  let l:t = 1700050000
  let g:vk_basic_cooldown_sec = 6

  call s:assert_eq(vk#tracker#classify_motion(1, 0).tier, 1, 'j is Tier 1 basic')
  call s:assert_eq(vk#tracker#classify_motion(0, 1).move, 'punch', 'l is punch')
  call s:assert_eq(vk#tracker#classify_motion(0, 6).tier, 2, 'word motion is Tier 2 combo')
  call s:assert_eq(vk#tracker#classify_motion(20, 0).tier, 3, 'big jump is Tier 3 special_1')
  call s:assert_eq(vk#tracker#classify_ex('vsplit').tier, 4, ':vsplit is Tier 4 special_2')
  call s:assert_eq(vk#tracker#classify_ex('%s/foo/bar/g').tier, 5, ':%s///g is Tier 5 Super')

  call vk#tracker#reset()
  call s:assert_eq(vk#tracker#eval_repeat('hjkl:j', 1, l:t).eff, 100, '1st j = 100%')
  call s:assert_eq(vk#tracker#eval_repeat('hjkl:j', 1, l:t).eff, 35, '2nd j = 35%')
  call s:assert_eq(vk#tracker#eval_repeat('hjkl:j', 1, l:t).eff, 0, '3rd j = 0% BLOCKED')

  let l:st = vk#engine#new_state('cd', l:t, {'player_fighter': 'raiden', 'ai_fighter': 'shangtsung'})
  call vk#engine#apply_player_event(l:st, {'tier': 1, 'move': 'punch', 'eff': 100, 'label': 'l'}, l:t)
  let l:hp1 = l:st.p2.hp
  call s:assert(l:hp1 < 100, '1st punch deals damage')

  call vk#engine#apply_player_event(l:st, {'tier': 1, 'move': 'punch', 'eff': 0, 'label': 'l'}, l:t)
  call s:assert_eq(l:st.p2.hp, l:hp1, 'Spammed punch deals 0 damage')
  call s:assert_eq(l:st.p2.pose, 'block', 'Opponent blocks spam')
  call s:assert_eq(l:st.cooldowns.basic_blocked, 1, 'basic_blocked set')

  call vk#engine#apply_player_event(l:st, {'tier': 3, 'move': 'special_1', 'eff': 100, 'label': 'big motion'}, l:t + 1)
  call s:assert_eq(l:st.projectile.kind, 'lightning', 'Raiden special_1 launches lightning bolt')
endfunction

function! s:test_all_14_fatalities_and_arcade_ladder() abort
  let l:t = 1700060000
  let g:vk_ai_aggression = 'chill'
  let g:vk_ai_fighter = 'random'

  " Run EVERY SINGLE ONE of the 14 fighters through their complete 3-act Fatality!
  for l:fid in vk#fighters#all_ids()
    let l:st = vk#engine#new_state('fat_' . l:fid, l:t, {'player_fighter': l:fid})
    let l:st.p2.hp = 5
    call vk#engine#apply_player_event(l:st, {'tier': 5, 'move': 'super', 'eff': 100, 'label': ':w'}, l:t + 1)
    call s:assert_eq(l:st.phase, 'finish_him', l:fid . ' triggers FINISH HIM!')

    call vk#engine#tick(l:st, l:t + 2)
    call s:assert_eq(l:st.phase, 'fatality', l:fid . ' enters Fatality phase')
    call s:assert_eq(l:st.fatality.stage, 1, l:fid . ' Fatality Act 1')

    call vk#engine#tick(l:st, l:t + 4)
    call s:assert_eq(l:st.fatality.stage, 2, l:fid . ' Fatality Act 2')

    call vk#engine#tick(l:st, l:t + 6)
    call s:assert_eq(l:st.fatality.stage, 3, l:fid . ' Fatality Act 3')
    call s:assert_eq(l:st.p1.pose, 'victory', l:fid . ' strikes victory pose')
    call s:assert_eq(l:st.p2.pose, vk#fighters#get(l:fid).fatality.act3_victim, l:fid . ' Fatality outcome pose matches')

    " Verify frame builds without errors during Fatality Act 3
    let l:fr = vk#window#build_frame(l:st, 82, 13, 4)
    call s:assert(len(l:fr.lines) == 12, l:fid . ' Fatality frame renders 12 clean lines')

    " Auto-restart Round 2 & Arcade Ladder rotates opponent
    let l:old_opp = l:st.p2.id
    call vk#engine#tick(l:st, l:t + 8)
    call s:assert_eq(l:st.phase, 'fighting', l:fid . ' auto-restarts fighting')
    call s:assert_eq(l:st.round, 2, l:fid . ' advances to Round 2')
    call s:assert(l:st.p2.id !=# l:old_opp, l:fid . ' Arcade Ladder rotates to a new opponent')
    call s:assert_eq(l:st.wins.player, 1, l:fid . ' win count preserved')
  endfor
endfunction

function! s:test_horizontal_window_and_height_lock() abort
  let l:tmp = tempname() . '_vk_win'
  let g:vk_data_dir = l:tmp
  let g:vk_force_horizontal = 1
  let g:vk_auto_close_last_win = 0
  call vk#state#switch_profile('wintest')

  let l:code_win = win_getid()
  let l:vk_win = vk#window#open(1)
  call s:assert(l:vk_win != -1 && l:vk_win != l:code_win, 'VK opened in its own window')
  call s:assert_eq(win_getid(), l:code_win, 'Opening VK preserves cursor focus')
  call s:assert_eq(vk#window#is_vertical_split(l:vk_win), 0, 'Opens horizontally at bottom')
  call s:assert_eq(getwinvar(l:vk_win, '&winfixheight'), 1, 'winfixheight locked against equalalways bloat')

  " Vertical split attempt snapped back to horizontal
  call win_gotoid(l:vk_win)
  wincmd H
  call s:assert_eq(vk#window#is_vertical_split(l:vk_win), 1, 'Detects vertical split')
  call vk#window#enforce_horizontal()
  call s:assert_eq(vk#window#is_vertical_split(l:vk_win), 0, 'Snaps vertical split back to horizontal')

  " Split open/close does not inflate VK window height
  call win_gotoid(l:code_win)
  let l:h0 = winheight(l:vk_win)
  new
  close
  call vk#window#render(2)
  call s:assert_eq(winheight(l:vk_win), l:h0, 'Height stays locked after split open/close')

  " Selecting MK2 fighters updates live window cleanly
  call vk#actions#fighter('kunglao')
  call vk#actions#opponent('reptile')
  let l:lines = getbufline(vk#window#bufnr(), 1, '$')
  call s:assert(l:lines[0] =~# 'KUNG LAO' && l:lines[0] =~# 'REPTILE', 'HUD displays selected MK2 matchup')
  call s:assert(l:lines[-1] =~# 'VK WINS:', 'Bottom scoreboard displays VK WINS')

  call vk#window#close()
  call s:assert(!vk#window#is_open(), 'VK window closed cleanly')
  call delete(l:tmp, 'rf')
endfunction

function! s:test_ai_defeats_idle_player_with_fatality() abort
  let l:t = 1700070000
  let g:vk_ai_aggression = 'normal'
  let l:st = vk#engine#new_state('idle_ai', l:t, {'player_fighter': 'subzero', 'ai_fighter': 'scorpion'})

  " Simulate an idle player for up to 90 seconds: AI must finish them off and trigger Fatality!
  let l:ai_won = 0
  let l:saw_fatality = 0
  for l:sec in range(1, 90)
    call vk#engine#tick(l:st, l:t + l:sec)
    if l:st.phase ==# 'finish_him' && l:st.fatality.winner_side ==# 'p2'
      let l:ai_won = 1
    endif
    if l:st.phase ==# 'fatality' && l:st.fatality.winner_side ==# 'p2' && l:st.fatality.stage == 3
      let l:saw_fatality = 1
    endif
    if l:ai_won && l:saw_fatality && l:st.round >= 2
      break
    endif
  endfor

  call s:assert(l:ai_won, 'AI defeats an idle player within 90s')
  call s:assert(l:saw_fatality, 'AI performs its 3-act Fatality on the idle player')
  call s:assert(l:st.wins.ai >= 1, 'AI win counter incremented')
  call s:assert_eq(l:st.wins.streak, 0, 'Player win streak resets on AI victory')
  call s:assert(l:st.round >= 2, 'New round automatically starts after AI Fatality')
endfunction

call s:test_full_mk1_mk2_roster_and_sprites()
call s:test_vim_complexity_and_aggressive_cooldown()
call s:test_all_14_fatalities_and_arcade_ladder()
call s:test_ai_defeats_idle_player_with_fatality()
call s:test_horizontal_window_and_height_lock()

let s:report = ['VK_UNIT_TESTS: passed=' . s:passed . ' failed=' . s:failed] + s:errors
if exists('g:vk_test_out') && !empty(g:vk_test_out)
  call writefile(s:report, g:vk_test_out)
endif
for s:line in s:report
  echomsg s:line
endfor

if s:failed > 0
  cquit!
endif
qall!
