@echo off
setlocal
cd /d "%~dp0"

echo Installing project dependencies...
python -m pip install -r requirements.txt
if errorlevel 1 goto failed
python -m pip install -r spam-detection\requirements.txt
if errorlevel 1 goto failed

echo Checking Django configuration...
python manage.py check
if errorlevel 1 goto failed

echo Running Django tests...
python manage.py test
if errorlevel 1 goto failed

echo Running pytest suite...
python -m pytest -q
if errorlevel 1 goto failed

echo Applying database migrations...
python manage.py migrate
if errorlevel 1 goto failed

echo Starting the email detector at http://127.0.0.1:8000/
echo Press Ctrl+C to stop the local development server.
python manage.py runserver
exit /b %errorlevel%

:failed
echo Setup failed. Review the error above.
exit /b 1
