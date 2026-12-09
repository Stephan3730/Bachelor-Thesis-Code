# function definitions



# function used to classify whether the price of a stock went up or down
# up    --> 1
# down  --> 0
up_or_down_classifier <- function(X, n_steps, variable)
{
  n <- nrow(X)
  n_vec <- 1:n
  classifier <- vector(mode = "logical", length = n)
  
  for (i in n_vec[n_steps+1:n]) {
    classifier[i] <- X[i,variable] > X[i-n_steps,variable]
  }
  
  return(classifier)
}


########
# technical indicators
########

# compute moving average using n time steps
compute_ma <- function(X, n_steps, variable)
{
  ma_result <- TTR::SMA(X[, variable], n_steps)
  ma_result[1:n_steps-1] <- X[1:n_steps-1, variable]
  return(ma_result)
}


# transform data set to contain the technical indicators and also scale the data
# to be between 0 and 1 
add_technical_indicators <- function(X, n_MA, n_WInd = 14, variable = "close",
                                     preProcessor = NULL)
{
  if(!(variable %in% names(X)))
    stop(variable,
         " doesn't match a variable name of the data set provided")
  
  if(anyNA(gg_data))
    warning("Data set contains missing values")
  
  if("timestamp" %in% names(X))
    X %<>% mutate(timestamp = NULL)
  
  # add Williams Indicator for n = n_WInd
  for (n in n_WInd) {
    variable_name <- paste("WInd_", n, sep = "")
    X[[variable_name]] <- TTR::WPR(X[c("high","low","close")], n)
    X[[variable_name]] %<>% replace_na(0)
  }
  
  # scale data to be between 0 and 1
  X[c("open","high","low","close","volume","adjusted")] %<>% 
    predict(preProcessor, .)
  
  # add moving average for n_window = n_MA
  for (n in n_MA) {
    variable_name <- paste("moving_average_", n, sep = "")
    X[[variable_name]]<- compute_ma(X, n, variable)
    
  }
  
  # add add Moving Average Convergence Divergence 
  tmp <- X["close"] %>% TTR::MACD(., maType = "EMA", percent = FALSE)
  X[ ,"MACD"] <- tmp[ ,"macd"] 
  
  # add Relative Strength Index (RSI)
  X["RSI"] <- X["close"] %>% TTR::RSI() / 100
  
  X %<>% na.omit()
  
  step_1 <- up_or_down_classifier(X, 1, variable) %>% as.integer()
  step_3 <- up_or_down_classifier(X, 3, variable) %>% as.integer()
  step_5 <- up_or_down_classifier(X, 5, variable) %>% as.integer()
  
  X %<>% cbind(step_1, step_3, step_5)
  
  return(X)
}


########
# split data into train-, validation-, test data set 
########

split_data <- function(df, perc_train = 0.65, perc_val = 0.1)
{
  n <- nrow(df)
  
  n_train <- round(n * perc_train)
  n_val <- round(n * perc_val)
  n_test <- n - n_train - n_val 
  
  train_df <- df[seq(n_train), ]
  val_df <- df[seq(from = nrow(train_df)+1, length.out = n_val), ]
  test_df <- df[seq(to = n, length.out = n_test), ]
  
  #cat("n_df:", nrow(df), "\n")
  #cat("n_train:", nrow(train_df), "\n")
  #cat("n_val:", nrow(val_df), "\n")
  #cat("n_test:", nrow(test_df), "\n")
  #cat("n_sum:", nrow(train_df) + nrow(val_df) + nrow(test_df), "\n")
  
  
  return(list(train_df, val_df, test_df))
}


########
# generate Keras ts data set
########

create_keras_ts_data_set <- function(df, 
                                     X_variable = NULL,
                                     Y_variable = "close",
                                     sequence_length = 7L,
                                     delay = NULL,
                                     batch_size = 120L,
                                     shuffle = FALSE)
{
  if( anyNA(df) )
    stop("data set contains missing values")
  
  if(is.null(X_variable))
    X_variable <- df %>% names() %>% setdiff(c("step_1", "step_3", "step_5"))
    
  if(!is.null(delay))
    delay = sequence_length + delay
  
  if(is.null(delay))
    delay = sequence_length
  
  
  
  X <-  df %>% select(all_of(X_variable)) %>% as.matrix() %>% as.array()
  Y <-  df %>% select(all_of(Y_variable)) %>% as.matrix() %>% as.array()
  
  X %<>% head(. ,-delay)
  Y %<>% tail(. ,-delay)
  
  keras_ts_df <- timeseries_dataset_from_array(data = X,
                                               targets = Y,
                                               sequence_length = sequence_length,
                                               batch_size = batch_size,
                                               shuffle = shuffle)
  
  return(keras_ts_df)
}




  
  
  
  
  
  
  
  
  


