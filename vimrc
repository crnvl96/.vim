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

# True colors and dark background; must come before :colorscheme
# (ported from nvim plugin/41_ui.lua: termguicolors, background)
set termguicolors
set background=dark

syntax on
filetype plugin indent on

call plug#begin()
  Plug 'tpope/vim-fugitive'
  Plug 'vifm/vifm.vim'
  Plug 'lambdalisue/vim-fern'
  Plug 'lambdalisue/vim-fern-hijack'
  Plug 'Shougo/goda.vim'
  Plug 'Shougo/goda-fi.vim'
  Plug 'Shougo/goda-fi-ui-ff.vim'
  Plug 'Shougo/goda-fi-ui-filer.vim'
call plug#end()

colorscheme habamax
