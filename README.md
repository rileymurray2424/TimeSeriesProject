# Time-Series Analysis of Gold and Macro Assets (SPY · TLT · GLD · DXY)

A univariate and multivariate time-series study of four macro assets, with **gold (GLD)** as the variable of interest. The project walks the full Box–Jenkins workflow — deterministic trend fitting, stationarity testing, ARIMA identification/estimation/diagnostics, and out-of-sample forecasting — then extends to a multivariate **VAR** with Granger-causality tests and impulse-response analysis.

Built in R for Econ 3650.

---

## Data

| Ticker | Series | Role |
|---|---|---|
| `SPY` | S&P 500 ETF | Equities |
| `TLT` | 20+ Year Treasury Bond ETF | Long-duration rates |
| `GLD` | Gold ETF | **Variable of interest** |
| `DX-Y.NYB` | U.S. Dollar Index (DXY) | FX / dollar strength |

- **Source:** Yahoo Finance via `quantmod::getSymbols`
- **Window:** 2005-01-01 → 2025-12-31
- **Frequency:** Monthly, sampled at the last trading day (`to.monthly`, `indexAt = "lastof"`)
- **Price field:** Adjusted close (`Ad`)
- **Alignment:** Inner join across all four series via `na.omit(merge(...))`, then cast to monthly `ts` objects

---

## Methods

### Univariate (GLD)

1. **Deterministic trend models** — linear and quadratic time trends fit by OLS, compared on adjusted R² and AIC. Residuals checked with Shapiro–Wilk, Ljung–Box, ACF, and Q–Q plots. (These intentionally fail their diagnostics — that's the motivation for differencing.)
2. **Stationarity** — ADF and KPSS (level and trend) on the price level confirm non-stationarity with a trend. The first difference of the log price (log-returns) is stationary with no trend.
3. **ARIMA identification** — ACF / PACF / EACF on log-returns suggest candidate orders ARIMA(0,0,0), (1,0,1), and (2,0,2); models estimated and compared on AIC and residual diagnostics.
4. **Forecasting** — train/test split at 2021-12. ARIMA(0,1,0), (1,1,1), and (2,1,2) fit on the in-sample price level and evaluated against the 2022+ hold-out by out-of-sample MSE, with a random walk *with drift* added as a benchmark.

### Multivariate (all four assets)

- **VAR** on the log-returns of all four series; lag chosen via `VARselect`; constant vs. no-constant specifications compared.
- **Granger causality** tested for SPY, TLT, and DXY against the system.
- **Impulse-response functions** (bootstrapped) tracing the response of GLD to shocks in SPY, TLT, and DXY.

---

## Key Findings

- **Gold is non-stationary in levels but its log-returns are stationary**, and at monthly frequency those returns behave essentially like white noise — a constant-only model is not beaten by low-order ARIMA on AIC.
- **In the level-forecasting exercise, the three driftless ARIMA specifications are effectively indistinguishable** (out-of-sample MSEs within ~1% of one another) — each collapses to a near-flat forecast and misses gold's 2022–25 run-up. A random walk *with* drift, added as a benchmark, beats all three out-of-sample, which says the trend — not the ARMA structure — is what carries the horizon.
- **The VAR finds no predictive structure:** only the intercept is statistically significant, none of SPY/TLT/DXY Granger-cause the system, and the impulse responses of gold to the other assets are negligible.
- **Bottom line:** at a monthly horizon, gold returns are close to unforecastable from their own history or from these macro-asset relationships — a result consistent with weak-form efficiency.

---

## Running the Code

**Requirements:** R (≥ 4.0) and the following packages:

```r
install.packages(c("quantmod", "xts", "zoo", "tseries", "TSA", "vars", "forecast"))
```

- `TSA` supplies the `eacf`, `LB.test`, and `rstudent` helpers used in the diagnostics; `forecast::Arima` provides the drift-enabled benchmark in the forecasting block.
- `getSymbols` pulls live from Yahoo Finance, so an internet connection is required. Note the DXY ticker is `DX-Y.NYB` (referenced with backticks because of the hyphens).

Run the script top to bottom; plots render to the active graphics device.

```r
source("timeseriesgldproject.R")
```

---

## Repository

```
.
├── README.md
└── timeseriesgldproject.R    # full analysis script
```

---

## Notes & Limitations

- **IRF interpretation depends on ordering.** The orthogonalized impulse responses use the column order SPY → TLT → GLD → DXY; the contemporaneous identification (and therefore the structural reading) is sensitive to that Cholesky ordering.
- **Adjusted-close values drift over time.** Yahoo recomputes historical adjusted closes as dividends accrue, so the exact summary statistics can shift slightly between data pulls.
