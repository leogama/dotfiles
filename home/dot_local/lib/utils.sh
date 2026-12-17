# lib/utils.sh: (mostly) POSIX compliant utility functions.


## Very simple utilities ##

is_command () {
    command -v "$1" >/dev/null
}

# True if $1 is an executable file in PATH (ignores aliases, functions, builtins).
is_executable () {
    (
        unalias "$1" 2>/dev/null
        unset -f "$1" 2>/dev/null
        case "$(command -v "$1")" in
            /*) exit 0 ;;
            *)  exit 1 ;;
        esac
    )
}

is_valid () {
    "$@" >/dev/null 2>&1
}

mkcd () {
    mkdir -v -p "$1" && cd "$1"
}

prepend_path () {
    if [ -d "$1" ]; then
        case ":$PATH:" in
            *":$1:"*) ;;
            *       ) PATH="$1:$PATH" ;;
        esac
    fi
}

try_source () {
    if [ -r "$1" ]; then . "$1"; fi
}


## Risky utilities ##

confirm () {
    local old_stty_cfg answer
    printf '%s [y/N] ' "${1:-Are you sure?}"
    old_stty_cfg=$(stty -g)
    stty raw -echo 2>/dev/null
    answer=$(head -c 1)
    stty $old_stty_cfg
    echo
    case "$answer" in
        y|Y) return 0 ;;
        *)   return 1 ;;
    esac
}

confirm_exit () {
    if confirm "${1:-Error. Abort?}"; then
        exit ${2:-1}
    fi
}

curl_or_wget () {
    local verbose=
    if [ "$1" = '-v' ]; then
        verbose=1
        shift
    fi
    if [ $# = 2 ]; then
        if [ -n "$verbose" ]; then
           echo "Downloading $1..."
        fi
        if is_command curl; then
            printf 'curl: '
            curl --no-progress-meter --fail --location --proto-redir -all,https \
                "$1" --output "$2" \
                --write-out '%{url_effective} (%{size_download} bytes) -> "%{filename_effective}"\n'
        elif is_command wget; then
            printf 'wget: '
            wget --no-verbose "$1" --output-document "$2"
        else
            echo 'curl_or_wget: neither curl nor wget found' >&2
            return 127
        fi
    else
        echo 'Usage: curl_or_wget [-v] URL filename' >&2
        return 2
    fi
}
