# HANDOFF — состояние проекта

Обновляется в конце каждой сессии. Новый ассистент/аккаунт продолжает отсюда.

## Текущий этап
stage/00-baseline

## Сделано
- [ ] Репозиторий создан, каркас залит
- [ ] scripts/audit.sh запущен, отчёт получен
- [ ] bench/baseline.txt снят (scripts/bench.sh)
- [ ] install.sh проверен в --dry-run
- [ ] install.sh проверен на чистой VM CachyOS

## Принятые решения
- Профили разделены через XDG_CONFIG_HOME (см. CLAUDE.md). Меню входа: niri.desktop и weston.desktop убраны владельцем через NoExtract в /etc/pacman.conf
- Стартовый конфиг niri берётся из /usr/share/doc/niri/default-config.kdl, дальше правим (раскладки us/ru/ua)
- Дистрибутив: CachyOS, WM: niri, терминал: kitty
- Обновление: команда kaze update (git pull --ff-only + install.sh --update), автообновление молча НЕ делаем; позже — уведомление «есть обновление»
- Установка: bootstrap.sh -> git clone (sparse) -> install.sh
- Язык установщика: ru/en, выбирается в начале (меню со стрелками, lib/menu.sh)
- Установщик спрашивает шелл (fish/zsh/bash) и терминал (kitty/foot/alacritty)
- README/комментарии на русском; fish остаётся по умолчанию
- Раскладки us/ru/ua; панели в v0.1 нет
- Тестировать установщик в VM или под отдельным пользователем, не на основной системе
- Обои: опционально, папка wallpapers/ в репо

## Идея на потом: переключение профилей
Владелец НЕ запускает системы одновременно, а переключается между AngelOS / RyokuOS / своей по настроению.
Нужен механизм профилей: сохранить текущее состояние (~/.config, юниты, пакеты) и переключаться без поломок.
Сначала получить отчёт scripts/audit.sh, потом проектировать.

## Открытые вопросы
- Название проекта (японское)
- Клавиша переключения раскладок (Alt+Shift / Super+Space / Caps)
- Что делать с остатками AngelOS и RyokuOS (см. scripts/audit.sh)
- Панель позже: waybar или лёгкая альтернатива

## Следующий шаг
Снять baseline, затем stage/01-base-system.

## Этапы
00-baseline · 01-base-system · 02-niri-core · 03-terminal-shell · 04-apps · 05-perf-tuning · 06-installer-polish
