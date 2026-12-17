vim9script

# Command-line autocompletion (Vim 9.1): popup menu as you type :, / and ?
set wildmenu wildoptions=pum,fuzzy
set wildignorecase
set wildignore+=*/.git/*,*/node_modules/*,*.o,*.pyc,.DS_Store
if exists('*wildtrigger')
  set wildmode=noselect:lastused,full

  # Enter on :find with nothing selected opens the top match
  def CmdlineLeaveFind()
    if getcmdline() =~ '^\s*fin\%[d]\s'
      var info = cmdcomplete_info()
      if get(info, 'matches', []) != [] && get(info, 'selected', -1) == -1
        setcmdline('find ' .. fnameescape(info.matches[0]))
      endif
    endif
  enddef

  augroup CmdlineAutocomplete
    autocmd!
    autocmd CmdlineChanged [:/\?] wildtrigger()
    autocmd CmdlineLeavePre : CmdlineLeaveFind()
  augroup END

  # Up/Down still walk history while the menu is open
  cnoremap <expr> <Up>   wildmenumode() ? "\<C-e>\<Up>"   : "\<Up>"
  cnoremap <expr> <Down> wildmenumode() ? "\<C-e>\<Down>" : "\<Down>"
else
  set wildmode=longest:full,full
endif
