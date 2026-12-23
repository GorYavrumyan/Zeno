# Zeno — редактор кода со встроенным браузером

[![Ошибки и идеи](https://img.shields.io/github/issues/GorYavrumyan/Zeno)](https://github.com/GorYavrumyan/Zeno/issues)
[![Звёзды](https://img.shields.io/github/stars/GorYavrumyan/Zeno)](https://github.com/GorYavrumyan/Zeno/stargazers)
[![Лицензия MIT](https://img.shields.io/badge/license-MIT-8B5CF6)](LICENSE.txt)

<p align="center">
  <img alt="Логотип Zeno" src="resources/win32/Zeno.png" width="220">
</p>

## О репозитории

В этом репозитории разрабатывается **Zeno** — редактор кода на основе [Code - OSS](https://github.com/microsoft/vscode), открытого исходного кода Visual Studio Code. Цель проекта простая: писать код, смотреть сайты и видео, не выходя из одного окна.

Zeno — независимый проект. Он не является продуктом Microsoft и не поддерживается этой компанией.

## Zeno

Zeno сохраняет привычный интерфейс VS Code: редактор, терминал, отладку, работу с Git и расширения. К этому добавлены собственные изменения.

### Встроенный браузер

- Основан на `WebContentsView` из Electron, а не на `iframe`.
- Представляется сайтам как обычный Chrome, поэтому YouTube и Shorts воспроизводятся прямо в редакторе.
- Вкладки, история, избранное, поиск по странице, масштаб и DevTools достались от браузера VS Code.

Чтобы открыть его, нажми `Ctrl + Shift + P`, введи `Browser` и выбери команду открытия встроенного браузера (не `Simple Browser`).

### Меньше лишнего

- Встроенный помощник Copilot убран, функции ИИ выключены по умолчанию.
- Телеметрия выключена по умолчанию.
- Из сборки исключены расширения `ipynb`, `markdown-math`, `mermaid-markdown-features`, `notebook-renderers`, `pdf-preview`, `tunnel-forwarding`, `microsoft-authentication` и тестовые расширения.

### Свой стиль

- Фиолетовый логотип Zeno.
- Большой набор иконок для разных типов файлов.

## Сборка из исходников (Windows)

### Что понадобится

- [Git](https://git-scm.com)
- [Node.js](https://nodejs.org) 24.23.0 или новее в пределах 24-й версии
- [pnpm](https://pnpm.io)
- [Python](https://www.python.org)
- Visual Studio 2022 с инструментами C++ и библиотеками с устранением рисков Spectre (x64/x86)

### Команды

```powershell
git clone https://github.com/GorYavrumyan/Zeno.git
cd Zeno
pnpm install
pnpm run compile
.\scripts\code.bat
```

Первая установка и сборка занимают заметное время.

### Быстрая пересборка во время разработки

```powershell
pnpm run watch
```

## Структура проекта

| Папка | Что внутри |
|---|---|
| `src/` | Исходный код редактора и браузера |
| `extensions/` | Встроенные расширения |
| `build/` | Скрипты сборки и установщика |
| `resources/` | Иконки и другие ресурсы |
| `scripts/` | Скрипты запуска и регистрации иконок |

## Планы

- [ ] Своя стартовая страница
- [ ] Кнопка браузера на боковой панели
- [ ] Блокировщик рекламы
- [ ] Усыпление неактивных вкладок
- [ ] Магазин расширений Open VSX
- [ ] Установщик для Windows

## Как помочь проекту

- [Сообщить об ошибке или предложить идею](https://github.com/GorYavrumyan/Zeno/issues)
- Отправить исправление через [Pull Request](https://github.com/GorYavrumyan/Zeno/pulls)
- Поставить звезду репозиторию

## Благодарности

Zeno построен на работе команды и участников проекта [Visual Studio Code](https://github.com/microsoft/vscode).

## Лицензия

Copyright (c) Microsoft Corporation. All rights reserved.

Licensed under the [MIT](LICENSE.txt) license.
