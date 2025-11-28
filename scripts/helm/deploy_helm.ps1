param(
  [string]$DockerUser = $env:DOCKER_USER,
  [string]$Tag = "latest",
  [string]$ReleaseName = "ecommerce-chart-deploy",
  [string]$ChartPath = "helm/ecommerce-chart"
)

if (-not $DockerUser) { Write-Error "Set DOCKER_USER as env or pass -DockerUser"; exit 1 }

$backendImage = "$DockerUser/lmsbackend"
$frontendImage = "$DockerUser/lmsfrontend"

Write-Host "Building and pushing images..."
docker build -f backend/Dockerfile -t $backendImage:$Tag backend
docker build -f frontend/Dockerfile -t $frontendImage:$Tag frontend
docker push $frontendImage:$Tag
docker push $backendImage:$Tag

Write-Host "Installing/upgrading helm release '$ReleaseName'"
helm upgrade --install $ReleaseName $ChartPath --set backend.image.repository=$backendImage --set backend.image.tag=$Tag --set frontend.image.repository=$frontendImage --set frontend.image.tag=$Tag

Write-Host "Helm deploy finished. Check status: helm status $ReleaseName && kubectl get all"
