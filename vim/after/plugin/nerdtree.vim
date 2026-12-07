" fix for NERDTree to allow adding WSL paths (or other network paths) to
" .NERDTreeBookmarks i.e. `\\wsl.localhost\blah\blah`

if exists('g:NERDTreePath') && has('win32')

    function! g:NERDTreePath._strForEdit() abort
        if self.drive =~# '^\\\\'
            " network path (`\\server\share`): fnamemodify(':.') strips one of
            " the leading slashes, so use the full path as-is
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

    " reload cached bookmarks to fix paths
    call g:NERDTreeBookmark.CacheBookmarks(1)

endif
