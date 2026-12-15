# Скиллы Claude для презентаций и страниц

Набор, с которым мы делаем презентации, лендинги и страницы в Claude так, чтобы выглядело как работа агентства, а не нейросети.

Главный скилл здесь **agency-design**: он грузится первым и сам подключает остальные по таблице «0.1 Связка скиллов». В репозитории лежат только мои скиллы. Остальные скрипт установки скачивает из оригинальных репозиториев авторов, поэтому у тебя всегда свежие версии.

## Установка (Claude Code)

Нужен `git`. Склонируй репозиторий и запусти скрипт.

Windows (PowerShell):
```powershell
git clone https://github.com/RolloTomazzi/claude-presentation-skills.git
cd claude-presentation-skills; .\install.ps1
```

macOS / Linux:
```bash
git clone https://github.com/RolloTomazzi/claude-presentation-skills.git
cd claude-presentation-skills && bash install.sh
```

Скиллы ставятся в `~/.claude/skills/` (другую папку можно задать переменной `CLAUDE_SKILLS_DIR`). После установки перезапусти Claude Code. Для обновления запусти скрипт ещё раз.

## Что внутри

| Скилл | Зачем | Откуда |
|---|---|---|
| agency-design | главный: процесс, композиция, кириллические шрифты, типографика, анти-AI каталог, презентации, чек-лист | этот репозиторий (+ `references/recipes.md`, `references/AI-RULES.md`) |
| 21st-ui | компоненты и логотипы с 21st.dev | этот репозиторий |
| frontend-slides | HTML-презентации, превью стилей, конвертация .pptx | [zarazhangrui/frontend-slides](https://github.com/zarazhangrui/frontend-slides) |
| pptx | файлы PowerPoint | [anthropics/skills](https://github.com/anthropics/skills) |
| canvas-design | обложки, постеры, графика PNG/PDF | [anthropics/skills](https://github.com/anthropics/skills) |
| algorithmic-art | генеративные фоны | [anthropics/skills](https://github.com/anthropics/skills) |
| taste-skill | арт-направления, уход от шаблонного вида | [Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) |
| ui-ux-pro-max | база стилей, палитр, шрифтов, UX-правил | [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) |
| impeccable | критика, аудит, полировка перед сдачей | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) |
| animate, emil-design-eng, find-animation-opportunities, animation-performance, animation-vocabulary, review-animations, improve-animations | анимация и полировка интерфейса | [emilkowalski/skill](https://github.com/emilkowalski/skill) |
| grill-me | Claude расспрашивает по замыслу, пока не прояснится | [robmitt/grill-me-skill](https://github.com/robmitt/grill-me-skill) |

Список источников лежит в `skills.txt`. Чтобы добавить или убрать скилл, поправь строку там.

## Как пользоваться

Просто попроси: «сделай презентацию про …» или «сверстай лендинг …». agency-design подхватится сам. Если не подхватился, напиши «используй agency-design».

Для графиков на слайдах в Claude есть встроенный скилл dataviz, ставить его не нужно.

## Примечания

- Скрипты ничего не запускают из скачанных репозиториев, только копируют папки скиллов.
- `references/AI-RULES.md` — правила AI-RULES v3 Германа Шарнина ([@sharnin.german](https://youtube.com/@sharnin.german)).
