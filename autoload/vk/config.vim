" autoload/vk/config.vim - Configuration and profile storage for VK (VimKombat)
if exists('g:loaded_vk_config')
  finish
endif
let g:loaded_vk_config = 1

let s:active_profile = ''

function! vk#config#defaults() abort
  return {
        \ 'profile': 'default',
        \ 'data_dir': '',
        \ 'auto_open': 0,
        \ 'player_fighter': 'subzero',
        \ 'ai_fighter': 'random',
        \ 'window_position': 'botright split',
        \ 'window_height': 13,
        \ 'min_height': 8,
        \ 'max_height': 18,
        \ 'force_horizontal': 1,
        \ 'auto_close_last_win': 1,
        \ 'tick_ms': 120,
        \ 'basic_cooldown_sec': 6,
        \ 'special_cooldown_sec': 4,
        \ 'super_cooldown_sec': 8,
        \ 'ai_aggression': 'normal',
        \ 'use_unicode': 1,
        \ 'use_colors': 1,
        \ 'notify_events': 0,
        \ }
endfunction

function! vk#config#get(key) abort
  let l:defaults = vk#config#defaults()
  let l:gname = 'vk_' . a:key
  if exists('g:' . l:gname)
    return g:[l:gname]
  endif
  return get(l:defaults, a:key, 0)
endfunction

function! vk#config#sanitize_profile(name) abort
  let l:raw = type(a:name) == v:t_string ? trim(a:name) : trim(string(a:name))
  let l:clean = substitute(l:raw, '[^A-Za-z0-9._-]', '_', 'g')
  let l:clean = substitute(l:clean, '^\.\+', '', '')
  return empty(l:clean) ? 'default' : l:clean
endfunction

function! vk#config#get_profile() abort
  if !empty(s:active_profile)
    return s:active_profile
  endif
  if !empty($VK_PROFILE)
    let s:active_profile = vk#config#sanitize_profile($VK_PROFILE)
    return s:active_profile
  endif
  let l:cfg = vk#config#get('profile')
  let s:active_profile = (type(l:cfg) == v:t_string && !empty(trim(l:cfg)))
        \ ? vk#config#sanitize_profile(l:cfg)
        \ : 'default'
  return s:active_profile
endfunction

function! vk#config#set_profile(name) abort
  let s:active_profile = vk#config#sanitize_profile(a:name)
  return s:active_profile
endfunction

function! vk#config#data_dir() abort
  let l:custom = vk#config#get('data_dir')
  if type(l:custom) == v:t_string && !empty(trim(l:custom))
    return expand(l:custom)
  endif
  if !empty($XDG_DATA_HOME)
    return expand($XDG_DATA_HOME) . '/vk'
  endif
  if has('win32') || has('win64')
    if !empty($APPDATA)
      return substitute($APPDATA, '\\', '/', 'g') . '/vk'
    endif
    return expand('~/vimfiles/vk')
  endif
  return expand('~/.local/share/vk')
endfunction

function! vk#config#profiles_dir() abort
  return vk#config#data_dir() . '/profiles'
endfunction

function! vk#config#profile_dir(...) abort
  let l:p = a:0 > 0 && !empty(a:1) ? vk#config#sanitize_profile(a:1) : vk#config#get_profile()
  return vk#config#profiles_dir() . '/' . l:p
endfunction

function! vk#config#state_file(...) abort
  let l:p = a:0 > 0 ? a:1 : ''
  return vk#config#profile_dir(l:p) . '/state.json'
endfunction

function! vk#config#lock_dir(...) abort
  let l:p = a:0 > 0 ? a:1 : ''
  return vk#config#profile_dir(l:p) . '/state.lock'
endfunction

function! vk#config#ensure_profile_dir(...) abort
  let l:p = a:0 > 0 ? a:1 : ''
  let l:dir = vk#config#profile_dir(l:p)
  if !isdirectory(l:dir)
    let l:tries = 0
    while !isdirectory(l:dir) && l:tries < 5
      try
        call mkdir(l:dir, 'p', 0700)
      catch /^Vim\%((\a\+)\)\=:E739/
        if !isdirectory(l:dir)
          sleep 5m
        endif
      endtry
      let l:tries += 1
    endwhile
  endif
  return l:dir
endfunction

function! vk#config#list_profiles() abort
  let l:dir = vk#config#profiles_dir()
  let l:out = []
  if isdirectory(l:dir)
    for l:e in readdir(l:dir)
      if isdirectory(l:dir . '/' . l:e)
        call add(l:out, l:e)
      endif
    endfor
  endif
  let l:cur = vk#config#get_profile()
  if index(l:out, l:cur) < 0
    call add(l:out, l:cur)
  endif
  call sort(l:out)
  return l:out
endfunction

" AI pacing profile ('chill', 'normal' default, 'spicy')
function! vk#config#ai_params() abort
  let l:lvl = vk#config#get('ai_aggression')
  if l:lvl ==# 'spicy'
    return {'active_interval': 2, 'idle_interval': 2, 'dmg_scale': 115, 'special_chance': 38}
  elseif l:lvl ==# 'chill'
    return {'active_interval': 4, 'idle_interval': 5, 'dmg_scale': 75, 'special_chance': 20}
  endif
  " Default 'normal': competitive enough to win rounds and defeat idle players
  return {'active_interval': 3, 'idle_interval': 3, 'dmg_scale': 95, 'special_chance': 28}
endfunction
