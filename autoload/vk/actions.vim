" autoload/vk/actions.vim - Player commands for VK (VimKombat)
if exists('g:loaded_vk_actions')
  finish
endif
let g:loaded_vk_actions = 1

function! s:notify(msg, is_err) abort
  if a:is_err
    echohl WarningMsg
    echomsg '[VK] ' . a:msg
    echohl None
  elseif vk#config#get('notify_events')
    echomsg '[VK] ' . a:msg
  endif
endfunction

function! vk#actions#fighter(...) abort
  let l:target = a:0 > 0 ? trim(a:1) : ''
  let l:res = vk#state#select_fighter(l:target)
  call vk#window#render()
  if !empty(get(l:res, 'msg', ''))
    call s:notify(l:res.msg, !get(l:res, 'ok', 1))
  endif
  return l:res
endfunction

function! vk#actions#opponent(...) abort
  let l:target = a:0 > 0 ? trim(a:1) : ''
  let l:res = vk#state#select_opponent(l:target)
  call vk#window#render()
  if !empty(get(l:res, 'msg', ''))
    call s:notify(l:res.msg, !get(l:res, 'ok', 1))
  endif
  return l:res
endfunction

function! vk#actions#roster() abort
  let l:st = vk#state#sync(0)
  echohl Title
  echo '=== VK (VimKombat) — MK I & II Roster (14 Fighters) ==='
  echohl None
  for l:fid in vk#fighters#all_ids()
    let l:f = vk#fighters#get(l:fid)
    let l:w = get(l:st.wins.by_fighter, l:fid, 0)
    let l:mark = (l:fid ==# l:st.p1.id) ? ' [YOU]' : ((l:fid ==# l:st.p2.id) ? ' [AI]' : '')
    echo printf('  %-11s [%-3s] %-9s — %-22s | Fatality: %-24s | Wins: %d%s',
          \ l:fid, l:f.game, l:f.name, l:f.title, l:f.fatality.name, l:w, l:mark)
  endfor
endfunction

function! vk#actions#reset(...) abort
  let l:force = a:0 > 0 && a:1
  if !l:force
    let l:choice = confirm('Reset VK (VimKombat) win count and start Round 1 on profile "' . vk#config#get_profile() . '"?', "&Yes\n&No", 2)
    if l:choice != 1
      return {'ok': 0, 'msg': 'Reset cancelled.'}
    endif
  endif
  let l:res = vk#state#reset_match()
  call vk#window#render()
  call s:notify(l:res.msg, 0)
  return l:res
endfunction

function! vk#actions#profile(...) abort
  if a:0 == 0 || empty(trim(a:1))
    let l:cur = vk#config#get_profile()
    let l:all = vk#config#list_profiles()
    echo '[VK] Active profile: ' . l:cur . ' (' . vk#config#state_file() . ')'
    echo '[VK] Available profiles: ' . join(l:all, ', ')
    return l:cur
  endif
  let l:target = vk#config#sanitize_profile(a:1)
  call vk#state#switch_profile(l:target)
  call vk#window#render()
  echomsg '[VK] Switched to profile "' . l:target . '"'
  return l:target
endfunction

function! vk#actions#profile_prompt() abort
  let l:all = vk#config#list_profiles()
  let l:cur = vk#config#get_profile()
  let l:name = input('[VK] Profile (' . join(l:all, ', ') . ') [' . l:cur . ']: ')
  if empty(trim(l:name))
    return l:cur
  endif
  return vk#actions#profile(l:name)
endfunction

function! vk#actions#status() abort
  let l:st = vk#state#sync(0)
  let l:p1 = vk#fighters#get(l:st.p1.id)
  let l:p2 = vk#fighters#get(l:st.p2.id)
  echohl Title
  echo '=== VK (VimKombat) Status [' . l:st.profile . '] ==='
  echohl None
  echo 'Match:   ' . l:p1.name . ' (' . l:p1.game . ', ' . l:st.p1.hp . ' HP) vs ' . l:p2.name . ' (' . l:p2.game . ', ' . l:st.p2.hp . ' HP) | Round ' . l:st.round
  echo 'Wins:    You ' . l:st.wins.player . ' | AI ' . l:st.wins.ai . ' | Fatalities ' . get(l:st.wins, 'fatalities', 0) . ' | Streak ' . l:st.wins.streak . ' (Best ' . l:st.wins.best_streak . ')'
  echo 'Meters:  Super ' . l:st.p1.super_meter . '% | Typing Hype ' . l:st.aggression . '% | Best Combo ' . l:st.combo.best . ' hits'
  echo 'Moves:   Punches ' . l:st.stats.punches . ' | Kicks ' . l:st.stats.kicks . ' | Combos ' . l:st.stats.combos . ' | Specials ' . l:st.stats.specials . ' | Supers ' . l:st.stats.supers . ' | Spam Blocked ' . l:st.stats.blocked_spam
  echo 'State:   ' . vk#config#state_file()
endfunction
