# Setup and Run

This repository contains two separate text-classification projects: a Django
email detector at the repository root and an SMS experiment in
`spam-detection/`. Install dependencies and run tests from the directory
belonging to the project you want to use.

## Django email detector

Create a virtual environment and install the root dependencies:

```bash
python -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

On Windows PowerShell, activate with:

```powershell
.\.venv\Scripts\Activate.ps1
```

Run the app:

```bash
python manage.py migrate
python manage.py runserver
```

Open `http://127.0.0.1:8000/`. The repository includes a bundled model for a
local demo. If you want to train a new email model, provide labeled data:

```bash
python train_model.py path/to/spam_messages.csv
python train_model.py path/to/extracted-spamassassin-corpus
```

A CSV must contain `label` and `message` columns by default. See `README.md`
for supported labels, alternate column names, corpus folder names, and the
reported evaluation reference.

Run the Django tests from the repository root:

```bash
python manage.py test
```

## Separate SMS classifier

From `spam-detection/`, create/activate a virtual environment and install that
directory's requirements:

```bash
python -m pip install -r requirements.txt
python src/spam_detection/download_data.py
python src/spam_detection/train.py
python src/spam_detection/train.py --predict "Congratulations! You won a free prize."
python -m pytest -q
```

This trains the separate SMS model from the UCI SMS Spam Collection. Its
metrics must not be conflated with the email model's reported SpamAssassin
results.

## Deployment

`render.yaml` configures a Render service. For deployment, set
`DJANGO_DEBUG=false`, provide a unique `DJANGO_SECRET_KEY`, and configure
`DJANGO_ALLOWED_HOSTS` for the intended hostnames. Review the production
settings and data persistence limitations before using the service.
