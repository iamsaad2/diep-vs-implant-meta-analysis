library(meta)

complications <- read.csv("data/complications.csv")
satisfaction <- read.csv("data/breast_satisfaction.csv")
dir.create("results", showWarnings = FALSE)

# Complications: odds ratios, random-effects model
pool_or <- function(data) {
  metabin(diep_events, diep_total, implant_events, implant_total,
          studlab = study, data = data, sm = "OR", method = "Inverse",
          common = FALSE, random = TRUE, method.tau = "REML",
          method.random.ci = "classic", method.I2 = "tau2",
          incr = 0.5, method.incr = "only0", allstudies = FALSE,
          label.e = "DIEP", label.c = "Implant",
          label.left = "Favors DIEP", label.right = "Favors implant")
}

summary_row <- function(name, model, transform = exp) {
  data.frame(analysis = name,
             estimate = round(transform(model$TE.random), 2),
             ci_lower = round(transform(model$lower.random), 2),
             ci_upper = round(transform(model$upper.random), 2),
             p_value = signif(model$pval.random, 3),
             i2_percent = round(100 * model$I2))
}

save_forest <- function(name, model) {
  png(file.path("results", paste0(gsub(" ", "_", name), ".png")),
      width = 3000, height = 1500, res = 250)
  forest(model)
  dev.off()
}

results <- data.frame()
for (outcome in unique(complications$outcome)) {
  model <- pool_or(complications[complications$outcome == outcome, ])
  results <- rbind(results, summary_row(outcome, model))
  save_forest(outcome, model)
}

# Breast satisfaction: Cohen's d, random-effects model
satisfaction$se <- (satisfaction$ci_upper - satisfaction$ci_lower) / (2 * 1.96)
model <- metagen(cohens_d, se, studlab = study, data = satisfaction, sm = "SMD",
                 common = FALSE, random = TRUE, method.tau = "REML",
                 method.random.ci = "classic", method.I2 = "tau2",
                 label.left = "Favors implant", label.right = "Favors DIEP")
results <- rbind(results, summary_row("Breast satisfaction", model, identity))
save_forest("Breast satisfaction", model)
write.csv(results, "results/main_results.csv", row.names = FALSE)

# Sensitivity analysis: exclude Kim where Lee KT reports the same outcome
overlap <- data.frame()
for (outcome in c("Hematoma", "Wound infection", "Reconstruction failure")) {
  data <- complications[complications$outcome == outcome & complications$study != "Kim", ]
  overlap <- rbind(overlap, summary_row(outcome, pool_or(data)))
}
write.csv(overlap, "results/sensitivity_without_kim.csv", row.names = FALSE)

# Sensitivity analysis: leave out one reoperation study at a time
reoperation <- complications[complications$outcome == "Reoperation", ]
leave_one_out <- data.frame()
for (study in reoperation$study) {
  model <- pool_or(reoperation[reoperation$study != study, ])
  leave_one_out <- rbind(leave_one_out, summary_row(paste("Without", study), model))
}
write.csv(leave_one_out, "results/reoperation_leave_one_out.csv", row.names = FALSE)

print(results)
