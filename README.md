# Практическая работа №13 — Terraform и GitHub

Terraform управляет четырьмя ресурсами в публичном учебном репозитории
[devops-terraform-lab](https://github.com/Kuriso-kuri/devops-terraform-lab):

- репозиторий с README и Issues;
- защита main: одно одобрение, сброс одобрений при новых коммитах, правила для администратора;
- коллаборатор ba0baber с правом push;
- webhook для issues и pull_request, отключённый по завершении самостоятельной части.

## Требования

Terraform >= 1.6 (использован 1.17.3), провайдер integrations/github **6.7.5**,
Git и GitHub PAT classic с **public_repo** и **read:org**.
Дополнительное read:org потребовалось для чтения GraphQL-полей правила защиты:
при одном public_repo GitHub возвращал ошибку недостаточных scopes.
Токен задаётся через окружение, не сохраняется в файлах и истории команд.

## Воспроизведение

Размещайте рабочий проект в домашнем каталоге WSL и ограничьте доступ:

```bash
umask 077
cp terraform.tfvars.example terraform.tfvars
# Замените все заглушки в terraform.tfvars своими значениями.
read -r -s -p 'GitHub token: ' GITHUB_TOKEN
printf '\n'
export GITHUB_TOKEN
terraform init
terraform fmt -check
terraform validate
terraform plan -out=lab.tfplan
terraform show lab.tfplan
# Применять только после проверки всех действий плана.
terraform apply lab.tfplan
terraform plan -detailed-exitcode
rm -f lab.tfplan
unset GITHUB_TOKEN
```

Для новой инфраструктуры имя devops-terraform-lab должно быть свободно у владельца.
Для существующей требуется исходный state либо импорт каждого объекта по правилам
провайдера. Клонирование этого Git-репозитория не восстанавливает состояние Terraform.
Не запускайте apply поверх существующих ресурсов с пустым state.

## Выполненные проверки

1. Создание репозитория: план 1 add, затем успешный apply.
2. Приглашение принято. [PR №1](https://github.com/Kuriso-kuri/devops-terraform-lab/pull/1)
   сначала блокировался без review. Первое одобрение сброшено новым коммитом;
   после повторного одобрения PR слит, учебная ветка удалена.
3. [Issue №2](https://github.com/Kuriso-kuri/devops-terraform-lab/issues/2):
   доставка issues.opened с HTTP 200.
4. Drift: флажок dismiss_stale_reviews отключён вручную на GitHub, HCL не менялся.
   План предложил false -> true (0 add, 1 change, 0 destroy), код 2.
   После apply повторный план показал No changes, код 0.
5. Добавлено pull_request. [PR №3](https://github.com/Kuriso-kuri/devops-terraform-lab/pull/3):
   доставка pull_request.opened с HTTP 200; для этой проверки merge не требуется.
6. Webhook отключён через active=false. После создания
   [Issue №4](https://github.com/Kuriso-kuri/devops-terraform-lab/issues/4)
   прошло 46 секунд: до и после проверки по 4 доставки, новых нет.

Создание webhook и доставка события — разные проверки: успешный apply подтверждает
настройку ресурса, а HTTP 200 в Recent Deliveries подтверждает приём запроса endpoint.
Журнал GitHub хранит доставки только за последние три дня; доказательства сохранены в отчёте.
Канал учебный и публичный: используйте только искусственные данные, не публикуйте его URL.

## Совместимость провайдера

Указанная в методичке версия 6.7.2 не прошла terraform validate:
InternalValidate: github_actions_secret: No Update defined, must set ForceNew on destroy_on_drift.
До создания ресурсов закреплена исправленная версия 6.7.5; validate проходит.
[Обсуждение исправления](https://github.com/integrations/terraform-provider-github/issues/2855).
Выбранная версия и контрольные суммы записаны в .terraform.lock.hcl, который хранится в Git.

## Состояние и завершение

State, tfvars, сохранённые планы, токены и временные журналы исключены из Git.
sensitive скрывает URL в обычном выводе, но state и планы всё равно содержат его:
сохраняйте защищённый локальный каталог до защиты. Не выводите state webhook в отчёт.
Коды plan -detailed-exitcode: 0 — нет изменений, 1 — ошибка, 2 — требуется изменение.

До защиты сохраняются все четыре ресурса. После защиты требуется предусмотренная
методичкой очистка: удалить коллаборатора, webhook и защиту ветки через проверенный
план Terraform (0 add, 0 change, 3 destroy), сохранив сам репозиторий и state.
Полный destroy — отдельная необязательная операция; сейчас он не выполняется.
После окончательной очистки отзовите использованные PAT в GitHub.
