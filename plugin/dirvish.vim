vim9script

# vim-dirvish: minimalist directory viewer (replaces netrw).
# Upstream: https://github.com/justinmk/vim-dirvish
#
# Install (you do this yourself):
#   mkdir -p ~/.vim/pack/vendor/opt
#   git clone https://github.com/justinmk/vim-dirvish ~/.vim/pack/vendor/opt/vim-dirvish
#   vim -c 'helptags ~/.vim/pack/vendor/opt/vim-dirvish/doc' -c 'qa!'   # optional, enables :help dirvish
# Once the package exists, the vimrc block enables it automatically
# (guarded packadd!). If you clone it somewhere other than
# ~/.vim/pack/vendor/opt/vim-dirvish, adjust the paths in vimrc and here.

# Netrw's directory commands, rerouted to dirvish (from the upstream FAQ).
# Only defined when dirvish is installed; :Dirvish doesn't exist otherwise.
if isdirectory(expand('~/.vim/pack/vendor/opt/vim-dirvish'))
  command! -nargs=? -complete=dir Explore Dirvish <args>
  command! -nargs=? -complete=dir Sexplore belowright split | silent Dirvish <args>
  command! -nargs=? -complete=dir Vexplore leftabove vsplit | silent Dirvish <args>
endif

# Buffer-local mappings via the FileType event (see :help dirvish-options):
# augroup dirvish_config
#   autocmd!
#   autocmd FileType dirvish nnoremap <silent><buffer> t <Cmd>call dirvish#open('tabedit', 0)<CR>
# augroup END

# Useful options (see :help dirvish-options); defaults are fine as-is:
# g:dirvish_mode = 1                 # default; 2 = list everything, glob() order
# g:dirvish_mode = ':sort ,^.*[\/],' # list folders first
# g:dirvish_relative_paths = 0       # 0 = absolute paths (default)
