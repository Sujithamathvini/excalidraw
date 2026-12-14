#!/usr/bin/env bash
# Downloads a fresh Spring Boot project from start.spring.io and merges it into backend/.
# Same result as filling in the form on start.spring.io by hand (README step 3).
# Run from the repo root:  bash scripts/generate-backend.sh
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -f backend/pom.xml ]; then
  echo "backend/pom.xml already exists, nothing to do."
  exit 0
fi

tmp="$(mktemp -d)"
echo "Downloading Spring Boot project from start.spring.io..."
curl -fsSL https://start.spring.io/starter.zip \
  -d type=maven-project \
  -d language=java \
  -d javaVersion=21 \
  -d groupId=com.example \
  -d artifactId=whiteboard \
  -d name=whiteboard \
  -d packageName=com.example.whiteboard \
  -d baseDir=whiteboard \
  -d dependencies=web,data-jpa,postgresql,flyway,validation,devtools \
  -o "$tmp/backend.zip"

unzip -q "$tmp/backend.zip" -d "$tmp"
cp -r "$tmp/whiteboard/." backend/
rm -f backend/src/main/resources/application.properties   # application.yml replaces it
chmod +x backend/mvnw
rm -rf "$tmp"

echo "Done. Start it with:  cd backend && ./mvnw spring-boot:run"
