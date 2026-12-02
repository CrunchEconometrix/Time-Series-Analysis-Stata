**Time Series Analysis
** Facilitator: Dr. Ngozi ADELEYE (Founder, CrunchEconometrix)
********************************************************************************
********************************************************************************
* Video 1: Plotting time-series data and identifying trends.

*1) Declare time series
tsset year

*2) Perform Data Transformation
gen lnrgdp = log(rgdp)
gen lnextdebtserv = log(extdebtserv)
gen lnextdebtpymnt = log(extdebtpymnt)
gen lngovex = log(govex)

*3a) Time-series plots
tsline lnrgdp
tsline lnextdebtserv
tsline lngovex
tsline exchr

*3b) Display the Four Graphs Together (Panel Layout)
tsline lnrgdp, name(g1, replace) ///
title("Log Real GDP")

tsline lnextdebtserv, name(g2, replace) ///
title("Log External Debt Servicing")

tsline lngovex, name(g3, replace) ///
title("Log Government Expenditure")

tsline exchr, name(g4, replace) ///
title("Exchange Rate")

graph combine g1 g2 g3 g4, ///
cols(2) ///
title("Time Series Plots (1981-2014)")

*3c) Combined Standardised Plots
//This is strongly recommended as it allows comparison of movements and trends because all variables are put on the same scale.
egen z_lnrgdp         = std(lnrgdp)
egen z_lnextdebtserv  = std(lnextdebtserv)
egen z_lngovex        = std(lngovex)
egen z_exchr          = std(exchr)

twoway ///
(line z_lnrgdp year, lwidth(medthick)) ///
(line z_lnextdebtserv year) ///
(line z_lngovex year) ///
(line z_exchr year), ///
legend(order(1 "lnrgdp" ///
             2 "lnextdebtserv" ///
             3 "lngovex" ///
             4 "exchr")) ///
title("Standardised Time Series")

* Descriptive Statistics
sum rgdp extdebtserv govex exchr

* Correlation matrix
pwcorr lnrgdp lnextdebtserv lngovex exchr, sig

********************************************************************************
********************************************************************************
* Video 2: Unit root tests (ADF).
*4) Unit root tests
dfuller lnrgdp, lags(1)
dfuller lnextdebtserv, lags(1)
dfuller lngovex, lags(1)
dfuller exchr, lags(1)

*If variables are non-stationary, difference them:
gen d_lnrgdp = D.lnrgdp
gen d_lnextdebtserv = D.lnextdebtserv
gen d_lngovex = D.lngovex
gen d_exchr = D.exchr

dfuller d_lnrgdp, lags(1)
dfuller d_lnextdebtserv, lags(1)
dfuller d_lngovex, lags(1)
dfuller d_exchr, lags(1)
********************************************************************************
********************************************************************************
* Video 3: Lag-length selection using varsoc.
*5) Lag-length selection
varsoc lnrgdp lnextdebtserv lngovex exchr
********************************************************************************
********************************************************************************
* Video 4: Johansen cointegration test using vecrank.
*6) Johansen cointegration test
vecrank lnrgdp lnextdebtserv lngovex exchr, lag(2)
********************************************************************************
********************************************************************************
* Video 5: Estimating the VECM using vec.
*7) Estimate VECM
vec lnrgdp lnextdebtserv lngovex exchr, rank(1) lag(2)
********************************************************************************
********************************************************************************
* Video 6: Interpreting the Error Correction Term and long-run coefficients.
*8) Long-run relationship
matrix list e(beta)
// = Cointegration results
// = Long-run equation
 
*9) Adjustment coefficients
matrix list e(alpha)
//= Adjustment coefficients (error-correction terms)
// = Speed of adjustment back to the long-run equilibrium.

matrix list e(beta)
matrix list e(alpha)

********************************************************************************
********************************************************************************
* Video 7: Granger causality using vargranger.
*10) Conduct Granger Causality Tests
var lnrgdp lnextdebtserv lngovex exchr, lags(1/2)
vargranger
//This automatically reports tests for all variables.
//This produces all Granger-causality tests in one output

H₀: X does not Granger-cause Y.
H₁: X Granger-causes Y.
Reject H₀ if p-value < 0.05.
Granger causality implies predictive ability, not true economic causation.

*Pairwise Granger Causality Tests
//After estimating the VAR:
var lnrgdp lnextdebtserv lngovex exchr, lags(1/2)

*10a)
H₀: lnextdebtserv does not Granger-cause lnrgdp
test [lnrgdp]L1.lnextdebtserv [lnrgdp]L2.lnextdebtserv

*10b)
H₀: lngovex does not Granger-cause lnrgdp
test [lnrgdp]L1.lngovex [lnrgdp]L2.lngovex

*10c) 
H₀: exchr does not Granger-cause lnrgdp
test [lnrgdp]L1.exchr [lnrgdp]L2.exchr
********************************************************************************
********************************************************************************
* Reverse Causality
* Students often find bidirectional causality interesting.
H₀: GDP does not Granger-cause External Debt Servicing
test [lnextdebtserv]L1.lnrgdp [lnextdebtserv]L2.lnrgdp

H₀: GDP does not Granger-cause Government Expenditure
test [lngovex]L1.lnrgdp [lngovex]L2.lnrgdp

H₀: GDP does not Granger-cause Exchange Rate
test [exchr]L1.lnrgdp [exchr]L2.lnrgdp
********************************************************************************
********************************************************************************
* Video 8: Diagnostics
*12) Residual serial correlation test
vec lnrgdp lnextdebtserv lngovex exchr, rank(1) lag(2)
veclmar

*13) Stability check
vecstable
