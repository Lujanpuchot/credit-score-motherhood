# 03_descriptives.R
# Summary statistics by gender and presence of children, the distribution of
# credit score bands across the same groups, and weighted means by family type.
#
# Input:  data/derived/analysis_sample.rds
# Output: output/tables/summary_by_group.md
#         output/tables/summary_by_family_type.md
#         output/figures/score_bands_by_group.png

library(dplyr)
library(tidyr)
library(ggplot2)

source("code/00_config.R")
source("code/utils.R")

sample <- readRDS(file.path(DIR_DERIVED, "analysis_sample.rds")) %>%
  filter(!is.na(female), !is.na(child_under18)) %>%
  mutate(group = paste(ifelse(female == 1, "Women", "Men"),
                       ifelse(child_under18 == 1, "with children", "without children")),
         group = factor(group, levels = c("Women with children", "Women without children",
                                          "Men with children", "Men without children")))

# Summary table ----

# The means in this table and the shares in the figure are unweighted.
summary_by_group <- sample %>%
  group_by(group) %>%
  summarise(
    `Observations`              = n(),
    `Credit score band (1-5)`   = mean(credit_score_band),
    `Score below 620`           = mean(credit_score_band == 1),
    `Score above 760`           = mean(credit_score_band == 5),
    `Household income bracket (1-11)` = mean(income_bracket, na.rm = TRUE),
    `Married or with a partner` = mean(partner, na.rm = TRUE),
    `Homeowner`                 = mean(owner, na.rm = TRUE),
    `Bachelor's degree or more` = mean(education %in% c("Bachelor's degree", "Graduate degree")),
    `Working full time`         = mean(employment == "Full time", na.rm = TRUE),
    `Age`                       = mean(age, na.rm = TRUE),
    .groups = "drop"
  )

table_out <- summary_by_group %>%
  pivot_longer(-group, names_to = " ") %>%
  mutate(value = case_when(` ` == "Observations" ~ format(round(value), big.mark = ","),
                           ` ` == "Age" ~ sprintf("%.1f", value),
                           TRUE ~ sprintf("%.2f", value))) %>%
  pivot_wider(names_from = group, values_from = value)

write_md_table(table_out, file.path(DIR_TABLES, "summary_by_group.md"),
               note = "Unweighted means of the person-years in each group.")
print(table_out)

# Distribution of score bands ----

band_labels <- c("Below 620", "620-679", "680-719", "720-760", "Above 760")

bands <- sample %>%
  count(group, credit_score_band) %>%
  group_by(group) %>%
  mutate(share = n / sum(n),
         band  = factor(credit_score_band, levels = 1:5, labels = band_labels))

p <- ggplot(bands, aes(x = band, y = share, fill = group)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.75) +
  scale_y_continuous(labels = function(x) paste0(round(100 * x), "%")) +
  scale_fill_manual(values = c("#9B2335", "#D98C95", "#1F3A5F", "#8FA6C4")) +
  labs(x = "Self-reported credit score", y = "Share of group", fill = NULL,
       caption = "Unweighted shares of the person-years in each group") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top", panel.grid.major.x = element_blank())

ggsave(file.path(DIR_FIGURES, "score_bands_by_group.png"), p, width = 8, height = 4.5, dpi = 200)

# Means by family type ----

# Weighted with the survey weight of the credit module, on the person-years with
# a family type and a weight, which is the sample of 06_credit_constraints.R and
# 07_information.R. Each row uses the person-years that answer that question.
by_family <- sample %>%
  filter(!is.na(family_type), !is.na(w)) %>%
  group_by(family_type) %>%
  summarise(
    `Person-years` = n(),
    `Checked the score within six months (%)` =
      100 * weighted.mean(score_last_checked <= 2, w, na.rm = TRUE),
    `Makes more than an equal share of the financial decisions (%)` =
      100 * weighted.mean(decides_alone, w, na.rm = TRUE),
    `More than 30 days late in the past 12 months (%)` =
      100 * weighted.mean(late_30_days, w, na.rm = TRUE),
    `Chance of needing $2,000 (%)` = weighted.mean(need_2000, w, na.rm = TRUE),
    `Chance of being able to raise $2,000 (%)` = weighted.mean(raise_2000, w, na.rm = TRUE),
    .groups = "drop"
  )

family_out <- by_family %>%
  pivot_longer(-family_type, names_to = " ") %>%
  mutate(value = if_else(` ` == "Person-years", format(round(value), big.mark = ",", trim = TRUE),
                         sprintf("%.1f", value))) %>%
  pivot_wider(names_from = family_type, values_from = value)

write_md_table(family_out, file.path(DIR_TABLES, "summary_by_family_type.md"),
               note = paste("Weighted with the survey weight of the credit module, except the count of",
                            "person-years. Each row uses the person-years that answer that question. The",
                            "last two rows are means of a percent chance."))
print(family_out)
