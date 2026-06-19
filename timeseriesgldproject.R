#Final Project Econ 3650

# ============================================================
# LIBRARIES
# ============================================================
library(quantmod)
library(xts)
library(zoo)
library(tseries)
library(TSA)
library(vars)
library(forecast)

# ============================================================
# PART 1: DATA PREPARATION AND VISUALIZATION
# ============================================================

# --- Data Import ---
start_date = "2005-01-01"
end_date = "2025-12-31"

getSymbols("SPY", src = "yahoo", from = start_date, to = end_date)
getSymbols("TLT", src = "yahoo", from = start_date, to = end_date)
getSymbols("GLD", src = "yahoo", from = start_date, to = end_date)
getSymbols("DX-Y.NYB", src = "yahoo", from = start_date, to = end_date)

# --- Convert to Monthly (last trading day of each month) ---
sp500_monthly = to.monthly(SPY, indexAt = "lastof", OHLC = FALSE)
TLT_monthly = to.monthly(TLT, indexAt = "lastof", OHLC = FALSE)
Gold_monthly = to.monthly(GLD, indexAt = "lastof", OHLC = FALSE)
Dollar_monthly = to.monthly(`DX-Y.NYB`, indexAt = "lastof", OHLC = FALSE)

# --- Extract Adjusted Close ---
sp500_close = Ad(sp500_monthly)
TLT_close = Ad(TLT_monthly)
Gold_close = Ad(Gold_monthly)
Dollar_close = Ad(Dollar_monthly)

# --- Rename columns cleanly ---
colnames(sp500_close) = "SPY"
colnames(TLT_close) = "TLT"
colnames(Gold_close) = "GLD"
colnames(Dollar_close) = "DXY"

# --- Align dates across all series (inner join) ---
all_data <- na.omit(merge(sp500_close, TLT_close, Gold_close, Dollar_close))

# --- Convert to ts objects (monthly, starting Jan 2005) ---
start_yr <- as.numeric(format(index(all_data)[1], "%Y"))
start_mo <- as.numeric(format(index(all_data)[1], "%m"))

SPY = ts(as.numeric(all_data$SPY), start = c(start_yr, start_mo), frequency = 12)
TLT = ts(as.numeric(all_data$TLT), start = c(start_yr, start_mo), frequency = 12)
GLD = ts(as.numeric(all_data$GLD), start = c(start_yr, start_mo), frequency = 12)
DXY = ts(as.numeric(all_data$DXY), start = c(start_yr, start_mo), frequency = 12)

# --- Individual plots ---
plot(SPY, col='red')
plot(TLT, col='green')
plot(GLD, col='gold')
plot(DXY, col='darkgreen')

# --- Multiple plots
plot(SPY, col='red', xlab = 'Time', ylab = 'Assets')
lines(TLT, col='green')
lines(GLD, col='gold')
lines(DXY, col='darkgreen')

# SPY is an index tracking the SP500
# TLT is an index tracking 20-year treasury bonds
# GLD is an index tracking Gold
# DXY is an index tracking the Dollar

# --- Computations
mean(SPY)
median(SPY)
var(SPY)

mean(TLT)
median(TLT)
var(TLT)

mean(GLD)
median(GLD)
var(GLD)

mean(DXY)
median(DXY)
var(DXY)

assets = cbind(SPY, TLT, GLD, DXY)
cor(assets)

# --- Variable of Interest (VoI)
plot(GLD, col='gold')

# --- Models of VoI
m1 = lm(GLD~time(GLD))
summary(m1)

m2 = lm(GLD~time(GLD)+I(time(GLD)^2))
summary(m2)

# --- Actual and Fitted Values
f1=ts(m1$fitted.values,start = start(GLD),
      frequency = frequency(GLD))
plot(GLD, col='gold')
lines(f1, col='red')

f2=ts(m2$fitted.values,start = start(GLD),
      frequency = frequency(GLD))
plot(GLD, col='gold')
lines(f2, col='blue')

# --- Diagnostic Check
res1=rstudent(m1)
plot(res1,x=as.vector(time(GLD)),type='o')

res2=rstudent(m2)
plot(res2,x=as.vector(time(GLD)),type='o')

hist(res1)
hist(res2)

qqnorm(res1)
qqline(res1)
qqnorm(res2)
qqline(res2)

shapiro.test(res1)
shapiro.test(res2)

LB.test(m1)
LB.test(m2)

acf(res1)
acf(res2)

# --- Comparing Models
summary(m1)
summary(m2)

AIC(m1)
AIC(m2)


# --- Stationarity and Transformations
plot(GLD, col='gold')

adf.test(GLD)
kpss.test(GLD, null='Level')
kpss.test(GLD, null='Trend')

GLDdl = diff(log(GLD))
adf.test(GLDdl)
kpss.test(GLDdl, null='Level')
kpss.test(GLDdl, null='Trend')

# --- ARIMA Model Specification
acf(GLDdl)
pacf(GLDdl)
eacf(GLDdl)


# --- ARIMA Estimation and Diagnostics

model1 = arima(GLDdl, order=c(0,0,0))
model1

model2 = arima(GLDdl,order=c(1,0,1))
model2

model3 = arima(GLDdl,order=c(2,0,2))
model3

AIC(model1,model2,model3)

# --- Diagnostics
res3=residuals(model1)
res4=residuals(model2)
res5=residuals(model3)

plot(res3)
plot(res4)
plot(res5)

hist(res3)
hist(res4)
hist(res5)

acf(res3)
acf(res4)
acf(res5)

LB.test(model1)
LB.test(model2)
LB.test(model3)

qqnorm(res3)
qqline(res3)
qqnorm(res4)
qqline(res4)
qqnorm(res5)
qqline(res5)

shapiro.test(res3)
shapiro.test(res4)
shapiro.test(res5)


# --- Forecasting
#insample OOsample
series = window(GLD, end = c(2021, 12))
future = window(GLD, start = c(2022, 1))

acf(series)
pacf(series)
eacf(series)

m_arima1 = arima(series, order = c(0, 1, 0))
m_arima2 = arima(series, order = c(1, 1, 1))
m_arima3 = arima(series, order = c(2, 1, 2))

h = length(future)
n = length(series)

model1 = arima(series, order = c(0, 1, 0))
model1
pred1 = predict(model1, n.ahead = length(future))
pred1$pred
plot(series, col = 'gold', xlim = c(2018, 2026), main = "ARIMA(0,1,0)")
lines(pred1$pred, col = 'blue', lwd = 2)
lines(future, col = 'red', lwd = 2)

model2 = arima(series, order = c(1, 1, 1))
model2
pred2 = predict(model2, n.ahead = length(future))
pred2$pred
plot(series, col = 'gold', xlim = c(2018, 2026), main = "ARIMA(1,1,1)")
lines(pred2$pred, col = 'blue', lwd = 2)
lines(future, col = 'red', lwd = 2)

model3 = arima(series, order = c(2, 1, 2))
model3
pred3 = predict(model3, n.ahead = length(future))
pred3$pred
plot(series, col = 'gold', xlim = c(2018, 2026), main = "ARIMA(2,1,2)")
lines(pred3$pred, col = 'blue', lwd = 2)
lines(future, col = 'red', lwd = 2)

fc_drift = Arima(series, order = c(0,1,0), include.drift = TRUE)
fcast    = forecast(fc_drift, h = length(future))
plot(series, col = 'gold', xlim = c(2018, 2026), main = "RW + Drift")
lines(fcast$mean, col = 'blue', lwd = 2)
lines(future, col = 'red', lwd = 2)

mse1 = mean((as.numeric(future) - as.numeric(pred1$pred))^2)
mse2 = mean((as.numeric(future) - as.numeric(pred2$pred))^2)
mse3 = mean((as.numeric(future) - as.numeric(pred3$pred))^2)
mse_drift = mean((as.numeric(future) - as.numeric(fcast$mean))^2)
mse1
mse2
mse3
mse_drift

AIC(model1)
AIC(model2)
AIC(model3)
AIC(fc_drift)


# --- Multivariate Analysis

assetsld = diff(log(assets))
assetsld = na.omit(assetsld)

vs = VARselect(assetsld, lag.max = 6, type = "const")
vs

optimal_lag = vs$selection["AIC(n)"]
optimal_lag

var_const = VAR(assetsld, p = 1, type = "const")
var_none  = VAR(assetsld, p = 1, type = "none")
summary(var_const)
summary(var_none)


causality(var_const, cause = "SPY")
causality(var_const, cause = "TLT")
causality(var_const, cause = "DXY")

irf1 = irf(var_const, impulse = "SPY", response = "GLD",
           n.ahead = 20, boot = TRUE)
plot(irf1)

irf2 = irf(var_const, impulse = "TLT", response = "GLD",
           n.ahead = 20, boot = TRUE)
plot(irf2)

irf3 = irf(var_const, impulse = "DXY", response = "GLD",
           n.ahead = 20, boot = TRUE)
plot(irf3)
