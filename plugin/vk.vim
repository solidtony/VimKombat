" plugin/vk.vim - VK (VimKombat): Puzzle Fighter-style MK I & II coding arena for Vim
if exists('g:loaded_vk') || &compatible
  finish
endif
if !exists('*json_encode')
  echohl WarningMsg
  echomsg '[VK] VimKombat requires Vim 8+ / Neovim with JSON support.'
  echohl None
  finish
endif
let g:loaded_vk = 1

function! s:complete_fighters(arglead, cmdline, cursorpos) abort
  return filter(vk#fighters#all_ids(), 'v:val =~# "^" . a:arglead')
endfunction

function! s:complete_opponents(arglead, cmdline, cursorpos) abort
  return filter(['random'] + vk#fighters#all_ids(), 'v:val =~# "^" . a:arglead')
endfunction

function! s:complete_profiles(arglead, cmdline, cursorpos) abort
  return filter(vk#config#list_profiles(), 'v:val =~# "^" . a:arglead')
endfunction

command! -nargs=0 VKOpen    call vk#window#open(1)
command! -nargs=0 VKClose   call vk#window#close()
command! -nargs=0 VKToggle  call vk#window#toggle()
command! -nargs=? -complete=customlist,s:complete_fighters  VKFighter  call vk#actions#fighter(<q-args>)
command! -nargs=? -complete=customlist,s:complete_opponents VKOpponent call vk#actions#opponent(<q-args>)
command! -nargs=0 VKRoster  call vk#actions#roster()
command! -nargs=0 VKStatus  call vk#actions#status()
command! -nargs=? -complete=customlist,s:complete_profiles  VKProfile  call vk#actions#profile(<q-args>)
command! -bang -nargs=0 VKReset call vk#actions#reset(<bang>0)

function! s:on_vim_enter() abort
  try
    call vk#state#sync(0)
    call vk#state#start_timer()
    if vk#config#get('auto_open')
      call vk#window#open(1)
    endif
  catch
  endtry
endfunction

augroup VKPlugin
  autocmd!
  autocmd VimEnter * call s:on_vim_enter()
  autocmd InsertCharPre * call vk#tracker#on_insert_char()
  autocmd InsertLeave * call vk#tracker#on_insert_leave()
  autocmd TextChanged * call vk#tracker#on_text_changed()
  if exists('##TextYankPost')
    autocmd TextYankPost * call vk#tracker#on_yank()
  endif
  autocmd BufWritePost * call vk#tracker#on_save()
  if exists('##CmdlineLeave')
    autocmd CmdlineLeave * call vk#tracker#on_cmdline_leave()
  endif
  autocmd CursorMoved * call vk#tracker#on_cursor_moved()
  autocmd WinEnter * call vk#tracker#on_win_enter()
  autocmd VimResized * call vk#window#on_resized()
  if exists('##WinResized')
    autocmd WinResized * call vk#window#on_resized()
  endif
  autocmd FocusGained * call vk#tracker#on_focus_gained()
  autocmd FocusLost * call vk#tracker#on_focus_lost()
  autocmd VimLeavePre * call vk#tracker#on_vim_leave()
augroup END
