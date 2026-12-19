vim9script

# Insert-mode autocompletion (Vim 9.1): menu opens as you type, fuzzy-matched,
# from this buffer, other windows, other buffers, tags, and omnifunc when set
if exists('+autocomplete')
  set autocomplete
  set autocompletedelay=80
  set complete=o^5,.^10,w^5,b^5,u^3,t^3
  set completeopt=menuone,noselect,fuzzy,nosort,popup
  set completefuzzycollect=keyword
  set infercase                 # match case of typed text in inserted matches
  set pumheight=15 pummaxwidth=60
  set shortmess+=c              # no 'match 1 of 5' messages
  # Tab/S-Tab move through the menu; Enter accepts a selected item
  inoremap <silent><expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
  inoremap <silent><expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
  inoremap <silent><expr> <CR>    pumvisible() && complete_info(['selected']).selected != -1 ? "\<C-y>" : "\<CR>"
  # C-n/C-p navigate the menu (<Up>/<Down> select next/prev without inserting);
  # fall back to keyword completion when the menu is closed
  inoremap <silent><expr> <C-n>   pumvisible() ? "\<Down>" : "\<C-n>"
  inoremap <silent><expr> <C-p>   pumvisible() ? "\<Up>"   : "\<C-p>"

endif
