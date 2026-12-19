vim9script

# Yank, paste and clipboard

if has('unnamedplus')
  set clipboard=unnamedplus
else
  set clipboard=unnamed
endif

# Yank to end of line (like D/C), keeping Y consistent with other capitals
noremap Y yg_
# Paste without clobbering the register in visual mode
xnoremap p P
# Copy the whole buffer to the system clipboard (cursor stays put)
noremap <leader>y <Cmd>%yank +<CR>

# Highlight yanked text briefly, mirroring the nvim config's
# TextYankPost -> hl_op({ higroup = 'Visual', timeout = 200 }).
# Uses the bundled `hlyank` package; it reads these variables at event time.
g:hlyank_hlgroup = 'Visual'
g:hlyank_duration = 200

# plugin/*.vim files are sourced in the last startup phase, so packadd! would
# silently load nothing; plain packadd sources the package right away.
# (See :help pack-add.)
packadd hlyank
