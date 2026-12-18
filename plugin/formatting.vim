vim9script

# Formatting and indentation helpers
# (ported from nvim plugin/70_formatter.lua, minus the conform.nvim setup)

# Highlight the column after 'textwidth'. Only shows when 'textwidth' is set
# (e.g. by a filetype plugin or .editorconfig), since it is relative to it.
set colorcolumn=+1

# gq/gw: format comments and lists, keep numbered/-/*/+ markers
set formatoptions=rqnl1j
# A list item starts with a digit, -, + or *, optionally followed by . or ),
# then at least one space. Ported verbatim from nvim. Use a string literal so
# the backslashes survive (':set' would eat them).
&formatlistpat = '^\s*[0-9\-\+\*]\+[\.\)]*\s\+'
