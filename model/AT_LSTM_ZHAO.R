library(keras)
library(tidyverse)
library(ggplot2)

#source(file = "build_RNN_data.R")


input <- layer_input(shape = c(SEQUENCE_LENGTH, N_COL_INPUT))
output <- input %>% 
  layer_lstm(units = 128, recurrent_dropout = 0.5) 

output <- layer_attention(inputs = list(output, output)) %>%
  layer_dense(units = 256, activation = "relu") %>%
  layer_dense(units = 256, activation = "relu") %>%
  layer_dense(units = 1, activation = OUTPUT_ACTIVATION)

model <- keras_model(input, output)

model %>% compile(optimizer = OPTIMIZER,
                  loss = LOSS_FUNC,
                  metrics = METRIC_FUNC)

callbacks <- list(callback_model_checkpoint("stored_callbacks/AT_LSTM_ZHAO.keras",
                                            save_best_only = TRUE))

history <- model %>%
  fit(train_dataSet,
      epochs = EPOCHS,
      validation_data = val_dataSet,
      callbacks = callbacks)
