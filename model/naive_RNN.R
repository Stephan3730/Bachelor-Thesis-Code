library(keras)
library(tidyverse)
library(ggplot2)

#source(file = "build_RNN_data.R")

input <- layer_input(shape = c(SEQUENCE_LENGTH, N_COL_INPUT))
output <- input %>% 
  layer_simple_rnn(units = 64, recurrent_dropout = 0.2) %>% 
  layer_dense(units = 1, activation = OUTPUT_ACTIVATION)

model <- keras_model(input, output)


model %>% compile(optimizer = OPTIMIZER,
                  loss = LOSS_FUNC,
                  metrics = METRIC_FUNC)

callbacks <- list(callback_model_checkpoint("stored_callbacks/naive_RNN.keras",
                                            save_best_only = TRUE))

history <- model %>%
  fit(train_dataSet,
      epochs = EPOCHS,
      validation_data = val_dataSet,
      callbacks = callbacks)
