# Training API

Back-end Rails API para o SaaS "sistema operacional do atleta amador".

O foco do MVP e da arquitetura inicial e ajudar atletas amadores a manter consistencia por meio de planejamento semanal, check-ins diarios, ajustes de rotina, score de consistencia e comunidade.

## Stack

- Ruby 3.2.3
- Rails 8 API
- PostgreSQL
- JWT auth
- RSpec

## Rodando com Docker

O caminho recomendado para desenvolvimento e rodar tudo pelo Docker Compose.

Subir API + Postgres:

```bash
docker compose up api
```

A API fica disponivel em:

```text
http://localhost:3000
```

Health check:

```bash
curl http://localhost:3000/api/v1/health
```

Abrir console de desenvolvimento:

```bash
docker compose run --rm dev-console
```

Tambem funciona com `up`, embora `run` seja melhor para sessoes interativas:

```bash
docker compose up dev-console
```

Rodar testes:

```bash
docker compose up test
```

Abrir console de teste:

```bash
docker compose run --rm test-console
```

Abrir console em modo production local:

```bash
docker compose run --rm prod-console
```

Parar containers:

```bash
docker compose down
```

Parar e apagar o banco local:

```bash
docker compose down -v
```

## Rodando sem Docker

```bash
bundle install
bin/rails db:create db:migrate
bin/rails server
```

Variaveis uteis:

```bash
DATABASE_URL=postgres://postgres:postgres@localhost:5433/training_development
JWT_SECRET_KEY=change-me
```

## Endpoints MVP

Base URL: `/api/v1`

- `POST /auth/register`
- `POST /auth/login`
- `GET /auth/me`
- `GET /athlete_profile`
- `PATCH /athlete_profile`
- `GET /training_weeks`
- `POST /training_weeks`
- `GET /training_weeks/:id`
- `POST /training_weeks/:training_week_id/planned_sessions`
- `PATCH /planned_sessions/:id`
- `POST /planned_sessions/:planned_session_id/session_logs`
- `POST /daily_checkins`
- `GET /daily_checkins/today`
- `POST /recommendations/today`
- `GET /recommendations/today`
- `POST /recommendations/:id/accept`
- `POST /recommendations/:id/dismiss`
- `GET /consistency_scores/current_week`
- `GET /daily_loop/today`
- `GET /community/groups`
- `POST /community/groups`
- `POST /community/groups/:group_id/join`
- `GET /community/groups/:group_id/posts`
- `POST /community/groups/:group_id/posts`

## Exemplo rapido

```bash
curl -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Maria Runner",
    "email": "maria@example.com",
    "password": "password123",
    "athlete_profile": {
      "primary_sport": "running",
      "experience_level": "beginner",
      "main_goal": "First 10K with consistency",
      "main_obstacle": "work",
      "available_days_per_week": 3
    }
  }'
```

## Daily Consistency Loop

Criar ou atualizar o check-in do dia:

```bash
curl -X POST http://localhost:3000/api/v1/daily_checkins \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "energy_level": 3,
    "sleep_quality": 4,
    "fatigue_level": 2,
    "muscle_soreness": 2,
    "stress_level": 3,
    "motivation_level": 4,
    "available_minutes": 45,
    "planned_training": "easy",
    "training_completed": "not_yet",
    "training_perception": "not_applicable",
    "mood": "motivated",
    "notes": "Dia cheio, mas consigo treinar."
  }'
```

Gerar recomendacao do dia:

```bash
curl -X POST http://localhost:3000/api/v1/recommendations/today \
  -H "Authorization: Bearer $TOKEN"
```

Buscar o dashboard do loop diario:

```bash
curl http://localhost:3000/api/v1/daily_loop/today \
  -H "Authorization: Bearer $TOKEN"
```

Buscar score de consistencia da semana:

```bash
curl http://localhost:3000/api/v1/consistency_scores/current_week \
  -H "Authorization: Bearer $TOKEN"
```

## Principios de produto no backend

- O treino pode ser ajustado sem tratar o usuario como "falhou".
- Descanso recomendado tambem conta para consistencia.
- Dados estruturados primeiro, IA depois.
- Comunidade mede presenca e apoio, nao apenas performance.
- Multi-tenant preparado por `organizations` e `groups`.
