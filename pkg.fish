function pkg --description 'Fuzzy-find and install Arch Linux packages with yay + fzf'
    set -l ask 0
    set -l queries

    for arg in $argv
        switch $arg
            case -h --help
                printf '%s\n' \
                    'pkg — fuzzy package finder & installer for Arch Linux' \
                    '' \
                    'Usage:' \
                    '  pkg [options] [query...]' \
                    '' \
                    '  With a query, searches official repos + AUR (yay -Ssq).' \
                    '  Without one, browses every package in the sync repos.' \
                    '' \
                    'Keys:' \
                    '  Tab      mark multiple packages' \
                    '  Enter    install the selection' \
                    '  Ctrl-/   toggle the preview pane' \
                    '  Esc      cancel' \
                    '' \
                    'Options:' \
                    '  -a, --ask    let yay ask for confirmation' \
                    '  -h, --help   show this help'
                return 0
            case -a --ask
                set ask 1
            case '*'
                set -a queries $arg
        end
    end

    if not command -q fzf
        echo 'pkg: fzf is required — install it with: sudo pacman -S fzf' >&2
        return 1
    end

    if not command -q yay
        echo 'pkg: yay is required — see https://github.com/Jguer/yay#installation' >&2
        return 1
    end

    set -l list_cmd
    if test (count $queries) -gt 0
        set list_cmd yay -Ssq $queries
    else
        set list_cmd yay -Slq
    end

    set -l selected (
        $list_cmd | fzf --multi \
            --prompt='pkg> ' \
            --header='Tab: multi-select   Enter: install   Esc: cancel' \
            --preview 'yay -Si {1}' \
            --preview-window 'right:60%:wrap' \
            --bind 'ctrl-/:toggle-preview'
    )

    if test -z "$selected"
        echo 'Cancelled.'
        return 0
    end

    printf 'Installing %s...\n' (string join ' ' $selected)

    set -l flags --needed --noconfirm
    if test $ask -eq 1
        set flags
    end

    if not yay -S $flags $selected
        echo 'pkg: installation failed.' >&2
        return 1
    end
end
