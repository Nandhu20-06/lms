$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$mavenVersion = "3.9.6"
$mavenUrl = "https://archive.apache.org/dist/maven/maven-3/$mavenVersion/binaries/apache-maven-$mavenVersion-bin.zip"
$mavenDir = Join-Path $PSScriptRoot "tools"
$mavenHome = Join-Path $mavenDir "apache-maven-$mavenVersion"
$mavenBin = Join-Path $mavenHome "bin"
$mvnExecutable = Join-Path $mavenBin "mvn.cmd"

Write-Host "Checking for Maven..."
if (-not (Test-Path $mvnExecutable)) {
    Write-Host "Maven not found locally. Downloading Maven $mavenVersion..."
    if (-not (Test-Path $mavenDir)) {
        New-Item -ItemType Directory -Path $mavenDir | Out-Null
    }
    $zipPath = Join-Path $mavenDir "maven.zip"
    
    # Download
    Invoke-WebRequest -Uri $mavenUrl -OutFile $zipPath
    
    # Extract
    Write-Host "Extracting Maven..."
    Expand-Archive -Path $zipPath -DestinationPath $mavenDir -Force
    
    # Cleanup
    Remove-Item $zipPath
    Write-Host "Maven installed to $mavenHome"
} else {
    Write-Host "Maven found at $mavenHome"
}

# Check JAVA_HOME
if (-not $env:JAVA_HOME) {
    $possibleJdk = "C:\Program Files\Java\jdk-21"
    if (Test-Path $possibleJdk) {
        $env:JAVA_HOME = $possibleJdk
        Write-Host "Set JAVA_HOME to $env:JAVA_HOME"
    } else {
        Write-Host "JAVA_HOME is not set. Attempting to locate Java..."
        $javaPath = (Get-Command java).Source
        if ($javaPath) {
            # Try to resolve the JDK root from the java executable path
            # Usually .../bin/java.exe -> parent is bin, parent of bin is JDK root
            $javaExeItem = Get-Item $javaPath
            $binDir = $javaExeItem.Directory
            $jdkRoot = $binDir.Parent
            $env:JAVA_HOME = $jdkRoot.FullName
            Write-Host "Set JAVA_HOME to $env:JAVA_HOME"
        } else {
            Write-Warning "Java not found in PATH. Maven might fail."
        }
    }
}

Write-Host "Building Spring Boot Application..."
$env:Path = "$mavenBin;" + $env:Path

# Build
& $mvnExecutable clean package -DskipTests

if ($LASTEXITCODE -eq 0) {
    Write-Host "Build successful. Starting application..."
    $jarFile = Get-ChildItem -Path (Join-Path $PSScriptRoot "target") -Filter "*.jar" | Select-Object -First 1
    if ($jarFile) {
        & "$env:JAVA_HOME\bin\java.exe" -jar $jarFile.FullName
    } else {
        Write-Error "No JAR file found in target directory."
    }
} else {
    Write-Error "Build failed."
}
