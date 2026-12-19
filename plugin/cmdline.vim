vim9script

# Command-line autocompletion (Vim 9.1): popup menu as you type :, / and ?
set history=1000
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

# Delete back to (not including) the previous '/', keeping the slash:
#   path/to/file -> path/to/
#   path         -> (empty)
#   /path        -> /
#   /path/       -> /path/   (no change: nothing between cursor and slash)
# With the cursor away from the end of the line, the text between the
# previous '/' and the cursor is removed. Applies to :, / and ? command
# lines, like readline's unix-filename-rubout.
def DeleteBackToSlash(): string
  const line = getcmdline()
  const pos = getcmdpos()
  const before = strpart(line, 0, max([0, pos - 1]))
  const tail = strpart(line, pos - 1)
  const k = strridx(before, '/')
  const head = k == -1 ? '' : strpart(before, 0, k + 1)
  setcmdpos(strlen(head) + 1)
  return head .. tail
enddef
cnoremap <M-BS> <C-\>e<SID>DeleteBackToSlash()<CR>

cnoremap <C-a> <Home>
cnoremap <C-e> <End>
cnoremap <C-f> <Right>
cnoremap <C-b> <Left>
cnoremap <M-f> <C-Right>
cnoremap <M-b> <C-Left>
# <C-f> normally opens the command-line window; move it to <M-h>
cnoremap <M-h> <C-f>
# Delete the whole command line (not just to start of line)
cnoremap <C-u> <End><C-u>
# Delete previous word (explicit; same as default, kept for parity)
cnoremap <C-w> <C-w>
# Ctrl-p/Ctrl-n navigate the completion items when the wildmenu popup is open;
# otherwise walk the full command-line history.
cnoremap <expr> <C-p> wildmenumode() ? "\<Up>"   : "\<S-Up>"
cnoremap <expr> <C-n> wildmenumode() ? "\<Down>" : "\<S-Down>"
