# vi:set ft=sh :

alias apt-refresh='sudo rm -fr /var/lib/apt/lists/* && sudo apt update'

# List the files installed by a package, skipping directories and noise.
apt_contents () {
    dpkg -L "$1" |
        command grep -E -v \
            -e '/(bug|icons|lib|lintian|locale)/' \
            -e '/man/[a-z][a-z](_[A-Z][A-Z])?/' |
        LC_COLLATE=C command sort |
        while IFS= read -r filename; do
            if [ ! -d "$filename" ]; then
                printf '%s\n' "$filename"
            fi
        done |
        more -e
}
alias apt-contents=apt_contents
