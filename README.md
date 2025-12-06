# Розумний вазонок

Монорепозиторій для лабораторних робіт (Flutter + FastAPI) із темою «Розумний вазонок». Містить:
- `smart_planter_app` — мобільний застосунок Flutter (Riverpod, MQTT, локальне кешування, підключення до бекенду).
- `smart_planter_backend` — FastAPI + SQLite + MQTT публікація стану.
- `smart_planter_flash_plugin` — власний Flutter-плагін для керування ліхтариком (Android, MethodChannel).

## Функціонал
- Реєстрація/логін із токеном (гібрид: онлайн запит на API, офлайн фолбек на локальні дані).
- Автологін при наявності сесії, попередження про офлайн.
- Автооновлення стану кожні 5 секунд із бекенду + кеш для офлайн режиму.
- MQTT підписка на `smart/planter/state` (HiveMQ) для живих показників.
- Історія взаємодій (API + локальні записи), ручний полив із відправкою на бекенд.
- Секретний ліхтарик: довге натискання на привітання на головному екрані вмикає/вимикає Torch (Android).

## Запуск бекенду
```bash
cd smart_planter_backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```
API: `http://127.0.0.1:8000/docs`. Бекенд кожні 5 секунд зменшує вологість/температуру, публікує стан у MQTT.

## Запуск мобільного застосунку
```bash
cd smart_planter_app
flutter pub get
flutter run
```
- Для Android-емулятора базова адреса API: `http://10.0.2.2:8000` (`defaultApiBase` у `lib/app_dependencies.dart`).
- Для реального девайса змініть базу на IP машини з бекендом.
- Тести: `flutter test`.

## Плагін ліхтаря
- Код: `smart_planter_flash_plugin`.
- Підключений у `smart_planter_app/pubspec.yaml` через локальний `path`.
- Метод для виклику: `SmartPlanterFlash.toggle(enable: true/false)`. У UI — довге натискання на привітання на головній сторінці.

## Гілки
- `lab2`…`lab7` — послідовні етапи робіт (мерджені у `main`).

## Коротко про структуру застосунку
- Держання стану: Riverpod (`authController`, `planterProvider`, `flashController`).
- Дані/репозиторії: `lib/data` (гібридна авторизація, робота з API, кеш у SharedPreferences).
- UI: екрани `login/register/home/profile`, адаптивні віджети <150 ліній, перевикористання компонентів (`AppShell`, `MetricsGrid`, `HistoryList`, `PrimaryButton` тощо).

Приємної роботи!
