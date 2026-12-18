vim9script

# Clipboard
if has('unnamedplus')
  set clipboard=unnamedplus
else
  set clipboard=unnamed
endif

# Reload changed files eagerly when Vim regains focus or the cursor idles
augroup vimrc-autoread
    autocmd!
    autocmd FocusGained,BufEnter,CursorHold * checktime
augroup END

# Editing and display
set number relativenumber
set cursorline
set hidden                      # switch buffers without saving first
set backspace=indent,eol,start
set autoread                    # pick up files changed outside Vim
set mouse=a
set scrolloff=5 sidescrolloff=5
set splitright splitbelow
set splitkeep=screen            # keep text on the same screen line when opening/closing splits
set laststatus=2 showcmd ruler
set signcolumn=yes              # always show the sign column
set display=lastline smoothscroll
set breakindent linebreak       # wrapped lines keep their indent, break at words
set nowrap                      # no line wrapping (toggle with <Leader>uw); 'linebreak'/'breakindent' apply when it is on
set list listchars=tab:»\ ,trail:·,nbsp:␣
set belloff=all
set history=1000
set nrformats-=octal            # Ctrl-A on 007 gives 008, not 010
set updatetime=300

# Tabs: two spaces, never literal tabs
set expandtab shiftwidth=2 softtabstop=2 tabstop=2

# Folding off by default (nvim parity)
set nofoldenable

# Spell off by default (nvim parity)
set nospell

# Indentation
set autoindent smartindent

# Virtual edit in blockwise Visual mode only
set virtualedit=block

# Search
set incsearch hlsearch          # highlight matches as you type, keep them after
set ignorecase smartcase        # case-insensitive unless the pattern has a capital
