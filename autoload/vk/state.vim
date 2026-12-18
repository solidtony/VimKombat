" autoload/vk/state.vim - Persistence, multi-session sync & 120ms animation timer for VK (VimKombat)
if exists('g:loaded_vk_state')
  finish
endif
let g:loaded_vk_state = 1

let s:cached_state = {}
let s:queued_events = []
let s:timer_id = -1
let s:write_seq = 0
let s:anim_tick = 0

function! vk#state#queue_event(ev) abort
  if len(s:queued_events) >= 12
    if get(a:ev, 'tier', 1) >= get(s:queued_events[-1], 'tier', 1)
      let s:queued_events[-1] = a:ev
    endif
    return
  endif
  call add(s:queued_events, a:ev)
endfunction

function! vk#state#queued_count() abort
  return len(s:queued_events)
endfunction

function! vk#state#anim_tick() abort
  return s:anim_tick
endfunction

function! s:acquire_lock(lock_dir) abort
  let l:attempts = 0
  while l:attempts < 15
    try
      call mkdir(a:lock_dir, '', 0700)
      return 1
    catch /^Vim\%((\a\+)\)\=:E739/
      let l:mtime = getftime(a:lock_dir)
      if l:mtime > 0 && (localtime() - l:mtime) > 3
        silent! call delete(a:lock_dir, 'rf')
      else
        sleep 10m
      endif
    catch
      return 0
    endtry
    let l:attempts += 1
  endwhile
  return 0
endfunction

function! s:release_lock(lock_dir) abort
  silent! call delete(a:lock_dir, 'rf')
endfunction

function! s:read_state(path, profile, now) abort
  if !filereadable(a:path)
    return {'exists': 0, 'state': vk#engine#new_state(a:profile, a:now)}
  endif
  try
    let l:lines = readfile(a:path)
    if empty(l:lines)
      return {'exists': 0, 'state': vk#engine#new_state(a:profile, a:now)}
    endif
    let l:dec = json_decode(join(l:lines, "\n"))
    if type(l:dec) != v:t_dict
      return {'exists': 0, 'state': vk#engine#new_state(a:profile, a:now)}
    endif
    return {'exists': 1, 'state': vk#engine#normalize(l:dec, a:profile, a:now)}
  catch
    return {'exists': 0, 'state': vk#engine#new_state(a:profile, a:now)}
  endtry
endfunction

function! s:write_atomic(path, state) abort
  let s:write_seq += 1
  let l:tmp = a:path . '.tmp.' . getpid() . '.' . s:write_seq
  let l:json = json_encode(a:state)
  call writefile([l:json], l:tmp)
  if rename(l:tmp, a:path) != 0
    call writefile([l:json], a:path)
    silent! call delete(l:tmp)
  endif
endfunction

function! s:transact(opts) abort
  let l:profile = vk#config#get_profile()
  call vk#config#ensure_profile_dir(l:profile)
  let l:path = vk#config#state_file(l:profile)
  let l:lock_dir = vk#config#lock_dir(l:profile)
  let l:now = get(a:opts, 'now', localtime())
  let l:cmd = get(a:opts, 'cmd', '')
  let l:arg = get(a:opts, 'arg', '')
  let l:force_write = get(a:opts, 'force_write', 0)

  if !s:acquire_lock(l:lock_dir)
    let l:r = s:read_state(l:path, l:profile, l:now)
    let s:cached_state = l:r.state
    return {'state': s:cached_state, 'result': {'ok': 0, 'msg': 'Busy syncing with another Vim session.'}}
  endif

  let l:res = {'ok': 1, 'msg': ''}
  try
    let l:r = s:read_state(l:path, l:profile, l:now)
    let l:st = l:r.state
    let l:dirty = !l:r.exists || l:force_write

    if vk#engine#tick(l:st, l:now)
      let l:dirty = 1
    endif

    if !empty(s:queued_events)
      let l:evs = copy(s:queued_events)
      let s:queued_events = []
      for l:ev in l:evs
        if vk#engine#apply_player_event(l:st, l:ev, l:now)
          let l:dirty = 1
        endif
      endfor
    endif

    if l:cmd ==# 'fighter'
      let l:res = vk#engine#select_fighter(l:st, l:arg, l:now)
      if get(l:res, 'ok', 0)
        let l:dirty = 1
      endif
    elseif l:cmd ==# 'opponent'
      let l:res = vk#engine#select_opponent(l:st, l:arg, l:now)
      if get(l:res, 'ok', 0)
        let l:dirty = 1
      endif
    elseif l:cmd ==# 'reset'
      let l:res = vk#engine#reset_match(l:st, l:now)
      let l:dirty = 1
    endif

    if l:dirty
      let l:st.revision = get(l:st, 'revision', 0) + 1
      let l:st.updated_at = l:now
      call s:write_atomic(l:path, l:st)
    endif

    let s:cached_state = l:st
  finally
    call s:release_lock(l:lock_dir)
  endtry

  return {'state': s:cached_state, 'result': l:res}
endfunction

function! vk#state#sync(...) abort
  let l:force = a:0 > 0 ? a:1 : 0
  let l:now = a:0 > 1 && a:2 > 0 ? a:2 : localtime()
  let l:profile = vk#config#get_profile()
  let l:path = vk#config#state_file(l:profile)

  if l:force || !empty(s:queued_events) || !filereadable(l:path)
    return s:transact({'now': l:now, 'force_write': !filereadable(l:path)}).state
  endif

  let l:r = s:read_state(l:path, l:profile, l:now)
  let l:st = l:r.state

  if !empty(s:cached_state) && get(l:st, 'revision', 0) == get(s:cached_state, 'revision', -1)
    let l:st.p1.anim_step = get(s:cached_state.p1, 'anim_step', 0)
    let l:st.p2.anim_step = get(s:cached_state.p2, 'anim_step', 0)
    let l:st.projectile.step = get(s:cached_state.projectile, 'step', 0)
  endif
  let s:cached_state = l:st

  let l:needs_tick = (l:now - l:st.last_tick_at) >= 1
        \ || (l:st.phase ==# 'finish_him' && l:now >= l:st.phase_until)
        \ || (l:st.phase ==# 'fatality')
        \ || (get(l:st.projectile, 'active', 0) && l:st.projectile.until > 0 && l:now >= l:st.projectile.until)
        \ || (l:st.p1.pose !=# 'idle' && l:st.p1.pose_until > 0 && l:now >= l:st.p1.pose_until)
        \ || (l:st.p2.pose !=# 'idle' && l:st.p2.pose_until > 0 && l:now >= l:st.p2.pose_until)

  if l:needs_tick
    return s:transact({'now': l:now}).state
  endif
  return s:cached_state
endfunction

function! vk#state#get() abort
  if empty(s:cached_state) || get(s:cached_state, 'profile', '') !=# vk#config#get_profile()
    return vk#state#sync(0)
  endif
  return s:cached_state
endfunction

function! vk#state#flush(...) abort
  let l:now = a:0 > 0 && a:1 > 0 ? a:1 : localtime()
  if !empty(s:queued_events) || empty(s:cached_state)
    return s:transact({'now': l:now}).state
  endif
  return s:cached_state
endfunction

function! vk#state#select_fighter(target) abort
  return s:transact({'cmd': 'fighter', 'arg': a:target}).result
endfunction

function! vk#state#select_opponent(target) abort
  return s:transact({'cmd': 'opponent', 'arg': a:target}).result
endfunction

function! vk#state#reset_match() abort
  return s:transact({'cmd': 'reset'}).result
endfunction

function! vk#state#switch_profile(new_profile) abort
  if !empty(s:cached_state) && !empty(s:queued_events)
    call vk#state#flush()
  endif
  call vk#config#set_profile(a:new_profile)
  let s:cached_state = {}
  return vk#state#sync(1)
endfunction

function! s:on_timer(tid) abort
  try
    let s:anim_tick += 1
    call vk#tracker#flush_typing_burst()
    if !empty(s:queued_events) || (s:anim_tick % 4) == 0 || empty(s:cached_state)
      call vk#state#sync(0)
    elseif !empty(s:cached_state)
      call vk#engine#step_animation(s:cached_state)
    endif
    if vk#window#is_open()
      call vk#window#render()
    endif
  catch
  endtry
endfunction

function! vk#state#start_timer() abort
  if !has('timers') || s:timer_id != -1
    return
  endif
  let l:ms = max([80, vk#config#get('tick_ms')])
  let s:timer_id = timer_start(l:ms, function('s:on_timer'), {'repeat': -1})
endfunction

function! vk#state#stop_timer() abort
  if s:timer_id != -1
    silent! call timer_stop(s:timer_id)
    let s:timer_id = -1
  endif
endfunction
