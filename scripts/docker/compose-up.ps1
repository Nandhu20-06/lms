param(
    [switch]$Build
)

if ($Build) {
    Write-Host "Building and starting docker-compose services..."
    docker compose up --build
} else {
    Write-Host "Starting docker-compose services..."
    docker compose up -d
}
