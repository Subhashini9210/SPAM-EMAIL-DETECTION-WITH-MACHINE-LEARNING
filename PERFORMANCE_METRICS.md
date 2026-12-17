# Email Classifier Performance Metrics

These are the measured hold-out results for the Django email classifier, reproduced with:

```powershell
python train_model.py training_corpus
```

The evaluation uses a stratified 80/20 split with random seed 42. The held-out set contains 560 messages: 280 ham and 280 spam.

| Class | Precision | Recall | F1-score | Support |
|---|---:|---:|---:|---:|
| Ham | 0.97 | 0.99 | 0.98 | 280 |
| Spam | 0.99 | 0.97 | 0.98 | 280 |
| Accuracy |  |  | 0.9786 | 560 |

Confusion matrix (true labels are rows; predicted labels are columns):

|  | Predicted ham | Predicted spam |
|---|---:|---:|
| Actual ham | 276 | 4 |
| Actual spam | 8 | 272 |

These results describe one historical SpamAssassin corpus split. They do not establish current real-world performance or calibrate the app's uncertain-result threshold. The separate SMS classifier has its own dataset, model, and metrics.
