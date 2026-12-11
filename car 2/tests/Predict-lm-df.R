library(car)

newdata <- data.frame(wt = c(2, 3))
for (fit_weights in list(NULL, mtcars$gear)) {
  fit <- lm(mpg ~ wt, data = mtcars, weights = fit_weights)
  residual_scale <- summary(fit)$sigma
  for (interval in c("confidence", "prediction")) {
    default <- Predict(fit, newdata, se.fit = TRUE, interval = interval, weights = 2)
    reference <- predict(fit, newdata, se.fit = TRUE, interval = interval, weights = 2)
    stopifnot(isTRUE(all.equal(default, reference)))

    for (df in c(Inf, 7)) {
      result <- Predict(fit, newdata, se.fit = TRUE, interval = interval, weights = 2, df = df)
      variance <- default$se.fit^2
      if (interval == "prediction") variance <- variance + residual_scale^2 / 2
      half_width <- sqrt(variance) * qt(0.975, df)
      stopifnot(identical(result$df, df),
                isTRUE(all.equal(result$se.fit, default$se.fit)),
                isTRUE(all.equal(result$residual.scale, residual_scale)),
                isTRUE(all.equal(result$fit[, "lwr"], result$fit[, "fit"] - half_width)),
                isTRUE(all.equal(result$fit[, "upr"], result$fit[, "fit"] + half_width)))
    }
  }
}
