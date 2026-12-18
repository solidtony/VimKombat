" autoload/vk/tracker.vim - Vim command complexity classifier & aggressive anti-spam detector for VK
if exists('g:loaded_vk_tracker')
  finish
endif
let g:loaded_vk_tracker = 1

let s:last_cursor = [0, 0, 0]
let s:last_token = ''
let s:token_streaks = {}
let s:typing_count = 0
let s:typing_unique = {}
let s:typing_last_at = 0
let s:edits_since_save = 0
let s:basic_alt = 0

function! s:is_vk_buf() abort
  return getbufvar('%', 'vk_buffer', 0) == 1
endfunction

function! vk#tracker#reset() abort
  let s:last_token = ''
  let s:token_streaks = {}
  let s:typing_count = 0
  let s:typing_unique = {}
  let s:typing_last_at = 0
  let s:edits_since_save = 0
endfunction

function! vk#tracker#eval_repeat(token, tier, ...) abort
  let l:now = a:0 > 0 && a:1 > 0 ? a:1 : localtime()
  let l:cd = a:tier == 1
        \ ? max([2, vk#config#get('basic_cooldown_sec')])
        \ : max([2, vk#config#get('special_cooldown_sec')])
  let l:entry = get(s:token_streaks, a:token, {'streak': 0, 'last_at': 0})
  let l:dt = l:now - l:entry.last_at

  if l:entry.last_at == 0 || l:dt >= l:cd
    let l:streak = 1
  elseif a:token ==# s:last_token
    let l:streak = l:entry.streak + 1
  else
    let l:decayed = l:entry.streak - max([1, (l:dt * 2) / l:cd])
    let l:streak = max([1, l:decayed + 1])
  endif

  let s:token_streaks[a:token] = {'streak': l:streak, 'last_at': l:now}
  let s:last_token = a:token

  if len(s:token_streaks) > 64
    for l:k in keys(s:token_streaks)
      if (l:now - s:token_streaks[l:k].last_at) >= l:cd
        call remove(s:token_streaks, l:k)
      endif
    endfor
  endif

  if a:tier == 1
    let l:eff = l:streak == 1 ? 100 : (l:streak == 2 ? 35 : 0)
  else
    let l:eff = l:streak <= 2 ? 100 : (l:streak == 3 ? 50 : 20)
  endif

  return {'eff': l:eff, 'streak': l:streak}
endfunction

function! vk#tracker#emit(tier, move, token, label, ...) abort
  let l:keys = a:0 > 0 ? a:1 : 1
  let l:now = a:0 > 1 && a:2 > 0 ? a:2 : localtime()
  let l:rep = vk#tracker#eval_repeat(a:token, a:tier, l:now)
  call vk#state#queue_event({
        \ 'tier': a:tier,
        \ 'move': a:move,
        \ 'eff': l:rep.eff,
        \ 'label': a:label,
        \ 'keys': l:keys,
        \ })
  return l:rep
endfunction

function! vk#tracker#classify_motion(dline, dcol) abort
  let l:adl = abs(a:dline)
  let l:adc = abs(a:dcol)
  if l:adl == 1 && l:adc == 0
    return {'tier': 1, 'move': 'kick', 'token': a:dline > 0 ? 'hjkl:j' : 'hjkl:k', 'label': a:dline > 0 ? 'j' : 'k'}
  elseif l:adl == 0 && l:adc == 1
    return {'tier': 1, 'move': 'punch', 'token': a:dcol > 0 ? 'hjkl:l' : 'hjkl:h', 'label': a:dcol > 0 ? 'l' : 'h'}
  elseif l:adl == 0 && l:adc > 1
    return {'tier': 2, 'move': 'combo', 'token': 'motion:word', 'label': 'word motion'}
  elseif l:adl >= 2 && l:adl <= 5
    return {'tier': 2, 'move': 'combo', 'token': 'motion:shortjump', 'label': 'jump'}
  else
    return {'tier': 3, 'move': 'special_1', 'token': 'motion:bigjump', 'label': 'big motion'}
  endif
endfunction

function! vk#tracker#classify_ex(cmd) abort
  let l:c = trim(a:cmd)
  let l:verb = tolower(matchstr(l:c, '^\s*\zs\a\+'))
  if empty(l:verb)
    let l:verb = 'ex'
  endif
  if l:c =~# '[%|/]' || l:c =~# '^\s*%\?[sg]\>' || strlen(l:c) >= 12
    return {'tier': 5, 'move': 'super', 'token': 'ex:' . l:verb, 'label': ':' . l:c[0:11]}
  endif
  return {'tier': 4, 'move': 'special_2', 'token': 'ex:' . l:verb, 'label': ':' . l:verb}
endfunction

function! vk#tracker#on_insert_char() abort
  if s:is_vk_buf()
    return
  endif
  let l:now = localtime()
  let l:ch = exists('v:char') ? v:char : ''
  let s:edits_since_save += 1

  let l:rep = vk#tracker#eval_repeat('ins:' . l:ch, 1, l:now)
  if l:rep.eff == 0
    call vk#state#queue_event({'tier': 1, 'move': 'punch', 'eff': 0, 'label': 'key spam', 'keys': 1})
    return
  endif

  let s:typing_count += 1
  let s:typing_unique[l:ch] = 1
  let s:typing_last_at = l:now

  let l:uniq = len(s:typing_unique)
  if s:typing_count >= 12 && l:uniq >= 6
    call vk#state#queue_event({'tier': 4, 'move': 'special_2', 'eff': 100, 'label': 'rapid code', 'keys': s:typing_count})
    let s:typing_count = 0
    let s:typing_unique = {}
  elseif s:typing_count >= 6 && l:uniq >= 4
    call vk#state#queue_event({'tier': 3, 'move': 'special_1', 'eff': 100, 'label': 'code burst', 'keys': s:typing_count})
    let s:typing_count = 0
    let s:typing_unique = {}
  endif
endfunction

function! vk#tracker#flush_typing_burst() abort
  if s:typing_count <= 0
    return
  endif
  let l:now = localtime()
  if (l:now - s:typing_last_at) < 1
    return
  endif
  let l:uniq = len(s:typing_unique)
  if s:typing_count >= 4 && l:uniq >= 3
    call vk#state#queue_event({'tier': 2, 'move': 'combo', 'eff': 100, 'label': 'coding', 'keys': s:typing_count})
  else
    let s:basic_alt = !s:basic_alt
    call vk#tracker#emit(1, s:basic_alt ? 'punch' : 'kick', 'ins:trickle', 'typing', s:typing_count, l:now)
  endif
  let s:typing_count = 0
  let s:typing_unique = {}
endfunction

function! vk#tracker#on_insert_leave() abort
  if s:is_vk_buf()
    return
  endif
  call vk#tracker#flush_typing_burst()
endfunction

function! vk#tracker#on_text_changed() abort
  if s:is_vk_buf()
    return
  endif
  let s:edits_since_save += 1
  call vk#tracker#emit(2, 'combo', 'edit:normal', 'edit', 1)
endfunction

function! vk#tracker#on_yank() abort
  if s:is_vk_buf()
    return
  endif
  let l:op = exists('v:event') ? get(v:event, 'operator', 'y') : 'y'
  let l:contents = exists('v:event') ? get(v:event, 'regcontents', []) : []
  let l:substantial = len(l:contents) > 1 || (len(l:contents) == 1 && strlen(l:contents[0]) >= 3)
  if l:op !=# 'y'
    let s:edits_since_save += 1
  endif
  if l:substantial
    call vk#tracker#emit(3, 'special_1', 'op:' . l:op, 'op ' . l:op, 2)
  else
    call vk#tracker#emit(2, 'combo', 'op:' . l:op, 'op ' . l:op, 1)
  endif
endfunction

function! vk#tracker#on_save() abort
  if s:is_vk_buf()
    return
  endif
  if s:edits_since_save > 0
    let s:edits_since_save = 0
    call vk#tracker#emit(5, 'super', 'ex:write', ':w save', 2)
  else
    call vk#state#queue_event({'tier': 1, 'move': 'punch', 'eff': 0, 'label': ':w spam', 'keys': 1})
  endif
  try
    call vk#state#flush()
    if vk#window#is_open()
      call vk#window#render()
    endif
  catch
  endtry
endfunction

function! vk#tracker#on_cmdline_leave() abort
  if s:is_vk_buf()
    return
  endif
  let l:cmd = getcmdline()
  if empty(trim(l:cmd)) || l:cmd =~? '^\s*vk'
    return
  endif
  if l:cmd =~? '^\s*w\s*$'
    return
  endif
  let l:cls = vk#tracker#classify_ex(l:cmd)
  call vk#tracker#emit(l:cls.tier, l:cls.move, l:cls.token, l:cls.label, 2)
endfunction

function! vk#tracker#on_cursor_moved() abort
  if s:is_vk_buf()
    return
  endif
  let l:bnr = bufnr('%')
  let l:ln = line('.')
  let l:col = col('.')
  let l:pos = [l:bnr, l:ln, l:col]
  if l:pos == s:last_cursor
    return
  endif
  if l:bnr == s:last_cursor[0] && s:last_cursor[1] > 0
    let l:cls = vk#tracker#classify_motion(l:ln - s:last_cursor[1], l:col - s:last_cursor[2])
    call vk#tracker#emit(l:cls.tier, l:cls.move, l:cls.token, l:cls.label, 1)
  endif
  let s:last_cursor = l:pos
endfunction

function! vk#tracker#on_win_enter() abort
  if s:is_vk_buf()
    call vk#window#on_enter()
    return
  endif
  call vk#tracker#emit(3, 'special_1', 'motion:win', 'Ctrl-W', 1)
endfunction

function! vk#tracker#on_focus_gained() abort
  try
    call vk#state#sync(0)
    if vk#window#is_open()
      call vk#window#render()
    endif
  catch
  endtry
endfunction

function! vk#tracker#on_focus_lost() abort
  try
    call vk#tracker#flush_typing_burst()
    call vk#state#flush()
  catch
  endtry
endfunction

function! vk#tracker#on_vim_leave() abort
  try
    call vk#state#stop_timer()
    call vk#tracker#flush_typing_burst()
    call vk#state#flush()
  catch
  endtry
endfunction
