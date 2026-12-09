# import necessary libraries
library(ggplot2)
library(tidyr)
library(latex2exp)
library(ggpubr)
library(hrbrthemes)

# set overall theme and create ggplot base plot 
theme_set(theme_ipsum_pub())
base <-  ggplot() + scale_x_continuous(breaks = seq(-10, 10, 1),
                                       limits = c(-10, 10))


# sigmoid function and its derivative 
sigmoid <- function(x){ 1/(1+exp(-x)) }
sigmoid_dx <- function(x){ exp(x)/(exp(x)+1)^2 }


# derivative of tanh
tanh_dx <-  function(x){ 1/cosh(x)^2 }


# Rectified Linear Unit (ReLU) and its derivative 
relu <- function(x)
{
  x[x<0] <- 0
  return(x)
}
relu_dx_0 <- function(x)
{
  x <- ifelse(x <= 0, 0, NA)
  return(x)
}
relu_dx_1 <- function(x)
{
  x <- ifelse(x>=0, 1, NA)
}

# hard tanh and its derivative
hardtanh <- function(x)
{
  x[(x > 1)] <- 1
  x[(x < -1)] <- -1
  return(x)
}
hardtanh_dx <- function(x)
{
  x[(x == 1) | (x == -1) | ((x < 1) & (x > -1))] <- 1
  x[(x > 1) | (x < -1)] <- 0
  return(x)
}


###################################
# create plots for sigmoid function
sigmoid_plot <- base  + stat_function(fun = sigmoid, color = "red") +
  xlab("x") + ylab(TeX("$\\phi(x)$")) +
  ggtitle("Sigmoid Funktion") 

sigmoid_dx_plot <- base + ylim(0,1) +
  stat_function(fun = sigmoid_dx, color = "red") +
  xlab("x") + ylab(TeX("$\\phi '(x)$")) +
  ggtitle("Ableitung Sigmoid Funktion")

ggarrange(sigmoid_plot, sigmoid_dx_plot, ncol = 2, nrow = 1)


###################################
# create plots for tanh function
tanh_plot <- base + stat_function(fun = tanh, color = "red") +
  xlab("x") + ylab(TeX("$tanh(x)")) +
  ggtitle("Tangens Hyperbolicus")

tanh_dx_plot <- base + stat_function(fun = tanh_dx, color = "red") +
  xlab("x") + ylab(TeX("$tanh'(x)")) +
  ggtitle("Ableitung Tangens Hyperbolicus")

ggarrange(tanh_plot, tanh_dx_plot, ncol = 2, nrow = 1)


###################################
# create plots for ReLU function
relu_plot <- base + stat_function(fun = relu, color = "red") +
  xlab("x") + ylab(TeX("ReLU(x)")) +
  ggtitle("Rectified Linear Unit")

relu_dx_plot <- base + geom_function(fun = relu_dx_0, color = "red") +
  geom_function(fun = relu_dx_1, color = "red") +
  xlab("x") + ylab(TeX("ReLU'(x)")) +
  ggtitle("Ableitung Rectified Linear Unit")

ggarrange(relu_plot, relu_dx_plot, ncol = 2, nrow = 1)


###################################
# create plots for hard tanh
hardtanh_plot <- base + stat_function(fun = hardtanh, color = "red") +
  xlab("x") + ylab(TeX("$\\psi(x)")) +
  ggtitle("Hard Tangens Hyperbolicus")

hardtanh_dx_plot <- base + stat_function(fun = hardtanh_dx, color = "red") +
  xlab("x") + ylab(TeX("\\psi '(x)")) +
  ggtitle("Ableitung Hard Tangens Hyperbolicus")

ggarrange(hardtanh_plot, hardtanh_dx_plot, ncol = 2, nrow = 1)