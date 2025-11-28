param(
    [string]$DockerUser = $env:DOCKER_USER,
    [string]$Tag = "latest"
)

if (-not $DockerUser) {
    Write-Error "Provide DOCKER_USER as environment variable or pass -DockerUser <user>"
    exit 1
}

$backendImage = "$DockerUser/lmsbackend:$Tag"
$frontendImage = "$DockerUser/lmsfrontend:$Tag"

Write-Host "Building backend image as $backendImage..."
docker build -f backend/Dockerfile -t $backendImage backend

Write-Host "Building frontend image as $frontendImage..."
docker build -f frontend/Dockerfile -t $frontendImage frontend

Write-Host "Pushing images (make sure 'docker login' is done)..."
docker push $frontendImage
docker push $backendImage

Write-Host "Images pushed: $backendImage, $frontendImage"
