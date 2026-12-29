# 07_information.R
# What a household knows about itself that its credit score does not.
#
# Input:  data/derived/analysis_sample.rds
# Output: output/tables/inf_*.md and .tex
#
# The sections before this one end at a household that was not late on a loan in
# the past twelve months, is close to its card limit, and has little to fall
# back on. A credit score is built from the first of those and not from the
# third, which suggests a question that is not about motherhood at all: does a
# household hold information about its own credit behavior that its score leaves
# out?
#
# The survey can answer it because it asks the same people twice. A third of
# respondents answer the Credit Access module in two calendar years, four or
# eight months apart, so the score and the answers of the first year can be set
# against what they report in the next year. The lateness question covers the
# twelve months before each interview. The outcome therefore includes months
# before the expectation was stated, and column 2 of the first table holds the
# lateness reported in the first year fixed.

library(dplyr)
library(fixest)

source("code/00_config.R")
source("code/utils.R")

sample <- readRDS(file.path(DIR_DERIVED, "analysis_sample.rds")) %>%
  filter(!is.na(family_type), !is.na(w))

# Each person-year paired with the same person's record in the next calendar
# year. The two Credit Access interviews are four or eight months apart.
following <- sample %>%
  transmute(userid, year = year - 1,
            late_next  = late_30_days,
            band_next  = credit_score_band,
            month_next = month_credit)

pairs <- inner_join(sample, following, by = c("userid", "year"))

cat("consecutive pairs:", nrow(pairs), " respondents:", n_distinct(pairs$userid), "\n")
print(table(pairs$family_type))
print(table(months_apart = 12 + pairs$month_next - pairs$month_credit))

setFixest_dict(c(
  late_next = "Late at next year's interview",
  band_next = "Score band at next year's interview", credit_score_band = "Score band",
  miss_payment_chance = "Own chance of missing a payment", raise_2000 = "Could raise $2,000",
  late_30_days = "Late this year", maxed_out = "At the limit this year",
  state = "State", year = "Year", userid = "Respondent"
))

# etable matches on the printed labels and reads them as regular expressions,
# which is why the buffer is named by its first two words and not by the dollar
# amount in its label. The score band dummies are in every model and are not
# among the rows kept, so save_table() adds a row that says so.
keep <- c("Own chance", "Could raise", "Late this year", "At the limit this year")

save_table <- function(models, name, data = pairs) {
  args <- list(models, cluster = ~userid, digits = 4, digits.stats = 4,
               keep = keep, fitstat = ~ n + r2,
               extralines = list("Score band dummies" = "Yes"),
               signif.code = c("***" = 0.01, "**" = 0.05, "*" = 0.10))
  out <- do.call(etable, args)
  etable_to_md(out, file.path(DIR_TABLES, paste0(name, ".md")))
  do.call(etable, c(args, list(tex = TRUE, replace = TRUE,
                               file = file.path(DIR_TABLES, paste0(name, ".tex")))))
  print(out)
}

# 1. Does what they say about themselves predict what happens to them? ----

# Every column holds this year's score band fixed with a full set of dummies, so
# the question is always what is left over once a lender's summary statistic has
# been used. Columns 2 and 4 also hold fixed this year's lateness and this
# year's use of the limit, which is what the answer might otherwise be
# restating.

save_table(list(
  feols(late_next ~ i(credit_score_band) + miss_payment_chance | state + year,
        pairs, weights = ~w),
  feols(late_next ~ i(credit_score_band) + late_30_days + maxed_out + miss_payment_chance |
          state + year, pairs, weights = ~w),
  feols(band_next ~ i(credit_score_band) + miss_payment_chance + raise_2000 | state + year,
        pairs, weights = ~w),
  feols(band_next ~ i(credit_score_band) + late_30_days + maxed_out + miss_payment_chance +
          raise_2000 | state + year, pairs, weights = ~w)
), "inf_next_year")

# Column 1 of inf_next_year next to the same regression without the stated
# chance, on the same pairs. The two R2 differ by what the stated chance adds
# to the fit.
stated <- filter(pairs, !is.na(miss_payment_chance))

save_table(list(
  feols(late_next ~ i(credit_score_band) | state + year, stated, weights = ~w),
  feols(late_next ~ i(credit_score_band) + miss_payment_chance | state + year, stated, weights = ~w)
), "inf_band_only")

# 2. Whether it is an artifact of the band being self-reported ----

# The band is what the respondent says it is, so it measures the real score with
# error, and a control measured with error leaves room for anything correlated
# with the truth. That is exactly what this result would look like if there were
# nothing behind it. Respondents who checked their score within the past six
# months report it with less error than those who last checked it more than a
# year ago or never checked it, so attenuation predicts a larger coefficient in
# the second group. It is larger, and the first group still has most of it.

recent <- filter(pairs, score_last_checked <= 2)
stale  <- filter(pairs, score_last_checked >= 4)
cat("\nchecked within six months:", nrow(recent), " last checked over a year ago or never:", nrow(stale), "\n")

save_table(list(
  feols(late_next ~ i(credit_score_band) + late_30_days + maxed_out + miss_payment_chance |
          state + year, recent, weights = ~w),
  feols(late_next ~ i(credit_score_band) + late_30_days + maxed_out + miss_payment_chance |
          state + year, stale, weights = ~w),
  feols(band_next ~ i(credit_score_band) + late_30_days + maxed_out + miss_payment_chance +
          raise_2000 | state + year, recent, weights = ~w)
), "inf_measurement")

# 3. Whose answers carry more of it ----

# If the information were something only some households have, the slope would
# differ across them. The interactions for mothers, alone or partnered, and for
# partnered fathers are not distinguishable from zero. The interaction for
# fathers raising children alone is positive and comes from the fewest pairs.

interacted <- feols(late_next ~ i(credit_score_band) + late_30_days + maxed_out +
                      miss_payment_chance * family_type | state + year,
                    pairs, weights = ~w, cluster = ~userid)
k <- grepl("miss_payment_chance", names(coef(interacted)))
cat("\nSlope of the own probability, by family type:\n")
print(round(rbind(coef = coef(interacted)[k], se = se(interacted)[k]), 4))

# The slopes are saved with the number of pairs of each family type in the
# regression. The first row is the slope for respondents without children and
# the other rows are differences from that slope.
pairs_used <- table(pairs$family_type[obs(interacted)])
stopifnot(identical(names(coef(interacted))[k],
                    c("miss_payment_chance",
                      paste0("miss_payment_chance:family_type", names(pairs_used)[-1]))))
write_md_table(
  data.frame(`Family type` = names(pairs_used),
             `Slope of the own chance` = sprintf("%.4f", coef(interacted)[k]),
             `Std Error` = sprintf("(%.4f)", se(interacted)[k]),
             Pairs = as.integer(pairs_used), check.names = FALSE),
  file.path(DIR_TABLES, "inf_by_family_type.md"),
  note = paste("Lateness at next year's interview on the own chance of missing a payment interacted",
               "with family type, with the score band dummies, lateness and reaching the card limit",
               "this year, and state and year fixed effects. The first row is the slope for",
               "respondents without children and the other rows are differences from that slope.",
               "Standard errors are clustered by respondent. Pairs is the number of pairs of each",
               "family type in the regression."))
