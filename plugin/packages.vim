vim9script

# Bundled packages: gc to comment, highlight what was yanked, .editorconfig, better %
#
# plugin/*.vim files are sourced in the LAST startup phase, and packadd! only
# extends 'runtimepath' (deferring sourcing to that same phase that has already
# passed over this point), so using packadd! here would silently load nothing.
# v:vim_did_init is 1 at this point, so packadd without '!' sources the plugin
# right away. (See :help pack-add and :help v:vim_did_init.)
for name in ['comment', 'hlyank', 'editorconfig', 'matchit']
  try
    if v:vim_did_init
      execute 'packadd' name
    else
      execute 'packadd!' name
    endif
  catch
    echom $'vimrc: failed to load package {name}: {v:exception}'
  endtry
endfor
