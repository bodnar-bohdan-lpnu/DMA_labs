# Smart Planter API

Бекенд для «Розумного вазонка» на FastAPI + SQLite. Кожні 5 секунд оновлює стан вазонка (зменшує вологість та температуру) і пише подію в історію. Поточний стан надсилається в MQTT-топік `smart/planter/state` на публічний брокер HiveMQ.

## Запуск
```bash
cd smart_planter_backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

API буде доступне на `http://127.0.0.1:8000/docs`.

## Основні маршрути
- `POST /auth/register` — реєстрація `email`, `password`, `name`, повертає токен.
- `POST /auth/login` — логін за поштою/паролем, повертає токен.
- `GET /profile` — дані користувача (потрібен `Authorization: Bearer <token>`).
- `GET /state` — поточний стан вазонка.
- `POST /water` — ручний полив, додає фіксовану кількість вологості на бекенді (потрібен токен).
- `POST /heat` — підіймає температуру на фіксовану величину до верхньої межі (потрібен токен).
- `GET /history` — останні події (за замовчуванням 20).
- Автопідтримка: фоновий цикл зменшує показники, але не дає впасти нижче порогів `maintain_min_humidity`/`maintain_min_temperature` (див. `config.py`), додаючи запис `auto_maintain` в історію.

## Нотатки
- База зберігається у файлі `planter.db` поруч із застосунком.
- MQTT публікація необов’язкова: якщо брокер недоступний, запити продовжать працювати.
