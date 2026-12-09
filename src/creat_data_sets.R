library(tidyverse)
library(quantmod)


# load market data for Google
gg_data.xts <- getSymbols(Symbols = "GOOG", 
                          env = NULL, 
                          src = 'yahoo', 
                          from = '2004-01-01',
                          to = '2024-01-01')

names(gg_data.xts) <- c('open', 'high', 'low', 'close', 'volume', 'adjusted')

gg_data <- as.data.frame(row.names = NULL, gg_data.xts) %>%
  cbind(timestamp = index(gg_data.xts))



# load market data of the S&P 500 Index
sp_data.xts <- getSymbols(Symbols = "^GSPC", 
                          env = NULL, 
                          src = 'yahoo', 
                          from = '2004-01-01',
                          to = '2024-01-01') 


names(sp_data.xts) <- c('open', 'high', 'low', 'close', 'volume', 'adjusted')

sp_data <- as.data.frame(row.names = NULL, sp_data.xts) %>%
  cbind(timestamp = index(sp_data.xts))


# save data as RDS
##### !! uncomment only if data needs to be renewed !!
# gg_data.xts %>% saveRDS(file = 'data/google_xtsData')
# gg_data %>% saveRDS(file = 'data/google_DataFrame')
# sp_data.xts %>% saveRDS(file = 'data/sp500_xtsData')
# sp_data %>% saveRDS(file = 'data/sp500_DataFrame')

