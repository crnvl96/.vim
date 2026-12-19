vim9script

# General editing behavior and bundled editing packages: gc to comment, better %

set backspace=indent,eol,start
set nrformats-=octal            # Ctrl-A on 007 gives 008, not 010
set virtualedit=block           # virtual edit in blockwise Visual mode only

# See the note about packadd in yank.vim
packadd comment
packadd matchit
