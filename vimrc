vim9script

# Vim upgrade reminder:
#   Check latest tag: https://github.com/vim/vim/tags  (or:
#     curl -s https://api.github.com/repos/vim/vim/tags?per_page=1)
#   Fresh install:
#     rm -rf ~/vim-src   # safe: runtime lives under ~/.local/share/vim
#     git clone --depth 1 --branch <latest-tag> https://github.com/vim/vim.git ~/vim-src
#     cd ~/vim-src
#     ./configure --prefix=$HOME/.local --with-features=huge --enable-multibyte --disable-gui --with-x
#     make -j$(nproc)
#     make install
#   Verify: ~/.local/bin/vim --version | grep -E 'clipboard|xterm_clipboard|X11'
#   Notes: do NOT use --enable-xterm_clipboard (configure doesn't recognize it).
#          X11/ncurses -devel packages are installed system-wide; ~/.local/bin must be on PATH.

# Leader is space; set before any <leader> mapping is defined
g:mapleader = ' '
nnoremap <Space> <Nop>

syntax on
filetype plugin indent on

# Miscellaneous options that don't belong to a specific feature
set mouse=a
set updatetime=300
# Don't wait a full second to tell a lone Esc from an arrow-key sequence
set ttimeout ttimeoutlen=50
# Folding and spell off by default
set nofoldenable
set nospell

call plug#begin()
  Plug 'tpope/vim-fugitive'
  Plug 'justinmk/vim-dirvish'
  Plug 'h-east/lsp.vim'
  Plug 'h-east/vim9ls'
call plug#end()
