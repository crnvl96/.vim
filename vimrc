" Vim upgrade reminder:
"   Check latest tag: https://github.com/vim/vim/tags  (or:
"     curl -s https://api.github.com/repos/vim/vim/tags?per_page=1)
"   Fresh install:
"     rm -rf ~/vim-src   # safe: runtime lives under ~/.local/share/vim
"     git clone --depth 1 --branch <latest-tag> https://github.com/vim/vim.git ~/vim-src
"     cd ~/vim-src
"     ./configure --prefix=$HOME/.local --with-features=huge --enable-multibyte --disable-gui --with-x
"     make -j$(nproc)
"     make install
"   Verify: ~/.local/bin/vim --version | grep -E 'clipboard|xterm_clipboard|X11'
"   Notes: do NOT use --enable-xterm_clipboard (configure doesn't recognize it).
"          X11/ncurses -devel packages are installed system-wide; ~/.local/bin must be on PATH.

" Leader is space; set before any <leader> mapping is defined
let mapleader = " "
nnoremap <Space> <Nop>

syntax on
filetype plugin indent on

colorscheme habamax

if has('unnamedplus')
  set clipboard=unnamedplus
else
  set clipboard=unnamed
endif

set number relativenumber

" Editing and display
set hidden                      " switch buffers without saving first
set backspace=indent,eol,start
set autoread                    " pick up files changed outside Vim
set mouse=a
set scrolloff=5 sidescrolloff=5
set splitright splitbelow
set laststatus=2 showcmd ruler
set signcolumn=number           " signs share the number column
set display=lastline smoothscroll
set breakindent linebreak       " wrapped lines keep their indent, break at words
set list listchars=tab:»\ ,trail:·,nbsp:␣
set belloff=all
set history=1000
set nrformats-=octal            " Ctrl-A on 007 gives 008, not 010
set updatetime=300

" Search
set incsearch hlsearch          " highlight matches as you type, keep them after
set ignorecase smartcase        " case-insensitive unless the pattern has a capital

" Bundled packages: gc to comment, highlight what was yanked, .editorconfig, better %
packadd! comment
packadd! hlyank
packadd! editorconfig
packadd! matchit

" Insert-mode autocompletion (Vim 9.1): menu opens as you type, fuzzy-matched,
" from this buffer, other windows, other buffers, tags, and omnifunc when set
if exists('+autocomplete')
  set autocomplete
  set autocompletedelay=80
  set complete=o^5,.^10,w^5,b^5,u^3,t^3
  set completeopt=menuone,noselect,fuzzy,popup
  set completefuzzycollect=keyword
  set pumheight=12 pummaxwidth=60
  set shortmess+=c              " no 'match 1 of 5' messages
  " Tab/S-Tab move through the menu; Enter accepts a selected item
  inoremap <silent><expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
  inoremap <silent><expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
  inoremap <silent><expr> <CR>    pumvisible() && complete_info(['selected']).selected != -1 ? "\<C-y>" : "\<CR>"
endif

" Command-line autocompletion (Vim 9.1): popup menu as you type :, / and ?
set wildmenu wildoptions=pum,fuzzy
set wildignorecase
set wildignore+=*/.git/*,*/node_modules/*,*.o,*.pyc,.DS_Store
if exists('*wildtrigger')
  set wildmode=noselect:lastused,full
  augroup CmdlineAutocomplete
    autocmd!
    autocmd CmdlineChanged [:/\?] call wildtrigger()
    " Enter on :find with nothing selected opens the top match
    autocmd CmdlineLeavePre :
          \ if getcmdline() =~ '^\s*fin\%[d]\s' |
          \   let s:info = cmdcomplete_info() |
          \   if get(s:info, 'matches', []) != [] && s:info.selected == -1 |
          \     call setcmdline('find ' . fnameescape(s:info.matches[0])) |
          \   endif |
          \ endif
  augroup END
  " Up/Down still walk history while the menu is open
  cnoremap <expr> <Up>   wildmenumode() ? "\<C-e>\<Up>"   : "\<Up>"
  cnoremap <expr> <Down> wildmenumode() ? "\<C-e>\<Down>" : "\<Down>"
else
  set wildmode=longest:full,full
endif

" Persistent undo history; no swap or backup files
set noswapfile
set nobackup
set nowritebackup
if has('persistent_undo')
  let s:undodir = expand('~/.vim/undo')
  if !isdirectory(s:undodir)
    call mkdir(s:undodir, 'p', 0700)
  endif
  let &undodir = s:undodir . '//'
  set undofile
endif

" :find uses fd to list files and fuzzy-matches them (Vim 9.1.0831+ 'findfunc')
if exists('+findfunc') && executable('fd')
  let s:fd_files = []
  function! FdFindFunc(cmdarg, cmdcomplete) abort
    if empty(s:fd_files)
      let s:fd_files = systemlist('fd --type f --hidden --follow --exclude .git --color never')
    endif
    return empty(a:cmdarg) ? s:fd_files : matchfuzzy(s:fd_files, a:cmdarg)
  endfunction
  set findfunc=FdFindFunc
  " Re-run fd once per command line, so new files show up
  augroup FdFindCache
    autocmd!
    autocmd CmdlineEnter : let s:fd_files = []
  augroup END
endif

" :Rg <query> [rg flags/globs/paths]  ->  results in the quickfix list
" Arguments are passed to rg as-is (shell-style quoting), e.g.
"   :Rg "foo bar" -t py src/      :Rg TODO -g '*.ts' -g '!*.test.ts'
if executable('rg')
  function! s:Rg(args) abort
    let out = systemlist('rg --vimgrep --smart-case ' . a:args)
    let pat = '^.\{-}:\d\+:\d\+:'
    let hits = filter(copy(out), 'v:val =~ pat')
    let errs = filter(copy(out), 'v:val !~ pat')
    call setqflist([], ' ', {'lines': hits, 'efm': '%f:%l:%c:%m', 'title': ':Rg ' . a:args})
    if !empty(hits)
      copen
    else
      cclose
    endif
    if !empty(errs)
      echohl WarningMsg | echo join(errs, "\n") | echohl None
    elseif empty(hits)
      echo 'Rg: no matches'
    endif
  endfunction
  " Keep one of these: the second also suggests file names while you type
  " command! -nargs=+ Rg call s:Rg(<q-args>)
  command! -nargs=+ -complete=file Rg call s:Rg(<q-args>)
endif

" :Autofmt (markdown and text buffers only) toggles hard-wrapping as you type.
" Turning it on reflows the whole buffer (same as ggVGgq), then sets
" 'autoindent' and 'textwidth' and adds 'a' to 'formatoptions' so paragraphs
" stay wrapped while you edit. Turning it off restores the previous settings.
" Uses the buffer's 'textwidth' if one is already set (e.g. by .editorconfig),
" otherwise g:autofmt_textwidth.
let g:autofmt_textwidth = get(g:, 'autofmt_textwidth', 80)

function! s:AutofmtToggle() abort
  if exists('b:autofmt_saved')
    let &l:textwidth     = b:autofmt_saved.tw
    let &l:autoindent    = b:autofmt_saved.ai
    let &l:formatoptions = b:autofmt_saved.fo
    unlet b:autofmt_saved
    echo 'Autofmt: off'
    return
  endif
  if !&modifiable
    echohl WarningMsg | echo 'Autofmt: buffer is not modifiable' | echohl None
    return
  endif
  let b:autofmt_saved = {'tw': &l:textwidth, 'ai': &l:autoindent, 'fo': &l:formatoptions}
  if &l:textwidth == 0
    let &l:textwidth = g:autofmt_textwidth
  endif
  setlocal autoindent formatoptions+=tan
  " Reflow the whole buffer, then put the view back where it was
  let view = winsaveview()
  keepjumps silent normal! gggqG
  call winrestview(view)
  echo 'Autofmt: on (textwidth=' . &l:textwidth . ')'
endfunction

augroup Autofmt
  autocmd!
  " Drop the command again if the buffer's filetype changes to something else
  " (:command must come last here: it takes a following | as part of its body)
  autocmd FileType markdown,text
        \ let b:undo_ftplugin = (empty(get(b:, 'undo_ftplugin', '')) ? '' : b:undo_ftplugin . '|')
        \   . 'silent! delcommand -buffer Autofmt'
        \ | command! -buffer -bar Autofmt call s:AutofmtToggle()
augroup END

" Leader mappings: find a file, grep the project
nnoremap <leader>ff :find<Space>
nnoremap <leader>fg :Rg<Space>

" Copy the whole buffer to the system clipboard (cursor stays put)
nnoremap <leader>y <Cmd>%yank +<CR>

" Move between windows with Ctrl+h/j/k/l
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Esc also clears search highlighting, in normal, insert, visual and select modes
nnoremap <Esc> <Cmd>nohlsearch<CR><Esc>
inoremap <Esc> <Cmd>nohlsearch<CR><Esc>
xnoremap <Esc> <Cmd>nohlsearch<CR><Esc>
snoremap <Esc> <Cmd>nohlsearch<CR><Esc>
" Don't wait a full second to tell a lone Esc from an arrow-key sequence
set ttimeout ttimeoutlen=50
