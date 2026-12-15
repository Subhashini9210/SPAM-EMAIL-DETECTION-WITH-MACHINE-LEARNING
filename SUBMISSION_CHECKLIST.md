# Submission Checklist

This repository contains two distinct projects: a Django email detector at
the root and an SMS classifier in `spam-detection/`. Keep their documentation,
datasets, model artifacts, and results separate.

## Email detector

- [ ] Follow `SETUP_INSTRUCTIONS.md` from a clean virtual environment.
- [ ] Run `python manage.py test` from the repository root.
- [ ] If quoting metrics, reproduce the SpamAssassin hold-out evaluation and
  identify its dataset and split.
- [ ] Treat the reported 1.25 decision-margin coverage/accuracy as exploratory;
  the threshold was selected after observing hold-out results.
- [ ] Review `README.md`, `PERFORMANCE_METRICS.md`, and
  `FINAL_YEAR_PROJECT_REPORT.md` together for consistent claims.

## SMS classifier

- [ ] Follow `spam-detection/README.md`.
- [ ] Run `python -m pytest -q` from `spam-detection/`.
- [ ] Train on the UCI SMS Spam Collection and replace any draft result
  placeholders with values from that run.
- [ ] Do not use the email model's performance figures for the SMS model.

## General

- [ ] Replace personal/institution placeholders only with verified information.
- [ ] Generate any required report or slide PDFs and check that they render.
- [ ] Confirm all GitHub Actions workflows pass.
- [ ] Confirm `.gitignore` excludes downloaded datasets and local generated
  artifacts as intended.
