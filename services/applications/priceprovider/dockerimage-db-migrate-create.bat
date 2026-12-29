@echo off
REM Always run from this script directory so relative paths are stable
cd /d "%~dp0"

REM Use provided version or default to 0.0.0-SNAPSHOT
if [%1]==[] (
    set VERSION=0.0.0-SNAPSHOT
) else (
    set VERSION=%1
)

set IMAGE_NAME="price-provider-db-migrate"

echo Building Docker image %IMAGE_NAME%:%VERSION%...

docker build -t %IMAGE_NAME%:%VERSION% -f Dockerfile.db-migrate "%~dp0"

echo Docker image %IMAGE_NAME%:%VERSION% built successfully.
