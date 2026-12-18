# ЛР6 — NFV / SFC

Материалы отчёта и доказательства выполнения лабораторной работы 6.

## Состав каталога

- `ЛР6_Ложкин_МВ_269003.docx` — отчёт для сдачи.
- `ЛР6_Ложкин_МВ_269003.md` — редактируемая версия отчёта.
- `screenshots/` — 12 исходных снимков терминала, использованных в отчёте.

Архив содержит отчёт и доказательства. Рабочие файлы стенда (`lab6.clab.yml`, `vnffg.yaml`, `vnfm.sh`, `nfvo.py`, `descriptors/`, `vnf/`, `scripts/`) остаются в локальном проекте `~/nfv-labs-lozhkin/lab6` и должны быть добавлены в этот каталог отдельно. Не заменяйте ими уже существующие рабочие файлы.

## Параметры стенда

- ИСУ: `269003`
- `STUDENT=lozhkin`, `N=3`
- OpenDaylight: `10.106.3.100`
- client1: `10.3.6.11`
- client2: `10.3.6.12`
- server: `10.3.6.100`
- VNF: `fw2`, `shaper1`
- Shaper: TBF `13 Mbit`
- Финальная HTTP-проверка client1: `200`
- iperf3 reverse, 4 потока, 10 секунд: около `1.52 Gbit/s` на получателе

## Публикация в GitHub

Рекомендуемое имя приватного репозитория: `nfv-labs-lozhkin`.

Если локальный Git-репозиторий уже создан в `~/nfv-labs-lozhkin`, распакуйте архив в существующую папку проекта с объединением каталога `lab6` и сохранением текущих конфигураций/скриптов.

```bash
cd ~/nfv-labs-lozhkin
git status
git diff -- lab6
git add lab6
git diff --cached --stat
git commit -m "lab6: add SFC and VNF lifecycle evidence"
git remote -v
git branch --show-current
```

Если `origin` ещё не настроен:

```bash
git remote add origin https://github.com/<USERNAME>/nfv-labs-lozhkin.git
git branch -M main
git push -u origin main
```

Если `origin` уже существует:

```bash
git branch -M main
git push -u origin main
```

Для HTTPS GitHub при запросе пароля использует Personal Access Token (PAT), а не пароль учётной записи. Создайте Fine-grained token с доступом только к репозиторию `nfv-labs-lozhkin` и разрешением Contents: Read and write. Не вставляйте токен в URL, README или исходники.

## Проверка перед публикацией

```bash
git status --short
grep -RniE '(BEGIN .*PRIVATE KEY|password|token|secret)' lab6 \
  --exclude='*.docx' --exclude='*.png' --exclude='*.md'
```

Проверьте найденные строки вручную. Не публикуйте приватные ключи, личные токены, SSH-ключи, реальные пароли и локальные файлы `.env`.
