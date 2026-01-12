# CMS
Backend CMS system with transactional scheduled publishing, JWT auth, and public catalog API.
# CMS Project - Content Management System

## Architecture Overview

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   Client    │────▶│   API (8080) │────▶│  PostgreSQL │
│   (Future)  │◀────│  Spring Boot │◀────│   Database  │
└─────────────┘     └──────────────┘     └─────────────┘
                           │                     ▲
                           │                     │
                    ┌──────────────┐            │
                    │    Worker    │────────────┘
                    │ (Scheduler)  │
                    └──────────────┘
```

### Components

1. **API Module** (`api/`)
   - Spring Boot REST API
   - JWT-based authentication
   - Role-based access control (Admin/Editor/Viewer)
   - Public catalog API
   - Health checks

2. **Worker Module** (`worker/`)
   - Scheduled publishing service
   - Runs every minute
   - Idempotent and concurrency-safe
   - Auto-publishes scheduled lessons

3. **Database**
   - PostgreSQL 16
   - Flyway migrations
   - Comprehensive constraints and indexes


###  Database Schema & Migrations
- Complete domain model with all entities
- Multi-language support (programs & lessons)
- Asset management (posters & thumbnails)
- Publishing workflow constraints
- Performance indexes
- Seed data with examples

###  Authentication & Authorization
- JWT-based authentication
- Role-based access control (RBAC)
- Three roles: Admin, Editor, Viewer
- Secure password hashing (BCrypt)

###  Worker Service
- Scheduled lesson publishing (every minute)
- Idempotent operations
- Concurrency-safe with database locks
- Automatic program status updates
- Transaction management

###  Public Catalog API
- GET /api/catalog/programs (with filters & pagination)
- GET /api/catalog/programs/{id}
- Cache headers (5 minutes)
- Published-only content

###  Infrastructure
- Docker Compose setup
- Multi-stage Docker builds
- Health checks
- Database connection pooling
- Structured logging

## Prerequisites

- Docker & Docker Compose
- Java 17+ (for local development)
- Maven 3.9+ (for local development)

## Quick Start

### 1. Start All Services

```bash
cd cms-project
docker compose up --build
```

This will start:
- PostgreSQL database on port 5432
- API service on port 8080
- Worker service (background)

### 2. Wait for Services to be Ready

The API will automatically run Flyway migrations and seed the database.

Check health:
```bash
curl http://localhost:8080/health
```

### 3. Login

Use the seeded credentials:

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"editor@example.com","password":"editor123"}'
```

Response:
```json
{
  "token": "eyJhbGc...",
  "email": "editor@example.com",
  "role": "editor"
}
```

### 4. Test Public Catalog API

```bash
# Get all published programs
curl http://localhost:8080/api/catalog/programs

# Get specific program
curl http://localhost:8080/api/catalog/programs/{program-id}

# Filter by language
curl "http://localhost:8080/api/catalog/programs?language=te&page=0&limit=10"
```

## Seed Data

The seed includes:

### Users
- **Admin**: `admin@example.com` / `admin123`
- **Editor**: `editor@example.com` / `editor123`
- **Viewer**: `viewer@example.com` / `viewer123`

### Programs
1. **Advanced Mathematics for Beginners** (Telugu, multi-language)
   - 2 published lessons
   - 1 scheduled lesson (publishes in 2 minutes after seed)
   - 1 draft lesson

2. **Programming Fundamentals** (English)
   - 1 published lesson
   - 1 draft lesson

### Topics
- Mathematics
- Science
- Language Learning
- Programming

## Database Migrations

Migrations are located in `api/src/main/resources/db/migration/`:

- `V1__Initial_Schema.sql` - Core schema
- `V2__Seed_Data.sql` - Sample data

Flyway runs automatically on application startup.

## Worker Demo

The worker runs every minute and checks for scheduled lessons. To test:

1. A lesson is seeded with `publish_at` = 2 minutes from seed time
2. Watch the worker logs:
   ```bash
   docker logs -f cms-worker
   ```
3. After 2 minutes, you'll see:
   ```
   Found 1 lessons ready to publish
   Publishing lesson ...
   Successfully published lesson ...
   ```

4. Verify via catalog API - the lesson will now appear in published list

## API Endpoints

### Authentication
- `POST /api/auth/login` - Login and get JWT token

### Public Catalog (No Auth)
- `GET /api/catalog/programs` - List published programs
  - Query params: `language`, `topicId`, `page`, `limit`
- `GET /api/catalog/programs/{id}` - Get program details

### Health
- `GET /health` - Service health check
- `GET /actuator/health` - Spring Boot Actuator health

## Database Schema

### Key Tables
- **users** - Authentication & authorization
- **programs** - Top-level content programs
- **topics** - Content categories
- **program_topics** - Many-to-many relationship
- **terms** - Program subdivisions
- **lessons** - Individual content pieces
- **program_assets** - Program posters (multi-variant)
- **lesson_assets** - Lesson thumbnails (multi-variant)

### Enums
- `program_status`: draft | published | archived
- `lesson_status`: draft | scheduled | published | archived
- `content_type`: video | article
- `asset_variant`: portrait | landscape | square | banner
- `user_role`: admin | editor | viewer

## Development

### Local Run (without Docker)

1. Start PostgreSQL:
   ```bash
   docker compose up db
   ```

2. Run API:
   ```bash
   cd api
   mvn spring-boot:run
   ```

3. Run Worker:
   ```bash
   cd worker
   mvn spring-boot:run
   ```

### Environment Variables

**API:**
- `DB_HOST` - Database host (default: localhost)
- `DB_PORT` - Database port (default: 5432)
- `DB_NAME` - Database name (default: cms_db)
- `DB_USER` - Database user (default: cms_user)
- `DB_PASSWORD` - Database password (default: cms_password)
- `JWT_SECRET` - JWT signing key (required in production)
- `CORS_ORIGINS` - Allowed CORS origins

**Worker:**
- Same DB_ variables as API
- `PUBLISH_CRON` - Cron expression (default: every minute)

## Stopping Services

```bash
docker compose down

# Remove volumes (clears database)
docker compose down -v
```


## Core Design Decisions

### 1. Normalized Asset Tables
Chose normalized tables (`program_assets`, `lesson_assets`) over JSON columns for:
- Better query performance
- Database-enforced uniqueness
- Easier indexing

### 2. Pessimistic Locking for Worker
Used `PESSIMISTIC_WRITE` lock mode for scheduled lessons to ensure:
- No duplicate publishes
- Safe concurrent worker execution
- Transaction isolation

### 3. Flyway Migrations
Chosen over Hibernate auto-DDL for:
- Version control of schema changes
- Reproducible deployments
- Safe production migrations

### 4. JWT Authentication
Stateless authentication with:
- Role-based authorization
- 24-hour token expiration
- Secure key signing
