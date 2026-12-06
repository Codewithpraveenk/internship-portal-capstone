# Internship Portal Capstone

Search and filter internship listings, inspect a role, then apply from an accessible, responsive form. The Express API loads five EdVyro demo listings and saves applications to SQLite.

[Watch the two-minute walkthrough](./walkthrough.mp4)

## Run locally

Requires Node.js 24 or newer.

```sh
npm ci
npm start
```

Open [the local portal](http://127.0.0.1:3000/). Use fictional details when applying. Run `npm test` for the HTTP integration tests.

## Deploy with Docker

```sh
docker build -t internship-portal .
docker volume create internship-data
docker run --rm -p 127.0.0.1:3000:3000 -v internship-data:/data internship-portal
```

For a hosted deployment, run the container behind an HTTPS reverse proxy. Mount durable storage at `/data` with write access for UID 1000 and keep the SQLite database on a single application instance. Use `/readyz` for the platform health check. Back up the database through SQLite-aware tooling and verify restore before relying on the backup. The server runs as a non-root user. On Railway, attach a volume at `/data` before deployment and set `RAILWAY_RUN_UID=0` so the entrypoint can set volume ownership before dropping privileges. Use one replica.

| Variable | Default outside Docker | Purpose |
| --- | --- | --- |
| `HOST` | `127.0.0.1` | Listen address |
| `PORT` | `3000` | HTTP port |
| `DB_PATH` | `data/internships.sqlite` | SQLite file |
| `TRUST_PROXY_HOPS` | `0` | Set to the exact fixed proxy hop count only when direct access is blocked |
| `ADMIN_TOKEN` | Unset | Optional bearer token for internship writes |
| `NODE_ENV` | Unset | Set to `production` for HTTPS deployments |

The server creates the schema and imports the seed once when the database is first initialized. To create a fresh local dataset, start with a new `DB_PATH`.

## API and operations

| Endpoint | Behavior |
| --- | --- |
| `GET /healthz` | Liveness |
| `GET /readyz` | SQLite readiness |
| `GET /api/internships?page=1&limit=10` | Paginated listings |
| `GET /api/internships/:id` | Listing details |
| `POST /api/internships/:id/applications` | Validate and store an application |
| `POST /api/internships` | Create a listing with administrator authorization |
| `PUT/PATCH/DELETE /api/internships/:id` | Edit or delete a listing with administrator authorization |

Application inputs include name, email, a short statement, and an optional HTTPS portfolio URL. A duplicate application returns HTTP 409. The API uses parameterized SQL, strict input validation, Helmet response headers, and per-IP rate limits. The browser and API share an origin, avoiding a separate cross-origin configuration.

Each request receives a correlation ID. JSON logs capture method, route template, HTTP status, and duration. Applicant records, raw URLs, query strings, and credentials stay out of request logs. The API provides no public application-read endpoint. The default rate-limit counters live in the single server process.

## Quality checks

See [test evidence](./TEST-EVIDENCE.md) for results, measurement context, and the mobile screenshot. The [EdVyro capstone guide](https://edvyro.in/datasets/task-kits/full-stack-development-task-4) and [integration fixtures](https://edvyro.in/datasets/source-materials/internship-records-sample.json) are the milestone references.
