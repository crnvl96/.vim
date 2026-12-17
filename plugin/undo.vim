vim9script

# Persistent undo history; no swap or backup files
set noswapfile
set nobackup
set nowritebackup
if has('persistent_undo')
  var undodir = expand('~/.vim/undo')
  if !isdirectory(undodir)
    mkdir(undodir, 'p', 0o700)
  endif
  &undodir = undodir .. '//'
  set undofile
endif
