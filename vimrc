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

# dirvish supplants netrw (explicit choice): never load it.
# Must be set before $VIMRUNTIME/plugin/netrwPlugin.vim is sourced.
g:loaded_netrwPlugin = 1
g:loaded_netrw = 1

# dirvish itself: only when installed (plain packadd! would E919 otherwise).
# Must live in the vimrc: plugin files run during the load-plugins step,
# where packadd! is too late to load anything.
if isdirectory(expand('~/.vim/pack/vendor/opt/vim-dirvish'))
  packadd! vim-dirvish
endif

syntax on
filetype plugin indent on

colorscheme habamax
