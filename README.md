# kaze

Минималистичные дотфайлы для CachyOS + niri. Быстро, без лишнего.

## Установка
```
curl -fsSL https://raw.githubusercontent.com/misteryadolf-ai/prtoject/main/bootstrap.sh | bash
```
Проверить без изменений: `~/.local/share/kaze/install.sh --dry-run`

## Структура
- `config/` — конфиги (симлинки в ~/.config)
- `packages/` — списки пакетов с комментариями
- `wallpapers/` — обои (скачиваются по желанию)
- `lib/` — переводы и функции установщика
- `scripts/bench.sh` — замеры RAM/загрузки

## Обновление
```
kaze update    # скачать новую версию и применить
kaze check     # проверить, есть ли обновление
kaze version
```
Если правил файлы в репозитории вручную, `update` остановится и попросит сначала `git stash`.

## Установка вручную
```
git clone https://github.com/misteryadolf-ai/prtoject.git ~/.local/share/kaze
bash ~/.local/share/kaze/install.sh --dry-run   # посмотреть, что будет сделано
bash ~/.local/share/kaze/install.sh
```
