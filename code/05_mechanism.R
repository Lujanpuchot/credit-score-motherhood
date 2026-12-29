# 05_mechanism.R
# Where the motherhood gap in credit scores comes from.
#
# Input:  data/derived/analysis_sample.rds
# Output: output/tables/mech_*.md and .tex, output/figures/gap_by_delinquency.png
#
# A credit score is built from payment history, from how much of the available
# limit is used, and from how long and how varied the file is. The regressions in
# 04_regressions.R show a gap that survives income, homeownership, education,
# employment, race and state, and that does not grow with the number of children
# or with how young they are.
#
# This script splits the gap the way a score is built. It asks first whether
# mothers are late on loan payments more often, and then, among respondents who
# were not more than 30 days late in the past 12 months, whether they reached
# the limit of a card more often.

library(dplyr)
library(fixest)
library(ggplot2)

source("code/00_config.R")
source("code/utils.R")

sample <- readRDS(file.path(DIR_DERIVED, "analysis_sample.rds"))

setFixest_dict(c(
  credit_score_band = "Credit score band", maxed_out = "Reached the card limit",
  late_30_days = "Late by more than 30 days", applied = "Applied for credit",
  rejected = "Application rejected", has_card = "Holds a credit card",
  income_bracket = "Household income bracket", age = "Age", owner = "Homeowner",
  hispanic = "Hispanic", race_black = "Black", partner = "Partner", female = "Female",
  FAMILY_TYPE_LABELS, state = "State", year = "Year", userid = "Respondent"
))

controls <- c("age", "education", "employment", "owner", "hispanic", "race_black")

save_table <- function(models, name) {
  args <- list(models, cluster = ~userid, digits = 3, digits.stats = 3, fitstat = ~ n + r2,
               drop = "education|employment",
               signif.code = c("***" = 0.01, "**" = 0.05, "*" = 0.10))
  tab <- do.call(etable, args)
  etable_to_md(tab, file.path(DIR_TABLES, paste0(name, ".md")))
  do.call(etable, c(args, list(tex = TRUE, replace = TRUE,
                               file = file.path(DIR_TABLES, paste0(name, ".tex")))))
  print(tab)
}

# 1. Late payments by family type ----

# Being late is what damages a score most, so the first question is whether
# mothers are late more often. The outcome is having been more than 30 days
# late on a loan payment in the past 12 months (N15). Column 1 has no controls
# and column 2 adds income, the controls and state and year fixed effects.

late <- list(
  feols(late_30_days ~ family_type, sample, weights = ~w),
  feols(xpd(late_30_days ~ family_type + income_bracket + ..ctrl | state + year, ..ctrl = controls),
        sample, weights = ~w)
)
save_table(late, "mech_delinquency")

# The score gap among respondents who were not more than 30 days late on any
# loan in the past 12 months (N15 = 0). The lateness question is put only to
# respondents who report at least one debt product, so everyone here holds
# at least one. A gap in this group cannot come from payments more than 30 days
# late in the past 12 months. It can come from older late payments, which a
# score keeps for years.
clean <- filter(sample, late_30_days == 0)

clean_gap <- list(
  feols(credit_score_band ~ family_type, clean, weights = ~w),
  feols(credit_score_band ~ family_type + income_bracket, clean, weights = ~w),
  feols(xpd(credit_score_band ~ family_type + income_bracket + ..ctrl | state + year, ..ctrl = controls),
        clean, weights = ~w)
)
save_table(clean_gap, "mech_gap_clean_payers")

# The same contrast as in 04_regressions.R, now among respondents who were not
# late in the past 12 months. It is saved in mech_contrast.md.
full <- clean_gap[[3]]
V <- vcov(full, cluster = ~userid)
k <- c("family_typeMother, alone", "family_typeFather, alone")
if (all(k %in% names(coef(full)))) {
  d  <- coef(full)[k[1]] - coef(full)[k[2]]
  se <- sqrt(V[k[1], k[1]] + V[k[2], k[2]] - 2 * V[k[1], k[2]])
  cat(sprintf("\nAmong respondents not late in the past 12 months, mother alone minus father alone: %.3f bands (se %.3f, p %.3f)\n",
              d, se, 2 * pnorm(-abs(d / se))))
  write_md_table(contrast_row("Column 3 of mech_gap_clean_payers", d, se, nobs(full)),
                 file.path(DIR_TABLES, "mech_contrast.md"))
}

# 2. How close to the limit ----

# Reaching the limit of a card is the survey's measure of utilization, which
# carries almost as much weight in a score as payment history. It is estimated
# on respondents who were not late in the past 12 months, so the answer cannot
# be read as a consequence of being late in that period.

# The question is only put to cardholders, so column 1 is the margin before it:
# who holds a card at all, on the whole sample. Columns 2 to 4 are utilization
# among the cardholders who were not late.
limit <- list(
  feols(xpd(has_card ~ family_type + income_bracket + ..ctrl | state + year, ..ctrl = controls),
        sample, weights = ~w),
  feols(maxed_out ~ family_type, clean, weights = ~w),
  feols(maxed_out ~ family_type + income_bracket, clean, weights = ~w),
  feols(xpd(maxed_out ~ family_type + income_bracket + ..ctrl | state + year, ..ctrl = controls),
        clean, weights = ~w)
)
save_table(limit, "mech_at_limit")

# Adding utilization to the score regression: how much of the gap it absorbs.
# Reaching the limit is observed for cardholders only, so both columns are
# estimated on the cardholders who were not late and the change between them
# comes from the added variable. Column 1 is column 3 of mech_gap_clean_payers
# without the respondents who do not hold a card.
clean_card <- filter(clean, !is.na(maxed_out))

absorb <- list(
  feols(xpd(credit_score_band ~ family_type + income_bracket + ..ctrl | state + year, ..ctrl = controls),
        clean_card, weights = ~w),
  feols(xpd(credit_score_band ~ family_type + maxed_out + income_bracket + ..ctrl | state + year,
            ..ctrl = controls), clean_card, weights = ~w)
)
stopifnot(nobs(absorb[[1]]) == nobs(absorb[[2]]))
save_table(absorb, "mech_absorbed")

# 3. Applying, and being turned down ----

# Whether the gap also shows up on the way in: who asks for credit, and who is
# refused after asking.

access <- list(
  feols(xpd(applied ~ family_type + income_bracket + ..ctrl | state + year, ..ctrl = controls),
        sample, weights = ~w),
  feols(xpd(rejected ~ family_type + income_bracket + ..ctrl | state + year, ..ctrl = controls),
        filter(sample, applied == 1), weights = ~w)
)
save_table(access, "mech_access")

# 4. The figure ----

# Mean score band by family type, split by whether the respondent was more than
# 30 days late on a loan payment in the past 12 months. No one in the left
# panel was.

plot_data <- sample %>%
  filter(!is.na(family_type), !is.na(late_30_days), !is.na(w)) %>%
  group_by(family_type, late_30_days) %>%
  summarise(score = weighted.mean(credit_score_band, w), n = n(), .groups = "drop") %>%
  mutate(panel = factor(late_30_days, levels = c(0, 1),
                        labels = c("Not more than 30 days late in the past 12 months",
                                   "More than 30 days late in the past 12 months")))

p <- ggplot(plot_data, aes(x = reorder(family_type, score), y = score, fill = family_type)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = sprintf("%.2f", score)), hjust = -0.15, size = 3.2) +
  coord_flip(ylim = c(0, 4.6)) +
  facet_wrap(~panel) +
  scale_fill_manual(values = c("No children" = "#8C8C8C", "Father, partnered" = "#1F3A5F",
                               "Father, alone" = "#4E7CB0", "Mother, partnered" = "#C2717C",
                               "Mother, alone" = "#9B2335"), guide = "none") +
  labs(x = NULL, y = "Mean credit score band (1 to 5)",
       title = "Mean credit score band by family type and late payment",
       subtitle = "Weighted means of the self-reported band, with the survey weight of the credit module") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.major.y = element_blank(), plot.title = element_text(face = "bold"))

ggsave(file.path(DIR_FIGURES, "gap_by_delinquency.png"), p, width = 9.5, height = 4, dpi = 200)
cat("\nfigure written to", file.path(DIR_FIGURES, "gap_by_delinquency.png"), "\n")
