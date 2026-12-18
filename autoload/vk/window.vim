" autoload/vk/window.vim - Horizontal-only VK (VimKombat) arena & 14-fighter multicolor renderer
if exists('g:loaded_vk_window')
  finish
endif
let g:loaded_vk_window = 1

let s:bufnr = -1
let s:show_help = 0
let s:enforcing = 0
let s:props_ready = 0
let s:target_height = 0
let s:BUF_NAME = '__VimKombat__'

function! vk#window#bufnr() abort
  if s:bufnr != -1 && bufexists(s:bufnr)
    return s:bufnr
  endif
  let l:existing = bufnr('^' . s:BUF_NAME . '$')
  if l:existing != -1
    let s:bufnr = l:existing
    return s:bufnr
  endif
  return -1
endfunction

function! vk#window#winid() abort
  let l:bnr = vk#window#bufnr()
  if l:bnr == -1
    return -1
  endif
  let l:cur = bufwinid(l:bnr)
  if l:cur != -1
    return l:cur
  endif
  let l:wins = win_findbuf(l:bnr)
  return empty(l:wins) ? -1 : l:wins[0]
endfunction

function! vk#window#is_open() abort
  return vk#window#winid() != -1
endfunction

function! s:find_parent_layout(node, wid, parent_type) abort
  if type(a:node) != v:t_list || len(a:node) < 2
    return ''
  endif
  if a:node[0] ==# 'leaf'
    return a:node[1] == a:wid ? a:parent_type : ''
  endif
  for l:child in a:node[1]
    let l:found = s:find_parent_layout(l:child, a:wid, a:node[0])
    if !empty(l:found)
      return l:found
    endif
  endfor
  return ''
endfunction

function! vk#window#is_vertical_split(...) abort
  let l:wid = a:0 > 0 ? a:1 : vk#window#winid()
  if l:wid == -1 || win_id2win(l:wid) <= 0
    return 0
  endif
  if winnr('$') <= 1
    return 0
  endif
  return s:find_parent_layout(winlayout(), l:wid, '') ==# 'row' ? 1 : 0
endfunction

function! vk#window#enforce_horizontal() abort
  if s:enforcing
    return 0
  endif
  let l:wid = vk#window#winid()
  if l:wid == -1 || win_id2win(l:wid) <= 0
    return 0
  endif

  let l:is_vert = vk#config#get('force_horizontal') && vk#window#is_vertical_split(l:wid)
  let l:max_h = vk#config#get('max_height')
  let l:min_h = vk#config#get('min_height')
  let l:cur_h = winheight(l:wid)
  let l:too_tall = (winnr('$') > 1 && l:cur_h > l:max_h)

  if !l:is_vert && !l:too_tall
    if l:cur_h >= l:min_h && l:cur_h <= l:max_h
      let s:target_height = l:cur_h
    endif
    return 0
  endif

  let s:enforcing = 1
  let l:prev_win = win_getid()
  try
    call win_gotoid(l:wid)
    if l:is_vert
      wincmd J
    endif
    let l:h = s:target_height > 0 ? s:target_height : vk#config#get('window_height')
    let l:h = max([l:min_h, min([l:max_h, l:h])])
    execute 'resize ' . l:h
    setlocal winfixheight
    if l:prev_win != l:wid && win_id2win(l:prev_win) > 0
      call win_gotoid(l:prev_win)
    endif
  finally
    let s:enforcing = 0
  endtry
  return 1
endfunction

function! s:setup_highlights() abort
  highlight default VKNinjaSuit    ctermfg=242 guifg=#707070
  highlight default VKSkin         ctermfg=216 guifg=#ffaf87
  highlight default VKEyes         ctermfg=231 guifg=#ffffff
  highlight default VKSpark        ctermfg=226 guifg=#ffff00
  highlight default VKIceX         ctermfg=51  guifg=#00ffff
  highlight default VKIceY         ctermfg=231 guifg=#e8ffff
  highlight default VKAcidX        ctermfg=40  guifg=#00d700
  highlight default VKAcidY        ctermfg=118 guifg=#87ff00
  highlight default VKSoulX        ctermfg=48  guifg=#00ff87
  highlight default VKSoulY        ctermfg=231 guifg=#e8ffee
  highlight default VKHealthHigh   ctermfg=46  guifg=#00e676
  highlight default VKHealthMid    ctermfg=220 guifg=#ffd740
  highlight default VKHealthLow    ctermfg=196 guifg=#ff1744
  highlight default VKSuperBar     ctermfg=141 guifg=#b388ff
  highlight default VKWinBar       ctermfg=220 guifg=#ffd700 cterm=bold gui=bold
  highlight default VKBanner       ctermfg=226 guifg=#ffee58 cterm=bold gui=bold
  highlight default VKFatality     ctermfg=196 guifg=#ff1744 cterm=bold gui=bold
  highlight default VKSpamWarn     ctermfg=196 guifg=#ff5252 cterm=bold gui=bold

  " Dynamically create per-fighter color groups for all 14 MKI & MKII fighters!
  for l:fid in vk#fighters#all_ids()
    let l:p = vk#fighters#get(l:fid).palette
    execute printf('highlight default VK_%s_c ctermfg=%d guifg=%s', l:fid, l:p[0], l:p[1])
    execute printf('highlight default VK_%s_x ctermfg=%d guifg=%s', l:fid, l:p[2], l:p[3])
    execute printf('highlight default VK_%s_y ctermfg=%d guifg=%s', l:fid, l:p[4], l:p[5])
  endfor

  if has('textprop') && !s:props_ready
    let l:static_types = [
          \ ['vk_suit', 'VKNinjaSuit'],
          \ ['vk_skin', 'VKSkin'],
          \ ['vk_eyes', 'VKEyes'],
          \ ['vk_spark', 'VKSpark'],
          \ ['vk_ice_x', 'VKIceX'],
          \ ['vk_ice_y', 'VKIceY'],
          \ ['vk_acid_x', 'VKAcidX'],
          \ ['vk_acid_y', 'VKAcidY'],
          \ ['vk_soul_x', 'VKSoulX'],
          \ ['vk_soul_y', 'VKSoulY'],
          \ ['vk_hp_hi', 'VKHealthHigh'],
          \ ['vk_hp_md', 'VKHealthMid'],
          \ ['vk_hp_lo', 'VKHealthLow'],
          \ ['vk_super', 'VKSuperBar'],
          \ ['vk_win', 'VKWinBar'],
          \ ['vk_banner', 'VKBanner'],
          \ ['vk_fatality', 'VKFatality'],
          \ ['vk_warn', 'VKSpamWarn'],
          \ ]
    for [l:pname, l:hl] in l:static_types
      if empty(prop_type_get(l:pname))
        call prop_type_add(l:pname, {'highlight': l:hl})
      endif
    endfor

    for l:fid in vk#fighters#all_ids()
      for l:ch in ['c', 'x', 'y']
        let l:tp = 'vk_' . l:fid . '_' . l:ch
        if empty(prop_type_get(l:tp))
          call prop_type_add(l:tp, {'highlight': 'VK_' . l:fid . '_' . l:ch})
        endif
      endfor
    endfor
    let s:props_ready = 1
  endif
endfunction

function! s:setup_buffer(bnr) abort
  call setbufvar(a:bnr, 'vk_buffer', 1)
  call setbufvar(a:bnr, '&buftype', 'nofile')
  call setbufvar(a:bnr, '&bufhidden', 'hide')
  call setbufvar(a:bnr, '&swapfile', 0)
  call setbufvar(a:bnr, '&buflisted', 0)
  call setbufvar(a:bnr, '&modifiable', 0)
  call setbufvar(a:bnr, '&filetype', 'vk')
endfunction

function! s:setup_window_options() abort
  setlocal nonumber norelativenumber nowrap nolist
  setlocal signcolumn=no foldcolumn=0 colorcolumn=
  setlocal nocursorline nocursorcolumn nospell
  setlocal winfixheight nowinfixwidth
  setlocal statusline=%!vk#window#statusline()
endfunction

function! s:setup_keymaps() abort
  nnoremap <silent> <buffer> s :call vk#actions#fighter('')<CR>
  nnoremap <silent> <buffer> o :call vk#actions#opponent('')<CR>
  nnoremap <silent> <buffer> R :call vk#actions#roster()<CR>
  nnoremap <silent> <buffer> r :call vk#actions#reset(0)<CR>
  nnoremap <silent> <buffer> i :call vk#actions#status()<CR>
  nnoremap <silent> <buffer> p :call vk#actions#profile_prompt()<CR>
  nnoremap <silent> <buffer> ? :call vk#window#toggle_help()<CR>
  nnoremap <silent> <buffer> q :call vk#window#close()<CR>
  if vk#config#get('force_horizontal')
    nnoremap <silent> <buffer> <C-w>H :echomsg '[VK] VimKombat arena is horizontal-only (use Ctrl-W J / K).'<CR>
    nnoremap <silent> <buffer> <C-w>L :echomsg '[VK] VimKombat arena is horizontal-only (use Ctrl-W J / K).'<CR>
  endif
endfunction

function! vk#window#statusline() abort
  let l:st = vk#state#get()
  let l:p1 = vk#fighters#get(l:st.p1.id).name
  let l:p2 = vk#fighters#get(l:st.p2.id).name
  return ' VK (VimKombat) [' . l:st.profile . '] ' . l:p1 . ' vs ' . l:p2 . ' %= R' . l:st.round . ' | YOU:' . l:st.wins.player . ' AI:' . l:st.wins.ai . ' '
endfunction

function! vk#window#open(...) abort
  let l:keep_focus = a:0 > 0 ? a:1 : 1
  let l:prev_win = win_getid()
  let l:existing = vk#window#winid()

  if l:existing != -1
    call vk#window#enforce_horizontal()
    if !l:keep_focus
      call win_gotoid(l:existing)
    endif
    call vk#state#start_timer()
    call vk#window#render()
    return l:existing
  endif

  let l:pos_cmd = vk#config#get('window_position')
  if empty(l:pos_cmd) || (vk#config#get('force_horizontal') && l:pos_cmd =~? 'vsplit\|vnew')
    let l:pos_cmd = 'botright split'
  endif

  let l:bnr = vk#window#bufnr()
  if l:bnr != -1
    execute l:pos_cmd
    execute 'silent buffer ' . l:bnr
  else
    execute l:pos_cmd . ' ' . fnameescape(s:BUF_NAME)
    let s:bufnr = bufnr('%')
    call s:setup_buffer(s:bufnr)
  endif

  let l:h = max([vk#config#get('min_height'), min([vk#config#get('max_height'), vk#config#get('window_height')])])
  let s:target_height = l:h
  execute 'resize ' . l:h

  call s:setup_highlights()
  call s:setup_window_options()
  call s:setup_keymaps()

  let l:vk_win = win_getid()
  if winnr('$') > 1
    let s:had_other_windows = 1
  endif
  call vk#state#sync(0)
  call vk#state#start_timer()
  call vk#window#render()

  if l:keep_focus && l:prev_win != l:vk_win && win_id2win(l:prev_win) > 0
    call win_gotoid(l:prev_win)
  endif
  return l:vk_win
endfunction

function! vk#window#close() abort
  let l:bnr = vk#window#bufnr()
  if l:bnr == -1
    return 0
  endif
  let l:wins = win_findbuf(l:bnr)
  if empty(l:wins)
    return 0
  endif
  for l:wid in l:wins
    let l:wnr = win_id2win(l:wid)
    if l:wnr > 0
      if winnr('$') == 1
        silent! quit
      else
        execute l:wnr . 'wincmd c'
      endif
    endif
  endfor
  return 1
endfunction

function! vk#window#toggle() abort
  if vk#window#is_open()
    return vk#window#close()
  endif
  return vk#window#open(1)
endfunction

function! vk#window#toggle_help() abort
  let s:show_help = !s:show_help
  call vk#window#render()
endfunction

function! vk#window#on_enter() abort
  if vk#config#get('auto_close_last_win') && winnr('$') == 1 && tabpagenr('$') == 1
    if getbufvar('%', 'vk_buffer', 0) == 1 && get(s:, 'had_other_windows', 0)
      let s:had_other_windows = 0
      quit
      return
    endif
  elseif winnr('$') > 1
    let s:had_other_windows = 1
  endif
  call vk#window#enforce_horizontal()
  call vk#window#render()
endfunction

function! vk#window#on_resized() abort
  if !vk#window#is_open()
    return
  endif
  call vk#window#enforce_horizontal()
  call vk#window#render()
endfunction

" ---------- Rendering helpers ----------

function! s:clip(str, maxw) abort
  if a:maxw <= 0
    return ''
  endif
  if strdisplaywidth(a:str) <= a:maxw
    return a:str
  endif
  let l:out = ''
  let l:w = 0
  for l:c in split(a:str, '\zs')
    let l:cw = strdisplaywidth(l:c)
    if l:w + l:cw > a:maxw
      break
    endif
    let l:out .= l:c
    let l:w += l:cw
  endfor
  return l:out
endfunction

function! s:pad(str, width) abort
  let l:s = s:clip(a:str, a:width)
  let l:rem = a:width - strdisplaywidth(l:s)
  return l:rem > 0 ? l:s . repeat(' ', l:rem) : l:s
endfunction

function! s:center(str, width) abort
  let l:s = s:clip(a:str, a:width)
  let l:sw = strdisplaywidth(l:s)
  if l:sw >= a:width
    return l:s
  endif
  let l:left = (a:width - l:sw) / 2
  let l:right = a:width - l:sw - l:left
  return repeat(' ', l:left) . l:s . repeat(' ', l:right)
endfunction

function! s:bar(val, maxv, width, rev) abort
  let l:u = vk#config#get('use_unicode')
  let l:full = l:u ? '█' : '#'
  let l:empty = l:u ? '░' : '-'
  let l:w = max([4, a:width])
  let l:f = a:maxv > 0 ? (a:val * l:w) / a:maxv : 0
  let l:f = max([0, min([l:w, l:f])])
  return a:rev ? (repeat(l:empty, l:w - l:f) . repeat(l:full, l:f)) : (repeat(l:full, l:f) . repeat(l:empty, l:w - l:f))
endfunction

function! s:tag_to_prop(tag, p1_id, p2_id) abort
  if empty(a:tag)
    return ''
  elseif a:tag ==# 'D'
    return 'vk_suit'
  elseif a:tag ==# 'S'
    return 'vk_skin'
  elseif a:tag ==# 'E'
    return 'vk_eyes'
  elseif a:tag =~# '^FX_'
    return 'vk_spark'
  elseif a:tag =~# '^ICE_'
    return 'vk_ice_' . tolower(a:tag[4])
  elseif a:tag =~# '^ACID_'
    return 'vk_acid_' . tolower(a:tag[5])
  elseif a:tag =~# '^SOUL_'
    return 'vk_soul_' . tolower(a:tag[5])
  elseif a:tag =~# '^P1_'
    return 'vk_' . a:p1_id . '_' . tolower(a:tag[3])
  elseif a:tag =~# '^P2_'
    return 'vk_' . a:p2_id . '_' . tolower(a:tag[3])
  endif
  return ''
endfunction

function! s:hp_prop(hp) abort
  if a:hp >= 55
    return 'vk_hp_hi'
  elseif a:hp >= 25
    return 'vk_hp_md'
  endif
  return 'vk_hp_lo'
endfunction

function! s:render_help(width) abort
  let l:w = max([40, a:width])
  let l:lines = [
        \ s:center('=== VK (VimKombat) — MK I & II CODING ARENA ===', l:w),
        \ s:pad(' Moves scale with Vim command complexity:', l:w),
        \ s:pad('  [T1] h/j/k/l       -> Punch/Kick (strict anti-spam!)  [T2] w/b/edits -> Combo', l:w),
        \ s:pad('  [T3] gg/G/{}/y/d/c -> Signature Special 1             [T4] :Ex/rapid -> Special 2', l:w),
        \ s:pad('  [T5] :w / :s/// / 100% Super -> SUPER FINISHER!       Every KO triggers FATALITY!', l:w),
        \ s:pad(' Roster (14): subzero scorpion liukang raiden johnnycage sonya kano', l:w),
        \ s:pad('              kunglao kitana mileena jax baraka reptile shangtsung', l:w),
        \ s:pad(' Keys: [s]next fighter [o]next foe [R]roster [r]eset [i]nfo [p]rofile [?]back [q]hide', l:w),
        \ ]
  return {'lines': l:lines, 'props': []}
endfunction

function! vk#window#build_frame(st, width, height, tick) abort
  let l:w = max([44, a:width])
  if s:show_help
    return s:render_help(l:w)
  endif

  let l:p1f = vk#fighters#get(a:st.p1.id)
  let l:p2f = vk#fighters#get(a:st.p2.id)
  let l:props = []
  let l:lines = []

  " Row 1: Arcade Health Bars
  let l:center_txt = ' R' . a:st.round . ' '
  let l:side_avail = max([18, (l:w - strdisplaywidth(l:center_txt)) / 2])
  let l:bar_w = max([8, min([24, l:side_avail - 16])])

  let l:p1_bar = s:bar(a:st.p1.hp, a:st.p1.max_hp, l:bar_w, 0)
  let l:p2_bar = s:bar(a:st.p2.hp, a:st.p2.max_hp, l:bar_w, 1)
  let l:left_hud = printf(' %-8s [%s] %3d', l:p1f.name, l:p1_bar, a:st.p1.hp)
  let l:right_hud = printf('%3d [%s] %8s ', a:st.p2.hp, l:p2_bar, l:p2f.name)
  let l:mid_pad = max([1, l:w - strdisplaywidth(l:left_hud) - strdisplaywidth(l:right_hud) - strdisplaywidth(l:center_txt)])
  let l:lp = l:mid_pad / 2
  let l:rp = l:mid_pad - l:lp
  let l:row1 = s:pad(l:left_hud . repeat(' ', l:lp) . l:center_txt . repeat(' ', l:rp) . l:right_hud, l:w)
  call add(l:lines, l:row1)

  let l:p1_bstart = stridx(l:row1, '[') + 2
  call add(l:props, {'lnum': 1, 'col': l:p1_bstart, 'len': strlen(l:p1_bar), 'type': s:hp_prop(a:st.p1.hp)})
  let l:p2_bstart = strridx(l:row1, '[') + 2
  call add(l:props, {'lnum': 1, 'col': l:p2_bstart, 'len': strlen(l:p2_bar), 'type': s:hp_prop(a:st.p2.hp)})

  " Row 2: Super Meter, Typing Aggression, Combo & Anti-Spam / Fatality status
  let l:sup_bar = s:bar(a:st.p1.super_meter, 100, 8, 0)
  let l:agg_bar = s:bar(a:st.aggression, 100, 6, 0)
  let l:combo_str = a:st.combo.hits >= 2 ? ('COMBO:' . a:st.combo.hits . ' HIT') : 'COMBO:0'
  if a:st.phase ==# 'finish_him'
    let l:cd_str = '[FINISH HIM!]'
  elseif a:st.phase ==# 'fatality'
    let l:cd_str = '[FATALITY!]'
  elseif a:st.cooldowns.basic_blocked
    let l:cd_str = '[SPAM BLOCKED!]'
  elseif a:st.p1.super_meter >= 100
    let l:cd_str = '[SUPER READY!]'
  else
    let l:cd_str = '[FLOW OK]'
  endif
  let l:row2 = s:pad(' SUPER:[' . l:sup_bar . '] ' . printf('%3d%%', a:st.p1.super_meter)
        \ . '  HYPE:[' . l:agg_bar . ']  ' . l:combo_str . '  ' . l:cd_str, l:w)
  call add(l:lines, l:row2)
  let l:spos = stridx(l:row2, '[') + 2
  call add(l:props, {'lnum': 2, 'col': l:spos, 'len': strlen(l:sup_bar), 'type': 'vk_super'})
  if a:st.phase ==# 'finish_him' || a:st.phase ==# 'fatality'
    let l:fpos = stridx(l:row2, l:cd_str)
    if l:fpos >= 0
      call add(l:props, {'lnum': 2, 'col': l:fpos + 1, 'len': strlen(l:cd_str), 'type': 'vk_fatality'})
    endif
  elseif a:st.cooldowns.basic_blocked
    let l:wpos = stridx(l:row2, '[SPAM BLOCKED!]')
    if l:wpos >= 0
      call add(l:props, {'lnum': 2, 'col': l:wpos + 1, 'len': strlen('[SPAM BLOCKED!]'), 'type': 'vk_warn'})
    endif
  endif

  " Rows 3..10: Multi-color horizontal Puzzle Fighter chibi arena
  let l:stage_w = max([36, l:w - 2])
  let l:canvas = vk#fighters#compose_stage(a:st, l:stage_w, a:tick)
  let l:rendered = vk#fighters#render_halfblocks(l:canvas)
  let l:stage_start_lnum = len(l:lines) + 1

  let l:max_stage_rows = max([4, min([8, a:height - 4])])
  let l:skip_top = max([0, 8 - l:max_stage_rows])
  let l:shown = 0
  for l:ri in range(l:skip_top, min([len(l:rendered.lines) - 1, l:skip_top + l:max_stage_rows - 1]))
    let l:line_str = ' ' . l:rendered.lines[l:ri] . ' '
    let l:lnum = l:stage_start_lnum + l:shown
    call add(l:lines, s:pad(l:line_str, l:w))

    let l:tags = l:rendered.colors[l:ri]
    let l:chars = split(l:rendered.lines[l:ri], '\zs')
    let l:byte_col = 2
    let l:run_type = ''
    let l:run_start = l:byte_col
    let l:run_len = 0
    for l:ci in range(len(l:chars))
      let l:clen = strlen(l:chars[l:ci])
      let l:ptype = l:ci < len(l:tags) ? s:tag_to_prop(l:tags[l:ci], a:st.p1.id, a:st.p2.id) : ''
      if l:ptype ==# l:run_type
        let l:run_len += l:clen
      else
        if !empty(l:run_type) && l:run_len > 0
          call add(l:props, {'lnum': l:lnum, 'col': l:run_start, 'len': l:run_len, 'type': l:run_type})
        endif
        let l:run_type = l:ptype
        let l:run_start = l:byte_col
        let l:run_len = l:clen
      endif
      let l:byte_col += l:clen
    endfor
    if !empty(l:run_type) && l:run_len > 0
      call add(l:props, {'lnum': l:lnum, 'col': l:run_start, 'len': l:run_len, 'type': l:run_type})
    endif
    let l:shown += 1
  endfor

  " Announcer / Move / Fatality Banner row
  let l:banner_lnum = len(l:lines) + 1
  let l:btxt = s:center('>> ' . a:st.banner . ' <<', l:w)
  call add(l:lines, l:btxt)
  let l:btype = (a:st.phase ==# 'finish_him' || a:st.phase ==# 'fatality')
        \ ? 'vk_fatality'
        \ : (a:st.cooldowns.basic_blocked ? 'vk_warn' : 'vk_banner')
  call add(l:props, {'lnum': l:banner_lnum, 'col': 1, 'len': strlen(l:btxt), 'type': l:btype})

  " Bottom Win Counter Scoreboard!
  let l:win_lnum = len(l:lines) + 1
  let l:wtxt = printf(' VK WINS: YOU %d | AI %d | STREAK %d (Best %d) | [s]fighter [o]foe [?]help',
        \ a:st.wins.player, a:st.wins.ai, a:st.wins.streak, a:st.wins.best_streak)
  let l:wline = s:pad(l:wtxt, l:w)
  call add(l:lines, l:wline)
  call add(l:props, {'lnum': l:win_lnum, 'col': 1, 'len': strlen(l:wline), 'type': 'vk_win'})

  return {'lines': l:lines, 'props': l:props}
endfunction

function! vk#window#render(...) abort
  let l:bnr = vk#window#bufnr()
  if l:bnr == -1
    return 0
  endif
  let l:wid = vk#window#winid()
  if l:wid == -1
    return 0
  endif

  call s:setup_highlights()
  let l:st = vk#state#get()
  let l:w = max([44, winwidth(l:wid)])
  let l:h = max([8, winheight(l:wid)])
  let l:tick = a:0 > 0 ? a:1 : vk#state#anim_tick()
  let l:frame = vk#window#build_frame(l:st, l:w, l:h, l:tick)

  call setbufvar(l:bnr, '&modifiable', 1)
  call setbufline(l:bnr, 1, l:frame.lines)
  let l:cur_len = len(getbufline(l:bnr, 1, '$'))
  if l:cur_len > len(l:frame.lines)
    call deletebufline(l:bnr, len(l:frame.lines) + 1, '$')
  endif
  call setbufvar(l:bnr, '&modifiable', 0)

  if has('textprop') && vk#config#get('use_colors')
    call prop_clear(1, len(l:frame.lines), {'bufnr': l:bnr})
    for l:p in l:frame.props
      if l:p.lnum >= 1 && l:p.lnum <= len(l:frame.lines) && l:p.len > 0
        silent! call prop_add(l:p.lnum, l:p.col, {
              \ 'bufnr': l:bnr,
              \ 'length': l:p.len,
              \ 'type': l:p.type,
              \ })
      endif
    endfor
  endif
  return 1
endfunction
