" fix for NERDTree to allow adding WSL paths (or other network paths) to
" .NERDTreeBookmarks i.e. `\\wsl.localhost\blah\blah`
"
" NOTE: this is a hacky fix and should not be considered good, I'm debating if
" I should either fork this plugin to apply my fix or just switch to VIM's
" built in file browser.

if exists('g:NERDTreePath') && has('win32')

    function! g:NERDTreePath._strForEdit() abort
        if self.drive =~# '^\\\\'
            " network path (`\\server\share`): it starts with `\`, so the
            " original code would add the drive a second time; use it as-is
            let l:result = self.str()
        else
            let l:result = fnamemodify(self.str(), ':.')
            " fnamemodify() may drop the drive letter; add it back
            if l:result[0] ==# nerdtree#slash()
                let l:result = self.drive . l:result
            endif
        endif

        let l:result = fnameescape(l:result)
        return empty(l:result) ? '.' : l:result
    endfunction

    " same bug when listing a directory's contents; copy of NERDTree's
    " TreeDirNode._glob() with only the path spec changed
    function! g:NERDTreeDirNode._glob(pattern, all) abort
        if self.path.str() ==# getcwd()
            let l:pathSpec = ','
        elseif self.path.drive =~# '^\\\\'
            " network path: use the full path as-is
            let l:pathSpec = escape(self.path.str({'format': 'Glob'}), ',')
            let l:pathSpec = substitute(l:pathSpec, "\\[\\(.*\\]\\)", "[[]\\1", "g")
        else
            let l:pathSpec = escape(fnamemodify(self.path.str({'format': 'Glob'}), ':.'), ',')
            let l:pathSpec = substitute(l:pathSpec, "\\[\\(.*\\]\\)", "[[]\\1", "g")
            " fnamemodify() may drop the drive letter; add it back
            if l:pathSpec[0] ==# nerdtree#slash()
                let l:pathSpec = self.path.drive . l:pathSpec
            endif
        endif

        let l:globList = globpath(l:pathSpec, a:pattern, !g:NERDTreeRespectWildIgnore, 1, 0)

        " If a:all is false, filter '.' and '..' from the output.
        if !a:all
            call filter(l:globList, {_, f -> index(['.', '..'],
                        \ fnamemodify(f, ':t') ==# '' ? fnamemodify(f, ':h:t') : fnamemodify(f, ':t')) < 0})
        endif

        return l:globList
    endfunction

    " reload cached bookmarks to fix paths
    call g:NERDTreeBookmark.CacheBookmarks(1)

endif
