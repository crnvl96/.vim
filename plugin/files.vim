vim9script

# Buffers and files on disk: no swap/backup, persistent undo, autoread

set noswapfile
set nobackup
set nowritebackup
set hidden                      # switch buffers without saving first

if has('persistent_undo')
  var undodir = expand('~/.vim/undo')
  if !isdirectory(undodir)
    mkdir(undodir, 'p', 0o700)
  endif
  &undodir = undodir .. '//'
  set undofile
endif

# Reload changed files eagerly when Vim regains focus or the cursor idles
set autoread                    # pick up files changed outside Vim
augroup vimrc-autoread
  autocmd!
  autocmd FocusGained,BufEnter,CursorHold * checktime
augroup END
