vim9script

# Highlight yanked text briefly, mirroring the nvim config's
# TextYankPost -> hl_op({ higroup = 'Visual', timeout = 200 }).
#
# Uses the bundled `hlyank` package, which is loaded (among the other bundled
# packages) from plugin/packages.vim. It fires on TextYankPost for yank
# operations, highlights with matchaddpos() in the current window and clears
# the match after the duration.
#
# Set before the plugin's functions are ever called; hlyank reads these at
# event time, so it does not matter that this file is sourced after packages.vim.
g:hlyank_hlgroup = 'Visual'
g:hlyank_duration = 200
