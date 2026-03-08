# Сборка NetAdmin в .exe (Windows)

## Предварительные требования

1. **LÖVE (Love2D)** — скачайте с https://love2d.org/
   - Установите в стандартную папку (например, `C:\Program Files\LOVE\`)
   - Запустите игру через `love q:\gameclub` для проверки

2. **Шрифт** — в проекте должен быть `assets/font.ttf`
   - Создайте папку `assets`, если её нет
   - Положите любой .ttf (например, [Noto Sans](https://fonts.google.com/noto/specimen/Noto+Sans) или [Open Sans](https://fonts.google.com/specimen/Open+Sans))

---

## Способ 1: Build-Love (рекомендуется, один клик)

1. Скачайте **Build-Love**: https://itamde.itch.io/build-love
2. Распакуйте архив
3. Скопируйте папку `q:\gameclub` в папку Build-Love
4. Запустите `Build.bat` (или `build.bat`)
5. Готовый `NetAdmin.exe` появится в папке сборки

---

## Способ 2: LoveShack (через GitHub)

1. Скачайте LoveShack: https://github.com/Pharap/LoveShack/releases
2. Создайте .love-файл (см. способ 3, шаг 1)
3. Перетащите `NetAdmin.love` на LoveShack
4. Получите `NetAdmin.exe`

---

## Способ 3: Ручная сборка (через .love)

### Шаг 1: Создать .love-файл

В PowerShell из папки `q:\gameclub`:

```powershell
# Архивировать только нужные файлы (без .git, build-скриптов и т.д.)
Compress-Archive -Path main.lua, conf.lua, src, lib, assets -DestinationPath NetAdmin.zip
Rename-Item NetAdmin.zip NetAdmin.love
```

Или вручную:
- Создайте ZIP-архив
- Добавьте в корень: `main.lua`, `conf.lua`, папки `src`, `lib`, `assets`
- Переименуйте `NetAdmin.zip` в `NetAdmin.love`

### Шаг 2: Превратить .love в .exe

1. Найдите `love.exe` (например, `C:\Program Files\LOVE\love.exe`)
2. В командной строке (cmd):

```cmd
cd /d "C:\Program Files\LOVE"
copy /b love.exe + "Q:\gameclub\NetAdmin.love" "Q:\gameclub\NetAdmin.exe"
```

3. Или используйте любой инструмент слияния (например, [7-Zip SFX](https://www.7-zip.org/) или [LoveShack](https://github.com/Pharap/LoveShack))

**Важно:** команда `copy /b` создаёт «склеенный» exe, но он будет работать только если LÖVE установлен (exe ищет DLL). Для полностью автономного exe используйте Build-Love или LoveShack.

---

## Способ 4: love-release (через LuaRocks)

Если установлен Lua и LuaRocks:

```bash
luarocks install love-release
cd q:\gameclub
love-release -W 64
```

Будет создана папка `release` с Windows-сборкой.

---

## Рекомендация

Используйте **Build-Love** — он создаёт автономный .exe со всеми DLL и не требует LÖVE на целевом ПК.
