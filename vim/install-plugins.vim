let s:config_dir = fnamemodify(expand('<sfile>:p'), ':h')
execute 'source ' . fnameescape(s:config_dir . '/plugins.vim')
PlugInstall --sync

" vim-plug can report clone failures in its buffer without a nonzero exit.
let s:failed = []
for [s:name, s:plugin] in items(g:plugs)
    let s:git = 'git -C ' . shellescape(s:plugin.dir) . ' rev-parse --verify '
    let s:head = system(s:git . 'HEAD')
    if v:shell_error || empty(getftype(s:plugin.dir . '/.git'))
        call add(s:failed, s:name)
    elseif has_key(s:plugin, 'tag')
        let s:tag = system(s:git . shellescape('refs/tags/' . s:plugin.tag . '^{commit}'))
        if v:shell_error || s:head !=# s:tag
            call add(s:failed, s:name)
        endif
    endif
endfor

if !empty(s:failed)
    set verbose=1
    echomsg 'Vim plugin setup failed: ' . join(sort(s:failed), ', ')
    cquit
endif
qa!
