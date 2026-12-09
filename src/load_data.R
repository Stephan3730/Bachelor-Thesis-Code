#
# loads the Google and S&P500 DATA
#

gg_data.xts <- readRDS(file = 'data/google_xtsData')
gg_data <- readRDS(file = 'data/google_DataFrame')

sp_data.xts <- readRDS(file = 'data/sp500_xtsData')
sp_data <- readRDS(file = 'data/sp500_DataFrame')