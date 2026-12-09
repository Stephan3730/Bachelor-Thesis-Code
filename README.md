# Bachelor's Thesis — RNN Financial Time-Series Forecasting

R and Keras codebase for evaluating Recurrent Neural Network (RNN) architectures on financial time-series data (Alphabet Inc. `GOOG` and S&P 500 `^GSPC`, 2004–2024). The experiments compare six models across binary directional classification and continuous closing-price forecasting tasks using technical indicators (SMA, Williams %R, MACD, RSI).

## Models

- **`naive_RNN`** — Simple RNN baseline
- **`LSTM_ZHAO`** — Single-layer LSTM with dense ReLU layers
- **`D_LSTM_DING`** — Stacked (deep) LSTM with dropout
- **`GRUs_ZHAO`** — GRU with dense ReLU layers
- **`AT_LSTM_ZHAO`** — LSTM with self-attention
- **`AT_GRUs_ZHAO`** — GRU with self-attention

## Folder Structure

```text
BachelorThesis/
├── BachelorThesis.Rproj   # RStudio project file
├── parameter_settings.R   # Global hyperparameters, splits, and target configuration
├── renv.lock / renv/      # Reproducible R (4.2) package environment
├── data/                  # Pre-fetched Yahoo Finance datasets (RDS: xts & data.frame)
├── src/                   # Data fetching, preprocessing, evaluation, tables, and plotting scripts
├── model/                 # Keras architecture definitions and training scripts
├── stored_callbacks/      # Saved Keras model checkpoints (.keras)
├── test_metrics/          # Saved evaluation metrics (RDS)
│   ├── google_metrics/    # Test results for Alphabet Inc.
│   └── sp_metrics/        # Test results for S&P 500
└── Plots/                 # Figures for the thesis
    ├── activationfuncPlots/
    ├── modelPlots/
    └── evaluationPlots/
        └── googlePlots/
```

## Setup

1. Open `BachelorThesis.Rproj` in RStudio.
2. Restore the package environment with `renv`:
   ```r
   renv::restore()
   ```
   *(Requires a working Python/TensorFlow environment configured for the R `keras` package.)*
