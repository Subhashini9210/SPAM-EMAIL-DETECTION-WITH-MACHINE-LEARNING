# Spam Email Detection Web Application Using Machine Learning

**Author:** Subhashini (@Subhashini9210)<br />
**Project:** Spam Email Detection<br />
**Submission date:** September 2026

## Abstract

This project implements a web application that classifies pasted email text as spam or ham. A scikit-learn text-classification pipeline is trained on the Apache SpamAssassin public corpus and served through Django. The application validates submitted text, limits message size, and reports uncertain results for predictions with a small decision margin. A stratified hold-out evaluation on 560 messages achieved 97.86% accuracy. The system is a local text-classification tool; it does not connect to a user's mailbox or automatically filter incoming mail.

## 1. Introduction

Unsolicited email can clutter inboxes and expose recipients to deceptive offers and phishing attempts. This project demonstrates a reproducible machine-learning approach to identifying spam from message text and presents the result through a small Django web interface.

The main goal is to provide an educational prototype with a trained model, input validation, clear prediction feedback, and repeatable evaluation. A separate SMS classification exercise is included elsewhere in the repository but is not the subject of this report.

## 2. Dataset

The email classifier uses 2,796 messages from the Apache SpamAssassin public corpus, using the `easy_ham_2` and `spam_2` folders. The training code parses message subjects and plain-text bodies, skips unreadable files, and labels examples according to their corpus folder.

The corpus is historical and does not represent every current email style, language, or threat. The dataset reference is the [Apache SpamAssassin public mail corpus](https://spamassassin.apache.org/old/publiccorpus/readme.html).

## 3. Method

The training script in `train_model.py` performs the following steps:

1. Extract the subject and available `text/plain` body from each email.
2. Normalize supported labels to `ham` and `spam`.
3. Split the data into an 80/20 stratified training and hold-out set with random seed 42.
4. Convert text to TF-IDF features using lowercasing, Unicode accent stripping, and unigrams and bigrams.
5. Train a class-balanced logistic regression classifier with a maximum of 1,000 iterations.
6. Save the email pipeline to `artifacts/spam_classifier.joblib`.

The Django app loads this email-specific artifact. The standalone SMS exercise saves to `spam-detection/outputs/models/`, so training it does not overwrite the email model.

## 4. Web application

The Django interface accepts pasted email text up to 20,000 characters and displays a `Spam`, `Ham`, or `Uncertain` result. Empty and oversized inputs are rejected. The app returns an uncertainty message for low-margin predictions rather than presenting every decision as certain.

The model analyzes text only. It does not inspect sender reputation, links, attachments, email headers, or mailbox context, and it should not be treated as a security guarantee.

## 5. Evaluation

The following results were reproduced by running `python train_model.py training_corpus`. The hold-out set contains 560 messages: 280 ham and 280 spam.

| Class | Precision | Recall | F1-score | Support |
|---|---:|---:|---:|---:|
| Ham | 0.97 | 0.99 | 0.98 | 280 |
| Spam | 0.99 | 0.97 | 0.98 | 280 |
| Accuracy |  |  | 0.98 | 560 |

**Accuracy:** 0.9786 (97.86%)

Confusion matrix (true labels are rows; predicted labels are columns):

|  | Predicted ham | Predicted spam |
|---|---:|---:|
| Actual ham | 276 | 4 |
| Actual spam | 8 | 272 |

These are results from one stratified hold-out split. They are not a guarantee of performance on new or adversarial emails. The confidence-margin behavior is an application rule and has not been independently calibrated on a separate validation dataset.

## 6. Verification

The repository includes Django tests for the page, input validation, prediction rendering, missing models, and model artifact selection. The SMS exercise has a separate pytest suite.

```powershell
python manage.py check
python manage.py test
python -m pytest -q
```

The CI workflows install project dependencies and run these tests. A passing local run does not confirm the status of the latest remote GitHub Actions run.

## 7. Limitations and future work

- The classifier uses message text only and does not inspect email metadata or attachments.
- The training corpus is historical and limited in coverage.
- Only a fixed train/hold-out evaluation is reported; additional external validation would strengthen the results.
- The uncertainty threshold should be calibrated on a separate validation set before production use.
- Production deployment would require monitoring, a durable database where needed, and evaluation on representative current data.

## 8. Conclusion

The project provides a working Django prototype for text-based email spam classification, a reproducible training script, a bundled model, and automated tests. The measured hold-out accuracy is 97.86% on the selected historical corpus. This result is useful as an educational baseline, not a guarantee that every email will be classified correctly.

## References

1. Apache SpamAssassin, [Public Mail Corpus](https://spamassassin.apache.org/old/publiccorpus/readme.html).
2. scikit-learn, [Working With Text Data](https://scikit-learn.org/stable/tutorial/text_analytics/working_with_text_data.html).
3. scikit-learn, [Logistic Regression](https://scikit-learn.org/stable/modules/linear_model.html#logistic-regression).
