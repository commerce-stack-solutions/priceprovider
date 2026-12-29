@echo off
REM Use provided version or default to 0.0.0-SNAPSHOT
if [%1]==[] (
    set VERSION=0.0.0-SNAPSHOT
) else (
    set VERSION=%1
)

set IMAGE_NAME="price-manager-app"
set "SCRIPT_DIR=%~dp0"
set "WORKSPACE_ROOT=%SCRIPT_DIR%..\..\.."
set "APP_DOCKERFILE=%SCRIPT_DIR%Dockerfile"

if not exist "%WORKSPACE_ROOT%\commercecommons\apps-libs" (
    echo ERROR: Sibling commercecommons checkout not found at "%WORKSPACE_ROOT%\commercecommons\apps-libs".
    echo Check out commerce-stack-solutions/commercecommons next to priceprovider before building.
    exit /b 1
)

echo Building Docker image %IMAGE_NAME%:%VERSION%...

REM Build the Docker image using the parent workspace directory as context
docker build -f "%APP_DOCKERFILE%" -t %IMAGE_NAME%:%VERSION% "%WORKSPACE_ROOT%"

echo Docker image %IMAGE_NAME%:%VERSION% built successfully.
