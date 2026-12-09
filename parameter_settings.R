#############################
##### Define Parameters #####
#############################

## data split
PERC_TRAIN = 0.65
PERC_VAL = 0.1
## build data set
N_MA = c(5, 10, 30)
N_WIND = 14
TECH_IND_VAR = "close"
## Keras ts data set
SEQUENCE_LENGTH = 30L
DELAY = NULL
BATCH_SIZE = 128L
SHUFFLE = FALSE
PREDICTOR_COL = NULL
TARGET_COL = "step_5"
## Keras model settings
MODEL_NAMES = c("LSTM_ZHAO", "GRUs_ZHAO", "AT_LSTM_ZHAO", 
                "AT_GRUs_ZHAO", "naive_RNN", "D_LSTM_DING")
OPTIMIZER = "adam"
LOSS_FUNC = "binary_crossentropy"
METRIC_FUNC = c(metric_auc(), metric_precision(), metric_binary_accuracy())
EPOCHS = 30L
N_COL_INPUT = 12L
## decide whether the NN outputs a binary variable or not
OUTPUT_ACTIVATION = "sigmoid"