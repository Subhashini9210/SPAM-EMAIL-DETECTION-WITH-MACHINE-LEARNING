# Project Readiness Checklist

The repository contains two separate projects. Use the root
[README](README.md) and [email report](FINAL_YEAR_PROJECT_REPORT.md) for the
Django email detector. Use `spam-detection/README.md` and `report.md` for the
standalone SMS classifier. Do not mix their datasets, models, or evaluation
metrics.

## Before presenting the email project

- [ ] Follow `SETUP_INSTRUCTIONS.md` from a clean virtual environment.
- [ ] If reproducing the email score, download and extract the Apache
  SpamAssassin `easy_ham_2` and `spam_2` archives into one directory, preserving
  those folder names, then train with
  `python train_model.py path/to/extracted-corpus`.
- [ ] Confirm the corpus size, split, confusion matrix, and metrics before
  quoting a score.
- [ ] Describe the 1.25 decision-margin abstention results as exploratory; the
  threshold was chosen after viewing the hold-out results.
- [ ] Explain the limitations: historical data, text-only input, and no
  independent modern-email evaluation.
- [ ] Run `python manage.py test` from the repository root.
- [ ] Verify the app can load a model:
  ```bash
  python manage.py shell -c "from detector.views import get_model; model = get_model(); assert model is not None; print(type(model).__name__)"
  ```
  This check is separate from the Django tests, which mock model predictions.

## Before presenting the SMS project

- [ ] Download the UCI SMS Spam Collection and train from `spam-detection/`.
- [ ] Record the actual metrics printed by the training command; do not use
  example output or the email model's results.
- [ ] Run `python -m pytest -q` from `spam-detection/`.
- [ ] Describe it as a separate CountVectorizer/Multinomial Naive Bayes
  experiment.

## Resume claims

Use the dataset, algorithm, and measured result that you personally reproduced.
State whether a score is hold-out or cross-validation, and include limitations
when discussing historical datasets. Avoid claims of production readiness or
generalization to current email unless independently validated.
