@echo off
rem FamilyAppPro Docker deployment wrapper for Windows (CMD and PowerShell).
rem Mirrors the container targets in Makefile so any machine with Docker can
rem deploy without installing `make`.

setlocal
cd /d "%~dp0"

set "DEV_COMPOSE=docker compose -f compose.dev.yml"
set "PROD_COMPOSE=docker compose -f compose.prod.yml"

set "CMD=%~1"
if "%CMD%"=="" set "CMD=help"

if /i "%CMD%"=="help" goto :usage
if /i "%CMD%"=="-h" goto :usage
if /i "%CMD%"=="--help" goto :usage

if /i "%CMD%"=="dev" (
    %DEV_COMPOSE% up --build
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="dev-detached" (
    %DEV_COMPOSE% up -d --build
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="dev-down" (
    %DEV_COMPOSE% down
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="dev-restart" (
    %DEV_COMPOSE% restart api
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="dev-logs" (
    %DEV_COMPOSE% logs -f
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="db-reset-dev" (
    %DEV_COMPOSE% down -v || exit /b %ERRORLEVEL%
    %DEV_COMPOSE% up -d --build
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="prod" (
    %PROD_COMPOSE% up -d --build
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="prod-start" (
    %PROD_COMPOSE% up -d --no-build
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="prod-rebuild" (
    %PROD_COMPOSE% build --no-cache api || exit /b %ERRORLEVEL%
    %PROD_COMPOSE% up -d
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="prod-down" (
    %PROD_COMPOSE% down
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="prod-logs" (
    %PROD_COMPOSE% logs -f api
    exit /b %ERRORLEVEL%
)
if /i "%CMD%"=="db-reset-prod" (
    %PROD_COMPOSE% down -v || exit /b %ERRORLEVEL%
    %PROD_COMPOSE% up -d --build
    exit /b %ERRORLEVEL%
)

echo Unknown command: %CMD% 1>&2
echo. 1>&2
call :usage 1>&2
exit /b 1

:usage
echo Usage: .\fam.cmd ^<command^>
echo.
echo Development stack (compose.dev.yml):
echo   dev            start the development stack (Postgres, API, Vite) and follow logs
echo   dev-detached   start the development stack in the background
echo   dev-down       stop the development stack (keeps pgdata and data/photos)
echo   dev-restart    restart the API to recompile after editing Java sources
echo   dev-logs       follow the development stack logs
echo   db-reset-dev   recreate the development database from scratch (photos kept)
echo.
echo Production stack (compose.prod.yml):
echo   prod           rebuild and redeploy the changed production services
echo   prod-start     start the production stack without rebuilding images
echo   prod-rebuild   force a full rebuild of the API image, then redeploy
echo   prod-down      stop the production stack (keeps pgdata and data/photos)
echo   prod-logs      follow the production API logs
echo   db-reset-prod  recreate the production database from scratch (photos kept)
echo.
echo Other:
echo   help           show this help message
exit /b 0
