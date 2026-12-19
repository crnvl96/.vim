vim9script

# Appearance, display options and view scrolling
# (ported from nvim plugin/41_ui.lua: termguicolors, background)

# True colors and dark background; must come before :colorscheme
set termguicolors
set background=dark
colorscheme habamax

set number relativenumber
set cursorline
set signcolumn=yes              # always show the sign column
set laststatus=2 showcmd ruler
set display=lastline smoothscroll
set list listchars=tab:»\ ,trail:·,nbsp:␣
set belloff=all
set scrolloff=5 sidescrolloff=5

set breakindent linebreak       # wrapped lines keep their indent, break at words
set nowrap                      # no line wrapping (toggle with <Leader>uw); 'linebreak'/'breakindent' apply when it is on
noremap <Leader>uw <Cmd>setlocal wrap!<CR>

# Scroll half a page, keep the cursor line centered
noremap <C-d> <C-d>zz
xnoremap <C-d> <C-d>zz
noremap <C-u> <C-u>zz
xnoremap <C-u> <C-u>zz
