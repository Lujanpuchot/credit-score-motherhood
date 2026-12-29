# 06_credit_constraints.R
# What is rationed, and what the household has to fall back on.
#
# Input:  data/derived/analysis_sample.rds
# Output: output/tables/con_*.md and .tex, output/figures/rationing.png
#
# 05_mechanism.R shows that mothers raising children alone reach the limit of a
# card more often, and that this accounts for part of the gap. Utilization is a
# ratio, and that result says nothing about which side of it moves. This script
# looks at the parts of the survey that speak to the denominator: what each
# family type asks for, what it is refused, what it says it needed and never
# asked for, and what it could draw on instead.

library(dplyr)
library(fixest)
library(ggplot2)

source("code/00_config.R")
source("code/utils.R")

sample <- readRDS(file.path(DIR_DERIVED, "analysis_sample.rds")) %>%
  filter(!is.na(family_type), !is.na(w))

controls <- c("age", "education", "employment", "owner", "hispanic", "race_black")

wmean <- function(x, w) {
  k <- !is.na(x) & !is.na(w)
  if (!any(k)) return(NA_real_)
  sum(x[k] * w[k]) / sum(w[k])
}

pct <- function(x) ifelse(is.na(x), "", sprintf("%.1f", 100 * x))

# 1. What is rationed ----

# Three things are asked about each kind of credit: whether the respondent
# applied for it (N4), how the request ended (N9, and N11 for a refinancing),
# and whether they needed it and did not apply because they expected to be
# turned down (N6 and N7, which ask the same thing in two formats and are never
# both answered). Read together they separate a refusal from a demand that never
# reaches the lender.
#
# N7 is put to respondents who applied for at least one kind of credit, about
# kinds they did not apply for. N6 is put, since June 2014, to respondents who
# applied for none and said they expected to be turned down. The other
# respondents who applied for none answer neither question, so the share who
# needed credit and did not ask is a share of those who answer N6 or N7.

products <- c("New credit card", "Mortgage or home loan", "Auto loan",
              "Card limit increase", "Loan limit increase", "Mortgage refinance",
              "Student loan")

unmet_demand <- function(k) {
  a <- sample[[paste0("N6_", k)]]
  b <- sample[[paste0("N7_", k)]]
  if_else(is.na(a) & is.na(b), NA_integer_,
          as.integer(coalesce(a, 0) == 1 | coalesce(b, 0) == 1))
}

rationing <- lapply(seq_along(products), function(k) {
  asked <- sample[[paste0("N4_", k)]]
  # The refinancing question is followed up in N11 rather than in N9, so N9_6 is
  # empty for everyone.
  ended <- if (k == 6) if_else(sample$refinance_granted == 0, 1L, 0L)
           else as.integer(sample[[paste0("N9_", k)]] == 3)
  sample %>%
    mutate(asked = asked, refused = if_else(asked == 1, ended, NA_integer_),
           unmet = unmet_demand(k)) %>%
    group_by(family_type) %>%
    summarise(product      = products[k],
              n_asked      = sum(asked == 1, na.rm = TRUE),
              n_unmet      = sum(!is.na(unmet)),
              share_asked  = wmean(asked, w),
              share_refused = if (sum(asked == 1, na.rm = TRUE) >= 30) wmean(refused, w) else NA_real_,
              share_unmet  = wmean(unmet, w),
              .groups = "drop")
}) %>% bind_rows()

# Refusal rates are left blank where fewer than thirty people in the cell asked
# for that kind of credit.
tab <- rationing %>%
  transmute(Product = product, Group = as.character(family_type),
            `Asked (%)` = pct(share_asked),
            `Refused when asked (%)` = pct(share_refused),
            `Needed it, did not ask (% of those answering N6 or N7)` = pct(share_unmet),
            `N asked` = n_asked, `N answering N6 or N7` = n_unmet) %>%
  arrange(Product)
write_md_table(
  tab, file.path(DIR_TABLES, "con_rationing.md"),
  note = paste("N7 is put to respondents who applied for at least one kind of credit, about kinds",
               "they did not apply for. N6 is put, since June 2014, to respondents who applied for",
               "none and said they expected to be turned down. The other respondents who applied for",
               "none answer neither question and are left out of the share who needed credit and did",
               "not ask. Refusal rates are left blank where fewer than thirty in the group asked for",
               "that kind of credit."))

cat("\nRationing by product:\n")
print(as.data.frame(tab), row.names = FALSE)

# The same four margins for the card, with the usual controls. The raw gaps in
# the table above are large and the cells that carry the refusal rates are
# small. For mothers raising children alone, about half of the gap in needing a
# card and not asking and most of the gap in needing a limit increase go once
# the controls are in.
asked_limit   <- sample$N4_4
refused_limit <- if_else(asked_limit == 1, as.integer(sample$N9_4 == 3), NA_integer_)

setFixest_dict(c(
  ask_limit = "Asked for a limit increase", refused_limit = "Refused the increase",
  unmet_limit = "Needed an increase, did not ask", unmet_card = "Needed a card, did not ask",
  raise_2000 = "Could raise $2,000", need_2000 = "Might need $2,000",
  discretionary_share = "Recreation and other, % of spending",
  committed_share = "Housing, utilities and food, % of spending",
  income_variable = "Income varies month to month", card_balance = "Card balance ($)",
  miss_payment_chance = "Chance of missing a payment", numeracy = "Numeracy, 0 to 6",
  risk_tolerance = "Financial risk tolerance", maxed_out = "Reached the card limit",
  expect_card = "Expects a card to be granted", expect_limit = "Expects an increase to be granted",
  income_bracket = "Household income bracket", age = "Age", owner = "Homeowner",
  hispanic = "Hispanic", race_black = "Black", credit_score_band = "Credit score band",
  FAMILY_TYPE_LABELS, state = "State", year = "Year", userid = "Respondent"
))

save_table <- function(models, name) {
  args <- list(models, cluster = ~userid, digits = 3, digits.stats = 3, fitstat = ~ n + r2,
               drop = "education|employment",
               signif.code = c("***" = 0.01, "**" = 0.05, "*" = 0.10))
  out <- do.call(etable, args)
  etable_to_md(out, file.path(DIR_TABLES, paste0(name, ".md")))
  do.call(etable, c(args, list(tex = TRUE, replace = TRUE,
                               file = file.path(DIR_TABLES, paste0(name, ".tex")))))
  print(out)
}

card_margin <- sample %>%
  mutate(ask_limit = N4_4, refused_limit = refused_limit,
         unmet_limit = unmet_demand(4), unmet_card = unmet_demand(1))

save_table(list(
  feols(xpd(ask_limit ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        card_margin, weights = ~w),
  feols(xpd(refused_limit ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        card_margin, weights = ~w),
  feols(xpd(unmet_limit ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        card_margin, weights = ~w),
  feols(xpd(unmet_card ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        card_margin, weights = ~w)
), "con_card_margin")

# 2. The denominator ----

# The survey never asks for the credit limit, so it cannot be measured directly.
# It gives the current balance on all cards (N2) and whether the respondent
# reached the limit of a card in the past 12 months (N3). A lower balance among
# those who reached a limit suggests a lower limit. The balance is not the
# amount owed when the limit was reached. The medians are unweighted.

cat("\nCard balance among cardholders not late in the past 12 months, by whether they reached the limit:\n")
balance <- sample %>%
  filter(has_card == 1, late_30_days == 0, !is.na(maxed_out), !is.na(card_balance)) %>%
  group_by(family_type, maxed_out) %>%
  summarise(median = median(card_balance), n = n(), .groups = "drop")
print(as.data.frame(balance), row.names = FALSE)

write_md_table(
  balance %>%
    transmute(Group = as.character(family_type),
              `At the limit` = ifelse(maxed_out == 1, "yes", "no"),
              `Median balance ($), unweighted` = format(median, big.mark = ","), N = n),
  file.path(DIR_TABLES, "con_balance.md"))

# 3. What there is to fall back on ----

# Two questions asked of everyone since October 2015: the percent chance of
# needing $2,000 for an unexpected expense in the next month, and the percent
# chance of being able to come up with it. The second is the buffer, from any
# source. A household with no buffer is one whose card balance does not come
# down.
#
# Columns 3 to 5 use the Household Spending module and need an interview of
# that module in the same calendar year. Column 4 also needs the ninth spending
# category (qsp5_9), which starts in 2015 and which some respondents leave
# blank. Column 5 needs the question on income variability, which also starts in
# 2015. The number of observations therefore differs across the columns.

save_table(list(
  feols(xpd(need_2000 ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        sample, weights = ~w),
  feols(xpd(raise_2000 ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        sample, weights = ~w),
  feols(xpd(committed_share ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        sample, weights = ~w),
  feols(xpd(discretionary_share ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        sample, weights = ~w),
  feols(xpd(income_variable ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        sample, weights = ~w)
), "con_buffer")

cat("\nRaw means of the two $2,000 questions and of the budget shares:\n")
print(as.data.frame(sample %>% group_by(family_type) %>%
  summarise(need = wmean(need_2000, w), can_raise = wmean(raise_2000, w),
            committed = wmean(committed_share, w), discretionary = wmean(discretionary_share, w),
            n_2000 = sum(!is.na(raise_2000)), n_budget = sum(!is.na(committed_share)),
            .groups = "drop")), row.names = FALSE, digits = 3)

# 4. Whether the pessimism is warranted ----

# Respondents also give the percent chance that a request of theirs would be
# granted. Column 1 has the usual controls and column 2 adds the band they report,
# which is what a lender would look at. If the gap goes when the band is held
# fixed, the expectation is in line with the record rather than below it.

save_table(list(
  feols(xpd(expect_card ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        sample, weights = ~w),
  feols(xpd(expect_card ~ family_type + i(credit_score_band) + income_bracket + ..c | state + year,
            ..c = controls), sample, weights = ~w),
  feols(xpd(expect_limit ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        sample, weights = ~w),
  feols(xpd(expect_limit ~ family_type + i(credit_score_band) + income_bracket + ..c | state + year,
            ..c = controls), sample, weights = ~w)
), "con_expectations")

# 5. What they expect of themselves ----

# The core survey asks everyone, every month, for the percent chance that they
# will not be able to make one of their debt payments over the next three
# months. Read against what actually happens to them it is a second reading of
# the same household. Column 1 is the gap by family type in that answer and
# column 2 holds the score band fixed. For mothers raising children alone the
# gap falls by more than half between the two columns.

cat("\nExpected chance of missing a payment, against the share who were late:\n")
print(as.data.frame(sample %>% group_by(family_type) %>%
  summarise(expects = wmean(miss_payment_chance, w), was_late = wmean(late_30_days, w),
            n = sum(!is.na(miss_payment_chance)), .groups = "drop")),
  row.names = FALSE, digits = 3)

# Column 3 asks whether numeracy and willingness to take financial risks explain
# any of this, and column 4 puts them into the utilization regression, which is
# the result the rest of the argument rests on. Both exist only for respondents
# who entered the panel from April 2015 on, when the last numeracy question
# (QNUM8) and the risk question (QRA1) were added, so columns 3 and 4 are
# estimated on those respondents.
save_table(list(
  feols(xpd(miss_payment_chance ~ family_type + income_bracket + ..c | state + year, ..c = controls),
        sample, weights = ~w),
  feols(xpd(miss_payment_chance ~ family_type + i(credit_score_band) + income_bracket + ..c |
              state + year, ..c = controls), sample, weights = ~w),
  feols(xpd(miss_payment_chance ~ family_type + i(credit_score_band) + numeracy + risk_tolerance +
              income_bracket + ..c | state + year, ..c = controls), sample, weights = ~w),
  feols(xpd(maxed_out ~ family_type + numeracy + risk_tolerance + income_bracket + ..c |
              state + year, ..c = controls), filter(sample, late_30_days == 0), weights = ~w)
), "con_own_risk")

# 6. Figure ----

# The question the figure answers is whether the credit a group is refused is
# the credit it says it needs. Mothers raising children alone against
# respondents without children, which are the two ends of the comparison.

fig <- rationing %>%
  filter(family_type %in% c("Mother, alone", "No children")) %>%
  tidyr::pivot_longer(c(share_refused, share_unmet), names_to = "margin", values_to = "share") %>%
  filter(!is.na(share)) %>%
  mutate(margin = factor(margin, c("share_unmet", "share_refused"),
                         c("Needed it and did not ask", "Refused when they asked")),
         product = factor(product, rev(products)))

p <- ggplot(fig, aes(100 * share, product, colour = family_type)) +
  geom_line(aes(group = product), colour = "grey70", linewidth = 0.6) +
  geom_point(size = 2.8) +
  facet_wrap(~margin, scales = "free_x") +
  scale_colour_manual(values = c("Mother, alone" = "#9B2335", "No children" = "#8C8C8C"),
                      name = NULL) +
  labs(x = "Left: percent of those who answer whether they needed it. Right: percent of those who applied.",
       y = NULL,
       title = "Credit needed and never asked for, and credit refused",
       subtitle = paste("Weighted shares, no controls. Refusal is shown where at least thirty",
                        "people in the cell applied for that kind of credit.")) +
  theme_minimal(base_size = 11) +
  theme(panel.grid.major.y = element_blank(), legend.position = "top",
        plot.title = element_text(face = "bold"))

ggsave(file.path(DIR_FIGURES, "rationing.png"), p, width = 9.5, height = 4.2, dpi = 200)
cat("\nfigure written to", file.path(DIR_FIGURES, "rationing.png"), "\n")
