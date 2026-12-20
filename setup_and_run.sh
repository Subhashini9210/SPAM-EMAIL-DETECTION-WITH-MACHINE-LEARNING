#!/usr/bin/env bash
set -eu

cd "$(dirname "$0")"

echo "Installing project dependencies..."
python -m pip install -r requirements.txt
python -m pip install -r spam-detection/requirements.txt

echo "Checking Django configuration..."
python manage.py check

echo "Running Django tests..."
python manage.py test

echo "Running pytest suite..."
python -m pytest -q

echo "Applying database migrations..."
python manage.py migrate

echo "Starting the email detector at http://127.0.0.1:8000/"
echo "Press Ctrl+C to stop the local development server."
python manage.py runserver
