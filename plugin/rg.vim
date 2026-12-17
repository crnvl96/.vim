vim9script

# :Rg <query> [rg flags/globs/paths]  ->  results in the quickfix list
# Arguments are passed to rg as-is (shell-style quoting), e.g.
#   :Rg "foo bar" -t py src/      :Rg TODO -g '*.ts' -g '!*.test.ts'
if executable('rg')
  def Rg(args: string)
    var out = systemlist('rg --vimgrep --smart-case ' .. args)
    var pat = '^.\{-}:\d\+:\d\+:'
    var hits = out->copy()->filter((_, v) => v =~ pat)
    var errs = out->copy()->filter((_, v) => v !~ pat)
    setqflist([], ' ', {lines: hits, efm: '%f:%l:%c:%m', title: ':Rg ' .. args})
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
  enddef
  # Keep one of these: the second also suggests file names while you type
  # command! -nargs=+ Rg Rg(<q-args>)
  command! -nargs=+ -complete=file Rg Rg(<q-args>)
endif
