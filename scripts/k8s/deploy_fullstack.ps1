param(
    [string]$DockerUser = $env:DOCKER_USER,
    [string]$Tag = "latest"
)

if (-not $DockerUser) { Write-Error "Set DOCKER_USER (docker hub username) as env or pass -DockerUser"; exit 1 }

$backendImage = "$DockerUser/lmsbackend:$Tag"
$frontendImage = "$DockerUser/lmsfrontend:$Tag"

Write-Host "Build & push images (backend:$backendImage frontend:$frontendImage)"
docker build -f backend/Dockerfile -t $backendImage backend
docker build -f frontend/Dockerfile -t $frontendImage frontend
docker push $frontendImage
docker push $backendImage

Write-Host "Applying k8s fullstack manifest..."
kubectl apply -f k8s/fullstack-deployment.yaml

Write-Host "Done. Watch pods: kubectl get pods --watch"
