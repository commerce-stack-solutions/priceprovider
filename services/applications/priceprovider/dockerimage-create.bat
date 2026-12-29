@echo off
REM Always run from this script directory so relative paths are stable
cd /d "%~dp0"

REM Use provided version or default to 0.0.0-SNAPSHOT
if [%1]==[] (
    set VERSION=0.0.0-SNAPSHOT
) else (
    set VERSION=%1
)

set IMAGE_NAME="price-provider-service"
set "WORKSPACE_ROOT=%~dp0..\..\..\.."

if not exist "%WORKSPACE_ROOT%\commercecommons\services\platform" (
    echo ERROR: Sibling commercecommons checkout not found at "%WORKSPACE_ROOT%\commercecommons\services\platform".
    echo Check out commerce-stack-solutions/commercecommons next to priceprovider before building.
    exit /b 1
)

echo Building Docker image %IMAGE_NAME%:%VERSION%...

REM Build the Docker image using the parent workspace directory as context
docker build -t %IMAGE_NAME%:%VERSION% -f Dockerfile "%WORKSPACE_ROOT%"

echo Docker image %IMAGE_NAME%:%VERSION% built successfully.