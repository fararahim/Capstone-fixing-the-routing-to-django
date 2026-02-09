#!/bin/bash

# Kill any existing processes on ports 8000 and 8001
lsof -ti:8000 | xargs kill -9 2>/dev/null
lsof -ti:8001 | xargs kill -9 2>/dev/null

# Activate virtual environment
if [ -d "venv" ]; then
    source venv/bin/activate
else
    echo "Virtual environment not found. Creating..."
    python3 -m venv venv
    source venv/bin/activate
    pip install -r Django/requirements.txt
fi

# Run migrations to be safe
cd Django
python manage.py migrate

# Start Django in background
echo "Starting Django Server on port 8001..."
python manage.py runserver 0.0.0.0:8001 &
DJANGO_PID=$!

# Wait for Django to start
sleep 3

# Go back to root and start Electron
cd ..
echo "Starting Electron..."
npm start

# When Electron closes, kill Django
kill $DJANGO_PID
