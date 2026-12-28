@echo off
rem Atalho para rodar a versao web em http://localhost:8080
cd /d "%~dp0"
flutter run -d chrome --web-port 8080 %*
