vim9script

# :find lists files and fuzzy-matches them (Vim 9.1.0831+ 'findfunc')
# File list: fd, falling back to rg --files, then find
if exists('+findfunc')
  var find_files: list<string> = []

  def ListFiles(): list<string>
    if executable('fd')
      return systemlist('fd --type f --hidden --follow --exclude .git --color never')
    elseif executable('rg')
      return systemlist('rg --files --hidden --follow --glob "!.git"')
    else
      # find has no way to exclude .git or strip the leading ./; do both here
      var files = systemlist('find . -name .git -prune -o -type f -print')
      return files->map((_, v) => substitute(v, '^\./', '', ''))
    endif
  enddef

  def FindList(cmdarg: string, _: bool): list<string>
    if empty(find_files)
      find_files = ListFiles()
    endif
    return empty(cmdarg) ? find_files : matchfuzzy(find_files, cmdarg)
  enddef

  def ResetFindFiles()
    find_files = []
  enddef

  &findfunc = 'FindList'

  # Re-list files once per command line, so new files show up
  augroup FindListCache
    autocmd!
    autocmd CmdlineEnter : ResetFindFiles()
  augroup END
endif

noremap <leader>ff :find<Space>
