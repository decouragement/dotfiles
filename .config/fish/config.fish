if status is-interactive
    fastfetch
end

set -U fish_color_command d9d9d9
set -U fish_color_autosuggestion 6c7086
set -U fish_color_normal d9d9d9
set -U fish_color_cwd d9d9d9
set -U fish_color_valid_path d9d9d9
set -U fish_color_param d9d9d9
set -U fish_color_user magenta
set -U fish_color_host magenta

function fish_greeting
    echo
end

set -gx PNPM_HOME "$HOME/.local/share/pnpm"
fish_add_path "$PNPM_HOME/bin"
fish_add_path "$HOME/.local/bin"
