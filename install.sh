#!/usr/bin/env bash
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$REPO_DIR/lib/project.sh"
source "$REPO_DIR/lib/i18n.sh"
source "$REPO_DIR/lib/menu.sh"

# загрузка через сайт GitHub теряет права на запуск — чиним сами
chmod +x "$REPO_DIR/install.sh" "$REPO_DIR"/scripts/*.sh 2>/dev/null || true
git -C "$REPO_DIR" config core.fileMode false 2>/dev/null || true

DRY=0; UPDATE=0; FORCE=0
for a in "$@"; do case "$a" in --dry-run) DRY=1;; --update) UPDATE=1;; --force) FORCE=1;; esac; done
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/$PROJECT_NAME"
run() { if ((DRY)); then echo "[dry-run] $*"; else "$@"; fi; }
yn() { local a; read -rp "$1 [y/N] " a; [[ "$a" =~ ^[YyДд] ]]; }

[[ $EUID -eq 0 ]] && { L=ru t no_root; echo; exit 1; }
command -v pacman >/dev/null || { L=ru t need_pacman; echo; exit 1; }

if ((UPDATE)); then
  # тихий режим: без вопросов, язык и выбор берём из сохранённого
  source "$STATE_DIR/choices" 2>/dev/null || L=ru
  KEEP="$(t keep)"; SHELL_PICK="$KEEP"; TERM_PICK="$KEEP"
else
  menu "$(L=en t choose_lang)" LANG_PICK "Русский" "English"
  [[ "$LANG_PICK" == English ]] && L=en || L=ru
  KEEP="$(t keep)"
  menu "$(t choose_shell)" SHELL_PICK "fish" "zsh" "bash" "$KEEP"
  menu "$(t choose_term)"  TERM_PICK  "kitty" "foot" "alacritty" "$KEEP"
  yn "$(t confirm_install)" || { t abort; echo; exit 0; }
  run mkdir -p "$STATE_DIR"
  ((DRY)) || echo "L=$L" > "$STATE_DIR/choices"
fi

# --- пакеты ---
t pkgs; echo
EXTRA=()
[[ "$SHELL_PICK" != "$KEEP" ]] && EXTRA+=("$SHELL_PICK")
[[ "$TERM_PICK"  != "$KEEP" ]] && EXTRA+=("$TERM_PICK")
((${#EXTRA[@]})) && run sudo pacman -S --needed --noconfirm "${EXTRA[@]}"
for f in "$REPO_DIR"/packages/*.txt; do
  [[ -e "$f" ]] || continue
  mapfile -t P < <(sed 's/#.*//' "$f" | tr -s ' \n' '\n' | grep -v '^$' || true)
  ((${#P[@]})) && run sudo pacman -S --needed --noconfirm "${P[@]}"
done

# --- шелл по умолчанию ---
if [[ "$SHELL_PICK" != "$KEEP" ]] && command -v "$SHELL_PICK" >/dev/null; then
  SP="$(command -v "$SHELL_PICK")"
  if [[ "$SHELL" != "$SP" ]]; then echo "$(t chsh) $SP"; run chsh -s "$SP"; fi
fi

# --- симлинки конфигов ---
t linking; echo
BK="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
link() {
  local src="$1" dst="$2"
  if [[ -e "$dst" || -L "$dst" ]]; then
    [[ "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]] && return 0
    if ((FORCE)); then   # только с явным --force: старое переносится в бэкап, не удаляется
      run mkdir -p "$BK"; run mv "$dst" "$BK/"; echo "$(t backup) $dst"
    else
      echo "$(t skip) $dst"; SKIPPED=1; return 0
    fi
  fi
  run mkdir -p "$(dirname "$dst")"; run ln -s "$src" "$dst"
}
SKIPPED=0
for d in "$REPO_DIR"/config/*/; do
  [[ -d "$d" ]] || continue
  link "${d%/}" "$HOME/.config/$(basename "$d")"
done
# команда управления: kaze update / check / version
link "$REPO_DIR/scripts/cli.sh" "$HOME/.local/bin/$PROJECT_NAME"

# --- обои (опционально, только при первой установке) ---
if ((!UPDATE)) && [[ -d "$REPO_DIR/wallpapers" ]] && yn "$(t ask_wall)"; then
  if [[ -d "$REPO_DIR/.git" ]]; then run git -C "$REPO_DIR" sparse-checkout add wallpapers; fi
  W="$HOME/Pictures/Wallpapers"; run mkdir -p "$W"
  run cp -rn "$REPO_DIR"/wallpapers/. "$W"/ || true
  echo "$(t wall_done) $W"
fi

((SKIPPED)) && { t skipped_hint; echo; }
t done; echo
