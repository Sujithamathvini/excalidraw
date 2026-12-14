# Whiteboard

An Excalidraw-style whiteboard with folders, built with React (Vite + TypeScript) and Spring Boot.

```
whiteboard/
├── .devcontainer/       setup for GitHub Codespaces (cloud dev machine)
├── docker-compose.yml   PostgreSQL + Adminer (database UI)
├── frontend/            React + TypeScript, run with Vite
├── backend/             Spring Boot (you generate the base project, see step 3)
└── scripts/             generate-backend.sh: does step 3 from the terminal
```

---

## Which setup should I use?

| Your laptop | Use |
|---|---|
| 8 GB RAM or more | **Option A: local with Docker** (steps 1–6 below) |
| 4 GB RAM | **Option B: GitHub Codespaces** for backend work (everything runs in the cloud, your laptop only runs the browser) |
| 4 GB RAM, offline | **Option C: local without Docker** (native PostgreSQL, no IntelliJ) |

Frontend-only work (Phase 1, the canvas) is light: just `cd frontend && npm install && npm run dev` locally on any laptop.

---

## Option B: GitHub Codespaces (recommended on 4 GB RAM)

A codespace is a cloud computer (2 cores, 8 GB RAM) with VS Code in your browser.
The free GitHub plan includes 60 hours a month on that machine size. Java 21, Node 22 and Docker
are installed automatically from `.devcontainer/devcontainer.json`.

1. Put this folder on GitHub (step 6 below). Without Git installed you can also create the repo on
   github.com and use **Add file → Upload files**, then drag in everything inside `whiteboard/`
   (including the `.devcontainer` folder).
2. On the repo page: **Code → Codespaces → Create codespace on main**. The first start takes a few minutes.
3. In the codespace terminal:
   ```bash
   docker compose up -d                 # database
   bash scripts/generate-backend.sh     # creates the Spring Boot project in backend/
   cd backend && ./mvnw spring-boot:run
   ```
4. Open a second terminal (the **+** button) and run:
   ```bash
   cd frontend && npm run dev
   ```
   The **Ports** tab shows a globe icon next to 5173. Click it to open the app.
5. Commit and push from the **Source Control** panel on the left, or with `git` in the terminal.

Save your free hours: **stop the codespace when you're done** (github.com/codespaces → … → Stop).
It also stops by itself after 30 minutes idle. Delete old codespaces you no longer need, since stored
codespaces use up the free 15 GB of storage.

---

## Option C: local without Docker (4 GB RAM, offline)

1. Install PostgreSQL for Windows from https://www.postgresql.org/download/windows/.
   In the installer you can untick **pgAdmin** and **Stack Builder** to save space and memory.
2. Open **SQL Shell (psql)** from the Start menu, log in as `postgres`, and run:
   ```sql
   CREATE USER whiteboard WITH PASSWORD 'whiteboard';
   CREATE DATABASE whiteboard OWNER whiteboard;
   ```
3. Skip step 2 below (Docker). Everything else is the same: `application.yml` already points to `localhost:5432`.
4. Keep memory free: use VS Code instead of IntelliJ, close extra browser tabs, and limit the backend's memory:
   `./mvnw spring-boot:run -Dspring-boot.run.jvmArguments="-Xmx384m"`
5. Optional: in Windows **Services**, set "postgresql-x64-…" to **Manual** so it only runs when you start it.

---

## Option A: local with Docker

### 1. Install the tools (one time)

| Tool | Check it works | Notes |
|---|---|---|
| Git | `git --version` | https://git-scm.com |
| JDK 21 or newer | `java -version` | Eclipse Temurin is a good free build |
| Node.js 22 or 24 (LTS) | `node -v` | Vite needs 20.19+ or 22.12+ |
| Docker Desktop | `docker --version` and `docker compose version` | See below |
| IntelliJ IDEA Community or VS Code | | |

**Docker Desktop on Windows**

1. Open PowerShell as Administrator and run `wsl --install` (or `wsl --update` if WSL is already there). Restart the PC.
2. Download Docker Desktop from https://www.docker.com/products/docker-desktop/ and run the installer. Keep "Use WSL 2" selected.
3. Start Docker Desktop and wait for the whale icon to say it is running. Signing in is optional.
4. Test in a new terminal: `docker run hello-world`

If Docker says virtualization is disabled, turn on "Intel VT-x" or "AMD-V / SVM" in your BIOS settings.

On a Mac, download the Apple Silicon or Intel build of Docker Desktop and drag it to Applications.

### 2. Start the database

From the `whiteboard` folder:

```bash
docker compose up -d     # downloads PostgreSQL the first time, then starts it
docker compose ps        # whiteboard-db should say "healthy"
```

Open http://localhost:8081 to see the database in Adminer
(System: PostgreSQL, Server: `postgres`, User / Password / Database: `whiteboard`).
It is empty until the backend runs Flyway in step 4.

### 3. Generate the backend

Go to https://start.spring.io and choose:

- Project: **Maven**, Language: **Java**, Spring Boot: latest stable 4.x
- Group: `com.example`, Artifact: `whiteboard`, Package name: `com.example.whiteboard`
- Java: **21** (or 25)
- Dependencies: **Spring Web**, **Spring Data JPA**, **PostgreSQL Driver**, **Flyway Migration**, **Validation**, **Spring Boot DevTools**

Do not add Spring Security yet. It locks every endpoint by default, and it comes in Phase 2.

Shortcut: if you have Git Bash (Windows) or any Linux/Mac terminal, `bash scripts/generate-backend.sh` does all of this step for you.

Click Generate, unzip, and copy everything inside the downloaded `whiteboard` folder into `whiteboard/backend/`.
It merges with the files already there. Then **delete `backend/src/main/resources/application.properties`**,
because `application.yml` replaces it.

### 4. Run the backend

```bash
cd backend
./mvnw spring-boot:run          # Windows PowerShell: .\mvnw spring-boot:run
```

Or open the `backend` folder in IntelliJ and run `WhiteboardApplication`.
On startup Flyway creates the tables from `db/migration/V1__init.sql`.
Check http://localhost:8080/api/health, which should show `"status":"ok"`.

### 5. Run the frontend

In a second terminal:

```bash
cd frontend
npm install       # first time only
npm run dev
```

Open http://localhost:5173. You should see four green ticks: React, Spring Boot, PostgreSQL, and the Flyway tables.

### 6. Put it on GitHub

Create an **empty** repository on github.com called `whiteboard` (no README, no .gitignore), then:

```bash
cd whiteboard
git init
git add .
git commit -m "Phase 0: project skeleton"
git branch -M main
git remote add origin https://github.com/<your-username>/whiteboard.git
git push -u origin main
```

---

## Daily commands

| What | Command |
|---|---|
| Start database | `docker compose up -d` |
| Stop database (keeps data) | `docker compose down` |
| Wipe database and start fresh | `docker compose down -v` |
| Database logs | `docker compose logs -f postgres` |
| Backend | `cd backend && ./mvnw spring-boot:run` |
| Frontend | `cd frontend && npm run dev` |

## Ports

| Port | Service |
|---|---|
| 5173 | React dev server (Vite) — open this one in the browser |
| 8080 | Spring Boot API |
| 5432 | PostgreSQL |
| 8081 | Adminer (database UI) |

## Troubleshooting

- **Port 5432 already in use**: you have PostgreSQL installed directly on your PC. Stop that service,
  or change the compose line to `"5433:5432"` and the JDBC URL in `application.yml` to `localhost:5433`.
- **Backend fails with "Connection refused"**: the database isn't running. Run `docker compose up -d` and wait for "healthy".
- **Red ✗ on the React page**: open http://localhost:8080/api/health directly to see the real error.
- **Changed `V1__init.sql` after it already ran**: Flyway will refuse to start. Never edit an applied migration;
  add `V2__...sql` instead. While still experimenting, `docker compose down -v` resets everything.
