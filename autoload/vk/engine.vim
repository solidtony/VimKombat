" autoload/vk/engine.vim - VK (VimKombat) combat engine, 14-fighter Fatalities,
" arcade ladder rotation, aggressive anti-spam cooldowns & chill AI.
if exists('g:loaded_vk_engine')
  finish
endif
let g:loaded_vk_engine = 1

let s:SCHEMA_VERSION = 1

function! vk#engine#new_state(profile, now, ...) abort
  let l:opts = a:0 > 0 && type(a:1) == v:t_dict ? a:1 : {}
  let l:now = a:now > 0 ? a:now : localtime()
  let l:p1_id = tolower(get(l:opts, 'player_fighter', vk#config#get('player_fighter')))
  if !vk#fighters#exists(l:p1_id)
    let l:p1_id = 'subzero'
  endif
  let l:p2_opt = tolower(get(l:opts, 'ai_fighter', ''))
  if !empty(l:p2_opt) && vk#fighters#exists(l:p2_opt) && l:p2_opt !=# l:p1_id
    let l:p2_id = l:p2_opt
  else
    let l:p2_id = vk#fighters#pick_opponent(l:p1_id, l:now)
  endif

  return {
        \ 'schema_version': s:SCHEMA_VERSION,
        \ 'profile': a:profile,
        \ 'revision': 1,
        \ 'round': 1,
        \ 'phase': 'fighting',
        \ 'phase_until': 0,
        \ 'ai_mode': tolower(vk#config#get('ai_fighter')),
        \ 'fatality': {
        \   'winner_side': '',
        \   'winner_id': '',
        \   'started_at': 0,
        \   'stage': 0,
        \ },
        \ 'last_tick_at': l:now,
        \ 'updated_at': l:now,
        \ 'p1': {
        \   'id': l:p1_id,
        \   'hp': 100,
        \   'max_hp': 100,
        \   'pose': 'idle',
        \   'pose_until': 0,
        \   'anim_step': 0,
        \   'super_meter': 0,
        \ },
        \ 'p2': {
        \   'id': l:p2_id,
        \   'hp': 100,
        \   'max_hp': 100,
        \   'pose': 'idle',
        \   'pose_until': 0,
        \   'anim_step': 0,
        \ },
        \ 'projectile': {
        \   'active': 0,
        \   'owner': 'p1',
        \   'kind': 'ice_ball',
        \   'step': 0,
        \   'until': 0,
        \ },
        \ 'wins': {
        \   'by_fighter': {},
        \   'player': 0,
        \   'ai': 0,
        \   'streak': 0,
        \   'best_streak': 0,
        \   'fatalities': 0,
        \ },
        \ 'combo': {
        \   'hits': 0,
        \   'last_hit_at': 0,
        \   'best': 0,
        \ },
        \ 'aggression': 0,
        \ 'last_player_at': 0,
        \ 'cooldowns': {
        \   'basic_heat': 0,
        \   'basic_blocked': 0,
        \   'special_last_at': {},
        \   'last_update_at': l:now,
        \ },
        \ 'ai': {
        \   'last_attack_at': l:now,
        \   'seed': (l:now % 997) + 13,
        \ },
        \ 'banner': 'ROUND 1 — FIGHT! ' . vk#fighters#get(l:p1_id).name . ' vs ' . vk#fighters#get(l:p2_id).name . '!',
        \ 'stats': {
        \   'punches': 0,
        \   'kicks': 0,
        \   'combos': 0,
        \   'specials': 0,
        \   'supers': 0,
        \   'blocked_spam': 0,
        \   'vim_keys': 0,
        \ },
        \ }
endfunction

function! vk#engine#normalize(state, profile, now) abort
  let l:base = vk#engine#new_state(a:profile, a:now)
  if type(a:state) != v:t_dict
    return l:base
  endif
  let l:m = extend(copy(l:base), a:state, 'force')
  for l:sub in ['p1', 'p2', 'projectile', 'wins', 'combo', 'cooldowns', 'ai', 'stats', 'fatality']
    if type(get(l:m, l:sub, 0)) != v:t_dict
      let l:m[l:sub] = copy(l:base[l:sub])
    else
      let l:m[l:sub] = extend(copy(l:base[l:sub]), l:m[l:sub], 'force')
    endif
  endfor
  if type(get(l:m.wins, 'by_fighter', 0)) != v:t_dict
    let l:m.wins.by_fighter = {}
  endif
  if type(get(l:m.cooldowns, 'special_last_at', 0)) != v:t_dict
    let l:m.cooldowns.special_last_at = {}
  endif
  if !vk#fighters#exists(l:m.p1.id)
    let l:m.p1.id = 'subzero'
  endif
  if !vk#fighters#exists(l:m.p2.id) || l:m.p2.id ==# l:m.p1.id
    let l:m.p2.id = vk#fighters#pick_opponent(l:m.p1.id, a:now)
  endif
  let l:m.profile = a:profile
  return l:m
endfunction

function! s:cool_timers(state, now) abort
  let l:cd = a:state.cooldowns
  let l:basic_sec = max([2, vk#config#get('basic_cooldown_sec')])
  let l:dt = max([0, a:now - get(l:cd, 'last_update_at', a:now)])
  if l:dt > 0
    let l:cool = (l:dt * 100) / l:basic_sec
    let l:cd.basic_heat = max([0, l:cd.basic_heat - l:cool])
    if l:cd.basic_heat < 45
      let l:cd.basic_blocked = 0
    endif
    let l:cd.last_update_at = a:now
    let a:state.aggression = max([0, a:state.aggression - (l:dt * 6)])
  endif

  if a:state.combo.hits > 0 && (a:now - a:state.combo.last_hit_at) >= 5
    let a:state.combo.hits = 0
  endif
endfunction

function! s:start_next_round(state, now) abort
  let a:state.round += 1
  let a:state.phase = 'fighting'
  let a:state.phase_until = 0
  let a:state.fatality = {'winner_side': '', 'winner_id': '', 'started_at': 0, 'stage': 0}

  " Rotate to next MKI/MKII challenger in Arcade Ladder mode ('random')
  let l:ai_mode = get(a:state, 'ai_mode', 'random')
  if l:ai_mode ==# 'random' || !vk#fighters#exists(l:ai_mode) || l:ai_mode ==# a:state.p1.id
    let l:next_opp = vk#fighters#pick_opponent(a:state.p1.id, a:state.round + a:state.ai.seed)
    if l:next_opp ==# a:state.p2.id
      let l:next_opp = vk#fighters#pick_opponent(a:state.p1.id, a:state.round + a:state.ai.seed + 1)
    endif
    let a:state.p2.id = l:next_opp
  else
    let a:state.p2.id = l:ai_mode
  endif

  let a:state.p1.hp = a:state.p1.max_hp
  let a:state.p2.hp = a:state.p2.max_hp
  let a:state.p1.pose = 'idle'
  let a:state.p1.pose_until = 0
  let a:state.p1.anim_step = 0
  let a:state.p2.pose = 'idle'
  let a:state.p2.pose_until = 0
  let a:state.p2.anim_step = 0
  let a:state.projectile.active = 0
  let a:state.combo.hits = 0
  let a:state.cooldowns.basic_heat = 0
  let a:state.cooldowns.basic_blocked = 0
  let a:state.ai.last_attack_at = a:now
  let l:p1n = vk#fighters#get(a:state.p1.id).name
  let l:p2n = vk#fighters#get(a:state.p2.id).name
  let a:state.banner = 'ROUND ' . a:state.round . ' — ' . l:p1n . ' vs ' . l:p2n . ' — FIGHT!'
endfunction

function! s:trigger_ko(state, winner_side, now) abort
  let l:winner = a:winner_side ==# 'p1' ? a:state.p1 : a:state.p2
  let l:loser = a:winner_side ==# 'p1' ? a:state.p2 : a:state.p1
  let l:wf = vk#fighters#get(l:winner.id)

  let l:loser.hp = 0
  let l:winner.pose = 'idle'
  let l:winner.pose_until = 0
  let l:winner.anim_step = 0
  let l:loser.pose = 'dizzy'
  let l:loser.pose_until = 0
  let l:loser.anim_step = 0
  let a:state.projectile.active = 0

  let a:state.wins.by_fighter[l:winner.id] = get(a:state.wins.by_fighter, l:winner.id, 0) + 1
  let a:state.wins.fatalities = get(a:state.wins, 'fatalities', 0) + 1
  if a:winner_side ==# 'p1'
    let a:state.wins.player += 1
    let a:state.wins.streak += 1
    if a:state.wins.streak > a:state.wins.best_streak
      let a:state.wins.best_streak = a:state.wins.streak
    endif
  else
    let a:state.wins.ai += 1
    let a:state.wins.streak = 0
  endif

  let a:state.phase = 'finish_him'
  let a:state.phase_until = a:now + 1
  let a:state.fatality = {
        \ 'winner_side': a:winner_side,
        \ 'winner_id': l:winner.id,
        \ 'started_at': a:now + 1,
        \ 'stage': 0,
        \ }
  let a:state.banner = 'FINISH HIM! ' . l:wf.name . ' prepares FATALITY...'
endfunction

" Data-driven 3-act Fatality choreography for all 14 MKI & MKII fighters!
function! s:update_fatality(state, now) abort
  let l:fat = a:state.fatality
  let l:wside = l:fat.winner_side
  let l:wid = l:fat.winner_id
  let l:winner = l:wside ==# 'p1' ? a:state.p1 : a:state.p2
  let l:loser = l:wside ==# 'p1' ? a:state.p2 : a:state.p1
  let l:wf = vk#fighters#get(l:wid)
  let l:fspec = l:wf.fatality
  let l:elapsed = a:now - l:fat.started_at

  if l:elapsed < 2
    if l:fat.stage != 1
      let l:fat.stage = 1
      let l:winner.pose = l:fspec.act1_pose
      let l:loser.pose = l:fspec.act1_victim
      let l:winner.anim_step = 0
      let l:loser.anim_step = 0
      if !empty(l:fspec.act1_vfx)
        let a:state.projectile = {'active': 1, 'owner': l:wside, 'kind': l:fspec.act1_vfx, 'step': 1, 'until': a:now + 2}
      else
        let a:state.projectile.active = 0
      endif
      let a:state.banner = 'FATALITY! ' . l:fspec.act1_msg
    endif
  elseif l:elapsed < 4
    if l:fat.stage != 2
      let l:fat.stage = 2
      let l:winner.pose = l:fspec.act2_pose
      let l:loser.pose = l:fspec.act2_victim
      let l:winner.anim_step = 0
      let l:loser.anim_step = 0
      if !empty(l:fspec.act2_vfx)
        let a:state.projectile = {'active': 1, 'owner': l:wside, 'kind': l:fspec.act2_vfx, 'step': 1, 'until': a:now + 2}
      else
        let a:state.projectile.active = 0
      endif
      let a:state.banner = 'FATALITY! ' . l:fspec.act2_msg
    endif
  elseif l:elapsed < 6
    if l:fat.stage != 3
      let l:fat.stage = 3
      let l:winner.pose = 'victory'
      let l:loser.pose = l:fspec.act3_victim
      let l:winner.anim_step = 0
      let l:loser.anim_step = 0
      let a:state.projectile.active = 0
      let a:state.banner = 'FATALITY! ' . l:wf.name . ' WINS! — ' . l:fspec.name
    endif
  else
    call s:start_next_round(a:state, a:now)
  endif
endfunction

function! s:vfx_for_move(fighter_id, move_kind) abort
  let l:f = vk#fighters#get(a:fighter_id)
  if a:move_kind ==# 'special_1'
    return l:f.vfx_s1
  elseif a:move_kind ==# 'special_2'
    return l:f.vfx_s2
  elseif a:move_kind ==# 'super'
    return l:f.vfx_super
  endif
  return ''
endfunction

function! vk#engine#step_animation(state) abort
  if a:state.p1.pose !=# 'idle' && get(a:state.p1, 'anim_step', 0) < 7
    let a:state.p1.anim_step = get(a:state.p1, 'anim_step', 0) + 1
  endif
  if a:state.p2.pose !=# 'idle' && get(a:state.p2, 'anim_step', 0) < 7
    let a:state.p2.anim_step = get(a:state.p2, 'anim_step', 0) + 1
  endif
  if get(a:state.projectile, 'active', 0) && a:state.projectile.step < 7
    let a:state.projectile.step += 1
  endif
endfunction

function! vk#engine#apply_player_event(state, ev, now) abort
  let l:now = a:now > 0 ? a:now : localtime()
  call s:cool_timers(a:state, l:now)

  if a:state.phase !=# 'fighting'
    return 0
  endif

  let l:tier = get(a:ev, 'tier', 1)
  let l:move = get(a:ev, 'move', 'punch')
  let l:eff = max([0, min([100, get(a:ev, 'eff', 100)])])
  let l:label = get(a:ev, 'label', '')
  let l:keys = get(a:ev, 'keys', 0)
  let a:state.stats.vim_keys += l:keys
  let a:state.last_player_at = l:now

  let l:p1f = vk#fighters#get(a:state.p1.id)
  let l:p2f = vk#fighters#get(a:state.p2.id)
  let l:cd = a:state.cooldowns

  let l:super_cd = max([3, vk#config#get('super_cooldown_sec')])
  let l:last_super = get(l:cd.special_last_at, 'super', 0)
  if l:tier >= 2 && l:tier < 5 && a:state.p1.super_meter >= 100 && (l:now - l:last_super) >= l:super_cd
    let l:tier = 5
    let l:move = 'super'
  endif

  if l:tier == 1
    let l:heat = l:cd.basic_heat
    if l:eff <= 0 || l:heat >= 75
      let l:cd.basic_heat = min([100, l:heat + 20])
      let l:cd.basic_blocked = 1
      let a:state.stats.blocked_spam += 1
      let a:state.p1.pose = l:move
      let a:state.p1.pose_until = l:now + 1
      let a:state.p1.anim_step = 0
      let a:state.p2.pose = 'block'
      let a:state.p2.pose_until = l:now + 1
      let a:state.p2.anim_step = 0
      let a:state.projectile.active = 0
      let a:state.banner = l:p2f.name . ' BLOCKED! Don''t spam hjkl — use Vim motions/code!'
      return 1
    endif

    let l:heat_mult = l:heat < 30 ? 100 : (l:heat < 55 ? 50 : 25)
    let l:dmg = max([1, float2nr(round((4.0 * l:heat_mult * l:eff) / 10000.0))])
    let l:cd.basic_heat = min([100, l:heat + 35])
    let l:cd.basic_blocked = (l:cd.basic_heat >= 75) ? 1 : 0
    if l:move ==# 'kick'
      let a:state.stats.kicks += 1
    else
      let a:state.stats.punches += 1
    endif
    let a:state.aggression = min([100, a:state.aggression + 4])
    let a:state.p1.super_meter = min([100, a:state.p1.super_meter + 4])
    let a:state.p1.pose = l:move
    let a:state.p1.pose_until = l:now + 1
    let a:state.p1.anim_step = 0
    let a:state.p2.pose = 'hit'
    let a:state.p2.pose_until = l:now + 1
    let a:state.p2.anim_step = 0
    let a:state.projectile.active = 0
    call s:land_player_hit(a:state, l:dmg, l:p1f.moves[l:move], l:label, l:now)
    return 1
  endif

  let l:cd.basic_heat = max([0, l:cd.basic_heat - (l:tier * 10)])
  let l:cd.basic_blocked = 0

  let l:spec_cd = max([2, vk#config#get('special_cooldown_sec')])
  let l:last_used = get(l:cd.special_last_at, l:move, 0)
  let l:cd_limit = (l:tier == 5) ? l:super_cd : l:spec_cd
  let l:on_spec_cd = (l:tier >= 3 && l:last_used > 0 && (l:now - l:last_used) < l:cd_limit)

  if l:tier == 2
    let l:base_dmg = 8
    let l:meter_gain = 14
    let l:agg_gain = 12
    let a:state.stats.combos += 1
  elseif l:tier == 3
    let l:base_dmg = 14
    let l:meter_gain = 20
    let l:agg_gain = 18
    let a:state.stats.specials += 1
  elseif l:tier == 4
    let l:base_dmg = 18
    let l:meter_gain = 25
    let l:agg_gain = 22
    let a:state.stats.specials += 1
  else
    let l:base_dmg = 28
    let l:meter_gain = 0
    let l:agg_gain = 30
    let a:state.stats.supers += 1
    let a:state.p1.super_meter = 0
  endif

  let l:agg_bonus = 100 + (a:state.aggression * 30) / 100
  let l:cd_mult = l:on_spec_cd ? 40 : 100
  let l:dmg = max([2, float2nr(round((l:base_dmg * l:agg_bonus * l:cd_mult * l:eff) / 1000000.0))])

  let l:cd.special_last_at[l:move] = l:now
  let a:state.aggression = min([100, a:state.aggression + l:agg_gain])
  if l:tier < 5
    let a:state.p1.super_meter = min([100, a:state.p1.super_meter + l:meter_gain])
  endif

  let l:pose_dur = l:tier >= 3 ? 2 : 1
  let a:state.p1.pose = l:move
  let a:state.p1.pose_until = l:now + l:pose_dur
  let a:state.p1.anim_step = 0
  let a:state.p2.pose = 'hit'
  let a:state.p2.pose_until = l:now + l:pose_dur
  let a:state.p2.anim_step = 0

  let l:vfx = s:vfx_for_move(a:state.p1.id, l:move)
  if !empty(l:vfx)
    let a:state.projectile = {
          \ 'active': 1,
          \ 'owner': 'p1',
          \ 'kind': l:vfx,
          \ 'step': 0,
          \ 'until': l:now + l:pose_dur,
          \ }
  else
    let a:state.projectile.active = 0
  endif

  let l:mname = get(l:p1f.moves, l:move, 'Special')
  if l:on_spec_cd
    let l:mname .= ' (CD)'
  endif
  call s:land_player_hit(a:state, l:dmg, l:mname, l:label, l:now)
  return 1
endfunction

function! s:land_player_hit(state, dmg, move_name, label, now) abort
  let l:p1f = vk#fighters#get(a:state.p1.id)
  let a:state.p2.hp = max([0, a:state.p2.hp - a:dmg])
  let a:state.combo.hits += 1
  let a:state.combo.last_hit_at = a:now
  if a:state.combo.hits > a:state.combo.best
    let a:state.combo.best = a:state.combo.hits
  endif

  if a:state.p2.hp <= 0
    call s:trigger_ko(a:state, 'p1', a:now)
    return
  endif

  let l:tag = !empty(a:label) ? (' [' . a:label . ']') : ''
  let l:combo_txt = a:state.combo.hits >= 2 ? (' — ' . a:state.combo.hits . ' HIT COMBO!') : ''
  let l:finish = a:state.p2.hp <= 15 ? ' FINISH HIM!' : ''
  let a:state.banner = l:p1f.name . ': ' . a:move_name . ' (-' . a:dmg . ')' . l:tag . l:combo_txt . l:finish
endfunction

function! s:ai_maybe_attack(state, now) abort
  if a:state.phase !=# 'fighting'
    return 0
  endif
  let l:ai = a:state.ai
  let l:params = vk#config#ai_params()
  let l:player_active = (a:state.last_player_at > 0 && (a:now - a:state.last_player_at) <= 8)
  let l:interval = l:player_active ? l:params.active_interval : l:params.idle_interval

  if (a:now - l:ai.last_attack_at) < l:interval
    return 0
  endif

  let l:ai.last_attack_at = a:now
  let l:ai.seed = (l:ai.seed * 1103515 + 12345) % 65536
  let l:roll = abs(l:ai.seed) % 100
  let l:p2f = vk#fighters#get(a:state.p2.id)

  " Press the advantage when player is low HP
  let l:spec_chance = l:params.special_chance + (a:state.p1.hp <= 25 ? 15 : 0)

  if l:roll < l:spec_chance
    let l:move = 'special_1'
    let l:raw_dmg = 12
    let l:vfx = s:vfx_for_move(a:state.p2.id, 'special_1')
  elseif l:roll < (l:spec_chance + 22)
    let l:move = 'combo'
    let l:raw_dmg = 9
    let l:vfx = ''
  elseif l:roll < 75
    let l:move = 'punch'
    let l:raw_dmg = 6
    let l:vfx = ''
  else
    let l:move = 'kick'
    let l:raw_dmg = 7
    let l:vfx = ''
  endif

  let l:dmg = max([3, (l:raw_dmg * l:params.dmg_scale) / 100])
  let a:state.p1.hp = max([0, a:state.p1.hp - l:dmg])
  let l:pose_dur = l:move ==# 'special_1' ? 2 : 1
  let a:state.p2.pose = l:move
  let a:state.p2.pose_until = a:now + l:pose_dur
  let a:state.p2.anim_step = 0
  let a:state.p1.pose = 'hit'
  let a:state.p1.pose_until = a:now + l:pose_dur
  let a:state.p1.anim_step = 0

  if !empty(l:vfx)
    let a:state.projectile = {
          \ 'active': 1,
          \ 'owner': 'p2',
          \ 'kind': l:vfx,
          \ 'step': 0,
          \ 'until': a:now + l:pose_dur,
          \ }
  else
    let a:state.projectile.active = 0
  endif

  if a:state.p1.hp <= 0
    call s:trigger_ko(a:state, 'p2', a:now)
    return 1
  endif

  let l:finish = a:state.p1.hp <= 15 ? ' DANGER!' : ''
  let a:state.banner = l:p2f.name . ' strikes with ' . l:p2f.moves[l:move] . ' (-' . l:dmg . ')' . l:finish
  return 1
endfunction

function! vk#engine#tick(state, now) abort
  let l:now = a:now > 0 ? a:now : localtime()
  let l:changed = 0

  if a:state.phase ==# 'finish_him'
    if l:now >= a:state.phase_until
      let a:state.phase = 'fatality'
      call s:update_fatality(a:state, l:now)
      let a:state.last_tick_at = l:now
      let a:state.updated_at = l:now
      return 1
    endif
    return 0
  elseif a:state.phase ==# 'fatality'
    let l:prev_stage = a:state.fatality.stage
    let l:prev_phase = a:state.phase
    call s:update_fatality(a:state, l:now)
    if a:state.fatality.stage != l:prev_stage || a:state.phase !=# l:prev_phase
      let a:state.last_tick_at = l:now
      let a:state.updated_at = l:now
      return 1
    endif
    return 0
  endif

  if get(a:state.projectile, 'active', 0) && a:state.projectile.until > 0 && l:now >= a:state.projectile.until
    let a:state.projectile.active = 0
    let l:changed = 1
  endif

  if a:state.p1.pose !=# 'idle' && a:state.p1.pose_until > 0 && l:now >= a:state.p1.pose_until
    let a:state.p1.pose = 'idle'
    let a:state.p1.pose_until = 0
    let a:state.p1.anim_step = 0
    let l:changed = 1
  endif
  if a:state.p2.pose !=# 'idle' && a:state.p2.pose_until > 0 && l:now >= a:state.p2.pose_until
    let a:state.p2.pose = 'idle'
    let a:state.p2.pose_until = 0
    let a:state.p2.anim_step = 0
    let l:changed = 1
  endif

  let l:dt = l:now - a:state.last_tick_at
  if l:dt <= 0
    return l:changed
  endif

  let a:state.last_tick_at = l:now
  let a:state.updated_at = l:now
  call s:cool_timers(a:state, l:now)
  call s:ai_maybe_attack(a:state, l:now)
  return 1
endfunction

function! vk#engine#select_fighter(state, target, now) abort
  let l:now = a:now > 0 ? a:now : localtime()
  let l:next = empty(a:target) ? vk#fighters#next_id(a:state.p1.id) : tolower(a:target)
  if !vk#fighters#exists(l:next)
    return {'ok': 0, 'msg': 'Unknown fighter "' . a:target . '". Roster: ' . join(vk#fighters#all_ids(), ', ')}
  endif
  let a:state.p1.id = l:next
  if a:state.p2.id ==# l:next
    let a:state.p2.id = vk#fighters#pick_opponent(l:next, l:now)
  endif
  let a:state.p1.hp = a:state.p1.max_hp
  let a:state.p2.hp = a:state.p2.max_hp
  let a:state.p1.pose = 'victory'
  let a:state.p1.pose_until = l:now + 1
  let a:state.p1.anim_step = 0
  let a:state.p2.pose = 'idle'
  let a:state.p2.anim_step = 0
  let a:state.phase = 'fighting'
  let a:state.fatality = {'winner_side': '', 'winner_id': '', 'started_at': 0, 'stage': 0}
  let a:state.projectile.active = 0
  let l:f = vk#fighters#get(l:next)
  let a:state.banner = 'CHOOSE YOUR DESTINY: ' . l:f.name . ' (' . l:f.game . ') enters the arena!'
  return {'ok': 1, 'msg': a:state.banner}
endfunction

function! vk#engine#select_opponent(state, target, now) abort
  let l:now = a:now > 0 ? a:now : localtime()
  let l:arg = tolower(trim(a:target))
  if l:arg ==# 'random'
    let a:state.ai_mode = 'random'
    let a:state.p2.id = vk#fighters#pick_opponent(a:state.p1.id, l:now)
    let l:f = vk#fighters#get(a:state.p2.id)
    let a:state.banner = 'ARCADE LADDER: Next challenger ' . l:f.name . '!'
  else
    let l:next = empty(l:arg) ? vk#fighters#next_id(a:state.p2.id) : l:arg
    if l:next ==# a:state.p1.id
      let l:next = vk#fighters#next_id(l:next)
    endif
    if !vk#fighters#exists(l:next)
      return {'ok': 0, 'msg': 'Unknown opponent "' . a:target . '". Use "random" or a fighter from :VKRoster'}
    endif
    let a:state.ai_mode = l:next
    let a:state.p2.id = l:next
    let l:f = vk#fighters#get(l:next)
    let a:state.banner = 'NEW CHALLENGER: ' . l:f.name . ' (' . l:f.game . ')!'
  endif
  let a:state.p1.hp = a:state.p1.max_hp
  let a:state.p2.hp = a:state.p2.max_hp
  let a:state.p1.pose = 'idle'
  let a:state.p2.pose = 'victory'
  let a:state.p2.pose_until = l:now + 1
  let a:state.phase = 'fighting'
  let a:state.projectile.active = 0
  return {'ok': 1, 'msg': a:state.banner}
endfunction

function! vk#engine#reset_match(state, now) abort
  let l:now = a:now > 0 ? a:now : localtime()
  let l:fresh = vk#engine#new_state(a:state.profile, l:now, {'player_fighter': a:state.p1.id, 'ai_fighter': a:state.p2.id})
  let l:fresh.revision = a:state.revision + 1
  call filter(a:state, 0)
  call extend(a:state, l:fresh, 'force')
  return {'ok': 1, 'msg': 'VimKombat win record reset! ROUND 1 — FIGHT!'}
endfunction
