vim9script

# goda-fi.vim setup (successor of ddu.vim): finder (<leader>F*) and filer (<leader>E)
#
# This file is only the Vim-side glue: mappings and buffer-local actions. The
# engine is the Go binary built from ~/.vim/goda-fi (normally cached at
# ~/.cache/vim/goda-fi/goda-fi). The sources/filters/kinds/columns come from
# github.com/Shougo/goda-fi-ext (a Go module, not a Vim plugin: nothing to
# add to vim-plug for it).
#
# How to update:
# 1. Update the Vim-side plugins:
#      :PlugUpdate
# 2. Update the Go configuration module when main.go or its deps change:
#      cd ~/.vim/goda-fi
#      go get -u ./... && go mod tidy
#    (With vim-plug, the installed goda* plugins are used via g:goda#workspace;
#     go get is for other Go deps or if you manage versions there.)
# 3. Rebuild the binary:
#      :call goda#rebuild('fi')
#    In a fresh Vim, make sure goda-fi has loaded/registered first, e.g.:
#      :call goda_fi#sessions()
#      :call goda#rebuild('fi')
# 4. Use the wrappers below as before (<leader>F..., <leader>E and the
#    buffer-local mappings). They call goda_fi#start() / goda_fi#ui#do_action(),
#    which talk to the rebuilt binary over stdio.
#
# If something misbehaves:
#      :echo goda#plugins()
#      :echo goda#log('fi')
#
# Sessions (all provided by the configuration in ~/.vim/goda-fi/main.go):
#   filerec  - <leader>F   fuzzy-find files (live, sorted)
#   rg       - <leader>G   grep, live: type to search, Enter opens the match
#   buffer   - <leader>B   switch listed buffers (alternate first)
#   oldfiles - <leader>O   recent files
#   register - <leader>R   registers + clipboard history
#   apps     - <leader>A   freedesktop application launcher (gio launch)
#   filer    - <leader>E   file manager (tree, file operations)
# <leader>g and <leader>f are untouched: <leader>g is your grep namespace
# (<leader>fg -> :Grep), <leader>ff -> :find. The finder sessions claim
# <leader><uppercase>.

# --- Finder sessions ----------------------------------------------------
noremap <leader>F <Cmd>call goda_fi#start(#{name: 'finder', ui: 'ff', sources: ['filerec']})<CR>
noremap <leader>G <Cmd>call goda_fi#start(#{name: 'rg', ui: 'ff', sources: ['rg']})<CR>
noremap <leader>B <Cmd>call goda_fi#start(#{name: 'buffer', ui: 'ff', sources: ['buffer']})<CR>
noremap <leader>O <Cmd>call goda_fi#start(#{name: 'oldfiles', ui: 'ff', sources: ['fileold']})<CR>
noremap <leader>R <Cmd>call goda_fi#start(#{name: 'register', ui: 'ff', sources: ['register']})<CR>
noremap <leader>A <Cmd>call goda_fi#start(#{name: 'apps', ui: 'ff', sources: ['app']})<CR>

# --- Filer --------------------------------------------------------------
# Browse the current directory as a tree (like a file manager)
# Open the item under the cursor: <CR> edit in this window, v = vertical split,
# s = horizontal split, t = new tab. Directories narrow as usual.
noremap <leader>E <Cmd>call goda_fi#start(#{name: 'filer', ui: 'filer', resume: v:true, sources: ['file']})<CR>

# Buffer-local mappings for the ff UI buffer (all finder sessions)
augroup goda-fi-ff-example
    autocmd!
    autocmd FileType goda-fi-ff call s:FF()
augroup END

def FF(): void
  nnoremap <buffer> <CR> <Cmd>call goda_fi#ui#do_action('itemAction')<CR>
  nnoremap <buffer> i <Cmd>call goda_fi#ui#do_action('openFilterWindow')<CR>
  nnoremap <buffer> <Space> <Cmd>call goda_fi#ui#do_action('toggleSelectItem')<CR>
  nnoremap <buffer> v <Cmd>call goda_fi#ui#do_action('toggleAllItems')<CR>
  nnoremap <buffer> p <Cmd>call goda_fi#ui#do_action('preview', #{toggle: v:true})<CR>
  nnoremap <buffer> q <Cmd>call goda_fi#ui#do_action('quit')<CR>
  # Quickfix/location list of the selected items (paths), and yank the path(s)
  nnoremap <buffer> Q <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'quickfix'})<CR>
  nnoremap <buffer> L <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'loclist'})<CR>
  nnoremap <buffer> y <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'yank'})<CR>
  # Live grep results: Enter opens the match at its line; y yanks "path:line:col: text"
  if b:goda_fi_name ==# 'rg'
    nnoremap <buffer> <CR> <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'open'})<CR>
    nnoremap <buffer> <Tab> <Cmd>call goda_fi#ui#do_action('openFilterWindow')<CR>
  endif
enddef

# Buffer-local mappings for the filer buffer (tree navigation + file ops)
augroup goda-fi-filer-example
    autocmd!
    autocmd FileType goda-fi-filer call s:Filer()
augroup END

def Filer(): void
  nnoremap <buffer> <CR> <Cmd>call goda_fi#ui#do_action('itemAction', #{name: goda_fi#ui#get_item()->get('isTree') ? 'narrow' : 'open'})<CR>
  nnoremap <buffer> v <Cmd>call goda_fi#ui#do_action('itemAction', #{name: goda_fi#ui#get_item()->get('isTree') ? 'narrow' : 'open', params: #{command: 'vsplit'}})<CR>
  nnoremap <buffer> s <Cmd>call goda_fi#ui#do_action('itemAction', #{name: goda_fi#ui#get_item()->get('isTree') ? 'narrow' : 'open', params: #{command: 'split'}})<CR>
  nnoremap <buffer> t <Cmd>call goda_fi#ui#do_action('itemAction', #{name: goda_fi#ui#get_item()->get('isTree') ? 'narrow' : 'open', params: #{command: 'tabedit'}})<CR>
  nnoremap <buffer> <Tab> <Cmd>call goda_fi#ui#do_action('expandItem', #{mode: 'toggle'})<CR>
  nnoremap <buffer> <S-Tab> <Cmd>call goda_fi#ui#do_action('collapseItem')<CR>
  nnoremap <buffer> .. <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'narrow', params: #{path: '..'}})<CR>
  nnoremap <buffer> q <Cmd>call goda_fi#ui#do_action('quit')<CR>
  # File operations (from goda-fi-ext, kind file): the binary asks with input()/confirm()
  nnoremap <buffer> yy <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'copy'})<CR>
  nnoremap <buffer> dd <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'move'})<CR>
  nnoremap <buffer> p <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'paste'})<CR>
  nnoremap <buffer> d <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'trash'})<CR>
  nnoremap <buffer> D <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'delete'})<CR>
  nnoremap <buffer> r <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'rename'})<CR>
  nnoremap <buffer> a <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'newFile'})<CR>
  nnoremap <buffer> A <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'newDirectory'})<CR>
  nnoremap <buffer> u <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'undo'})<CR>
  # Open the item with the program of the system (xdg-open/gio)
  nnoremap <buffer> X <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'executeSystem'})<CR>
  # Preview and yank path
  nnoremap <buffer> P <Cmd>call goda_fi#ui#do_action('preview', #{toggle: v:true})<CR>
  nnoremap <buffer> y <Cmd>call goda_fi#ui#do_action('itemAction', #{name: 'yank'})<CR>
enddef
