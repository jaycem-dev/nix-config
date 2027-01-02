set -g fish_greeting ""
set -gx TERMINAL foot
set -gx EDITOR 'emacsclient --create-frame'
set -gx VISUAL $EDITOR

if status is-interactive
    abbr --add cp 'cp -i'
    abbr --add mkdir 'mkdir -p'
    abbr --add mv 'mv -i'
    abbr --add oc opencode
    abbr --add lg lazygit
    abbr --add rm trash
    abbr --add n nvim
    abbr --add v nvim
end
