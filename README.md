# LMS — Run & Debug in VS Code

This repository contains a Spring Boot backend and a Vite + React frontend. I added VS Code tasks and launch configurations so you can build, run and debug everything inside VS Code.

Important: your database schema name is already set to `lms` in `backend/src/main/resources/application.properties`.

## Backend — Quick commands

- Build (Maven bundled in repo):
```powershell
d:\Documents\cicd\lms\lms\backend\tools\apache-maven-3.9.6\bin\mvn.cmd -f d:\Documents\cicd\lms\lms\backend\pom.xml clean package -DskipTests
```
- Run packaged JAR:
```powershell
java -jar d:\Documents\cicd\lms\lms\backend\target\backend-0.0.1-SNAPSHOT.jar
```

### Run everything (MySQL + backend + frontend) with Docker Compose

If you prefer to run the app stack in containers (recommended for an isolated setup), run from the workspace root:

```powershell
docker compose up -d --build
```

Using docker-compose will start three services by default (containerized MySQL is mapped to host port 3307):
- MySQL (schema `lms`, root password: `Nandhu@05`) mapped to host port 3307
- Backend (Spring Boot) mapped to host port 8081
- Frontend (nginx serving Vite build) mapped to host port 5173

To view combined logs:

```powershell
docker compose logs -f
```

To stop and remove the containers:

```powershell
docker compose down --remove-orphans
```

## Debug / attach (VS Code)

I added two debug-friendly start options in `.vscode/tasks.json`:

- `Backend: run debug (attach 5005)` — starts the JAR with JDWP at port 5005 (suspend=n).
- `Backend: run debug suspend (wait for debugger)` — starts the JAR with JDWP and suspend=y (the JVM waits until you attach a debugger).

There is also an attach launch configuration in `.vscode/launch.json`:

- `Attach to Spring Boot (5005)` — connects to 127.0.0.1:5005

To test attach from VS Code (recommended flow):
1. Open the workspace in VS Code.
2. Run the task `Backend: run debug suspend (wait for debugger)` (Terminal → Run Task... or from the Tasks panel). The Java process will start and wait for a debugger connection on port 5005.
3. In the Run view, select `Attach to Spring Boot (5005)` and press the green start button. VS Code will attach and the JVM will start executing.

Note: if the backend cannot connect to your DB the app may still fail after you attach; if your DB credentials differ update `backend/src/main/resources/application.properties` or run the H2 dev profile (see below) — but attaching works independently of the DB.

## Dev fallback (optional)

If you don't have MySQL available during development you can run the backend with an in-memory H2 DB to avoid needing the `lms` schema. Tell me if you'd like me to add a `dev` profile and H2 configuration and I'll add it for you.

## Frontend (Vite)

From the `frontend` folder use:

```powershell
# install deps
npm --prefix d:\Documents\cicd\lms\lms\frontend install
# dev server
npm --prefix d:\Documents\cicd\lms\lms\frontend run dev
```

I added VS Code tasks for install/dev/build, so you can run those from the Tasks panel as well.

## Module guides — Docker → Kubernetes → Helm → Ansible (quick runbook)

I added scripts and helper files so you can run the commands you pasted earlier in a predictable way. Each module below shows the typical steps and points to scripts in `./scripts/`.

1) Docker (local)

- Log in to Docker Hub (you must provide credentials yourself):

```powershell
docker login
```

- Build and run with docker-compose (containerized MySQL mapped to host port 3307):

```powershell
# build & start in background (container MySQL)
docker compose up -d --build
```

- Alternatively build & push images to Docker Hub (use DOCKER_USER environment variable or pass -DockerUser):

```powershell
# PowerShell script to build and push images
./scripts/docker/build_and_push.ps1 -DockerUser <your_dockerhub_user> -Tag latest
```

2) Kubernetes (kubectl manifests)

- Build and push images, then deploy the combined manifest (`k8s/fullstack-deployment.yaml`):

```powershell
# requires kubectl context pointing to your cluster and DOCKER_USER env
./scripts/k8s/deploy_fullstack.ps1 -DockerUser <your_dockerhub_user> -Tag latest

# or (manual)
kubectl apply -f k8s/fullstack-deployment.yaml
kubectl get pods
kubectl get svc
```

3) Helm (chart)

- The repo includes a Helm chart at `helm/ecommerce-chart`. You can build/push images then install/upgrade via the helper script:

```powershell
./scripts/helm/deploy_helm.ps1 -DockerUser <your_dockerhub_user> -Tag latest -ReleaseName ecommerce-chart-deploy
helm status ecommerce-chart-deploy
kubectl get all
```

4) Ansible (automation)

- A simple Ansible playbook is included at `ansible/deploy_playbook.yml` which runs locally and calls the build/push + kubectl apply steps (it expects `DOCKER_USER` env to be set):

```powershell
# run inside WSL or a system that has ansible and kubectl
ansible-playbook -i ansible/hosts ansible/deploy_playbook.yml
```

Notes on MySQL ports
- If you run host MySQL at port 3306 and want containers to connect to it, update the backend environment to use `host.docker.internal:3306` (the compose file already shows this option). If you prefer the containerized MySQL shipped in compose, use the `mysqldb` service (mapped to host 3307) and set the backend datasource to `jdbc:mysql://mysqldb:3306/lms`.

Security
- In production do NOT leave DB passwords in plain text in manifests. Use secrets or environment management. The repo is set for development convenience.


---

If you'd like, I can now add a `dev` profile (H2) so the backend can run cleanly without MySQL and we can attach + step through the code to debug startup and DB initialization. Do you want me to add that next? 👇