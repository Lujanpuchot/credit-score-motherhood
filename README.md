# Credit scores, gender and motherhood

An exploratory project on the child penalty in access to credit, using the Survey of Consumer Expectations of the Federal Reserve Bank of New York. It extends my undergraduate thesis at Universidad de Buenos Aires, *Credit Gaps and Motherhood: Unraveling Gender Disparities in Financial Access* (2024), and asks whether mothers report lower credit scores than fathers and than women without children, and where any gap of that kind comes from.

Mothers raising children alone do report lower scores than fathers in the same situation, and the gap does not come from late payments in the past twelve months: they are late as often as single fathers are. What differs is how often they reach the limit of a card. They also have less to fall back on if something happens than respondents without children. Following the same households into the next calendar year, four or eight months later, what a household says about its own chances of missing a payment predicts what happens to it, over and above the score a lender would read. The project started from motherhood and ends on what a credit score leaves out.

Started in January 2025 and parked while I finish my M.A. thesis. Where it was heading when it stopped is in [docs/a_paper_from_this.md](docs/a_paper_from_this.md).

## Question

The child penalty in the labor market is well documented. Much less is known about credit, even though a credit score decides whether a household can borrow, and at what price, to smooth spending on health, education and housing, which is when children make borrowing most valuable.

What changed the question is where the gap turns out to sit. A score is built mostly from two things, the record of past payments and the share of the available limit in use, and mothers raising children alone are late on a loan payment about as often as fathers raising children alone. So the working hypothesis is now about revolving use rather than default: what separates a mother raising children alone from a father doing the same is a balance she does not pay down. Motivation, hypotheses and literature are in [docs/project_outline.md](docs/project_outline.md).

## Data

The Survey of Consumer Expectations (SCE) is a monthly rotating panel of about 1,300 U.S. household heads, who stay in the panel for up to twelve months. I use the core survey for 2013-2019, the Credit Access module, which is fielded every four months and since February 2014 asks respondents for their credit score in five bands, below 620, 620-679, 680-719, 720-760 and above 760, and the Household Spending module, which carries the composition of monthly spending. Demographics and household composition come from each respondent's first interview.

The unit of observation is a person-year. The analysis sample has 11,393 observations from 8,580 respondents between 2014 and 2019. The microdata are public but are not redistributed here; [data/README.md](data/README.md) explains how to get them.

## Results

The regressions and the group means below are weighted with the survey weight of the credit module, and standard errors are clustered by respondent. The medians in [con_balance](output/tables/con_balance.md) and the means in [summary_by_group](output/tables/summary_by_group.md) are unweighted. The weights change the gender gap little: it is 0.169 of a band weighted and 0.180 unweighted ([reg_gender_gap](output/tables/reg_gender_gap.md)).

### The gap

Gender and partnership are crossed into one variable so that every family type is measured against the same reference, respondents without children, and the comparison that matters is a difference between two coefficients rather than a sum of three.

| Against respondents without children | Raw | + income | + controls | + state and year |
|:---|---:|---:|---:|---:|
| Father, partnered | 0.073 (0.061) | -0.313*** (0.056) | -0.136*** (0.053) | -0.139*** (0.052) |
| Father, alone | -0.577** (0.252) | -0.491** (0.216) | -0.231 (0.194) | -0.201 (0.178) |
| Mother, partnered | -0.746*** (0.072) | -0.896*** (0.058) | -0.522*** (0.058) | -0.515*** (0.057) |
| Mother, alone | -1.58*** (0.092) | -1.12*** (0.089) | -0.580*** (0.079) | -0.574*** (0.077) |
| Observations | 11,387 | 11,323 | 11,117 | 11,106 |

A mother raising children alone reports **0.373 of a band less than a father in the same situation** (standard error 0.189, p = 0.049). Without the survey weights the same contrast is 0.281 (0.158, p = 0.075) ([reg_contrast](output/tables/reg_contrast.md)). Fathers raising children alone are not distinguishable from respondents without children once income and the rest are held fixed; mothers are, with or without a partner. An ordered logit on family type and income, which estimates the cut points instead of assuming the bands are equally spaced, gives the same ordering as the `+ income` column ([reg_ordered_logit](output/tables/reg_ordered_logit.md)).

A partner matters less than it looks. Raw, one is worth most of a band to a mother, 1.58 against 0.746; with income and homeownership in the regression the two are almost the same, 0.574 against 0.515.

Neither the number of children nor the age of the youngest moves the score. Among fathers, one more child goes with -0.008 of a band (0.034) and a youngest child under six with 0.039 (0.093). The differences for mothers are -0.014 (0.047) and 0.060 (0.117), and none of the four is distinguishable from zero ([reg_children_dose](output/tables/reg_children_dose.md)). The penalty attaches to being a mother, not to how much care the children currently need.

### Late payments

![Credit score by family type, split by whether the respondent was more than 30 days late on a loan payment in the past 12 months](output/figures/gap_by_delinquency.png)

Mothers and fathers raising children alone were more than 30 days late on a loan payment in the past twelve months at almost the same rate, 20.9% and 21.1%, against 5.3% among respondents without children ([summary_by_family_type](output/tables/summary_by_family_type.md)). With the controls, mothers raising children alone are late more often than respondents without children by 7.9 points (standard error 2.6), and mothers with a partner by 8.2 points (1.5) ([mech_delinquency](output/tables/mech_delinquency.md)). If the gap between mothers and fathers raising children alone came from late payments in those twelve months, it would close among the respondents who were not late. It widens: restricted to them, a mother raising children alone reports 0.663 of a band less than a father doing the same (0.183, p < 0.001) against 0.373 in the whole sample ([mech_gap_clean_payers](output/tables/mech_gap_clean_payers.md), [mech_contrast](output/tables/mech_contrast.md)). A score keeps late payments for years, so older ones can still be part of the gap.

### It is the balance carried

Among cardholders who were not late in the past twelve months, 35.5% of mothers raising children alone had reached a card limit during the year, against 14.1% of respondents without children and 7.2% of fathers raising children alone. With the full controls the difference with respondents without children is 10 percentage points (4.0), and card holding itself is not where they differ ([mech_at_limit](output/tables/mech_at_limit.md)). That one variable absorbs about a fifth of their score gap with respondents without children, which goes from 0.527 to 0.409. It absorbs about a third of their gap with fathers raising children alone, which goes from 0.668 to 0.431 ([mech_absorbed](output/tables/mech_absorbed.md)). Being at the limit is an outcome, so this is accounting: it says where the gap sits, not what put it there.

They are not borrowing more. Among the same cardholders, the unweighted median balance of someone who reports having reached the limit is $5,000 for a mother raising children alone (N 90), $8,000 for a mother with a partner (N 221) and for a respondent without children (N 769), and $15,500 for a partnered father (N 172). It is $2,000 for the 7 fathers raising children alone in that cell ([con_balance](output/tables/con_balance.md)). Hitting the ceiling while owing less suggests a lower ceiling. With the controls, they apply for credit 9.6 points more often than respondents without children and are no more likely to be refused ([mech_access](output/tables/mech_access.md)). Without controls they are refused more often: 28.5% against 16.2% for a new card, 18.6% against 5.3% for an auto loan and 44.4% against 27.6% for a card limit increase ([con_rationing](output/tables/con_rationing.md)).

### What the household has to fall back on

Respondents give the percent chance of needing $2,000 for an unexpected expense in the next month, and the percent chance of being able to come up with it. Mothers raising children alone put the first at 30.5%, the lowest of any family type, and the second at 38.9% against 72.6% for respondents without children ([summary_by_family_type](output/tables/summary_by_family_type.md)). With income, homeownership, education, employment, race, state and year held fixed, the gap in raising the money is 9.5 points for mothers alone and 9.9 for mothers with a partner, both precisely estimated, while the gap in expecting to need it is not distinguishable from zero for either ([con_buffer](output/tables/con_buffer.md)). The same exposure to a shock and half the capacity to absorb one, which is a reason for a balance that does not come down.

What mothers raising children alone expect from an application tracks the band they report almost exactly, so the pessimism is an accurate reading of a low score rather than something added on top of it ([con_expectations](output/tables/con_expectations.md)). They report having needed credit and not applied for it more often than every group except fathers raising children alone, whose cells hold 20 to 57 person-years, across all seven kinds the module asks about. These are shares of the respondents who answer that question ([con_rationing](output/tables/con_rationing.md)). About half of their gap with respondents without children for a new card, and most of it for a card limit increase, go once the controls are in ([con_card_margin](output/tables/con_card_margin.md)).

### What the household knows and the score does not

The panel side of the survey is what none of the above uses. A third of respondents are interviewed in two calendar years, four or eight months apart, so this year's answers can be set against what they report at next year's interview ([07_information.R](code/07_information.R)). The lateness question covers the twelve months before each interview, so next year's answer includes months before this year's interview.

Holding the reported band fixed with a full set of dummies, a household's own stated chance of missing a debt payment over the next three months predicts whether it reports a late payment at next year's interview, 0.0041 per point (0.0005), and where its band ends up, -0.0037 (0.0009) ([inf_next_year](output/tables/inf_next_year.md)). That one answer takes the R-squared on lateness at next year's interview from 0.19 to 0.29 ([inf_band_only](output/tables/inf_band_only.md)). It survives holding this year's delinquency and use of the limit fixed, 0.0027 (0.0005), and it survives the objection that a self-reported band is a poor control: among respondents who checked their score within six months the coefficient is 0.0026 (0.0006), against 0.0038 (0.0010) for those who last checked it more than a year ago or never ([inf_measurement](output/tables/inf_measurement.md)). Measurement error may inflate the coefficient, but it does not produce it.

The slope for mothers, alone or with a partner, and for partnered fathers is not distinguishable from that of respondents without children. For fathers raising children alone it is 0.0058 higher (0.0012), on 17 pairs ([inf_by_family_type](output/tables/inf_by_family_type.md)).

### Race

Black men report scores 1.18 of a band lower than other men, and 0.64 lower with the controls. The gap is about the same for Black women: the interaction of female and Black is -0.029 (0.145) and -0.065 (0.114) ([reg_race](output/tables/reg_race.md)).

### How to read this

These are associations. Fertility and partnership are choices correlated with many things that also move credit histories, so nothing here identifies the effect of having a child, and household composition is measured at each respondent's first interview and carried forward.

There are two caveats. The score is self-reported in five bands, although mothers raising children alone are the group that checked it most recently, 72% within six months against 62% of respondents without children, so if anything their answer is the better informed one. And there are 110 person-years of fathers raising children alone against 468 of mothers, so the comparison the design is built around is the least precisely estimated one in the table: the more precise comparison is the one against respondents without children ([summary_by_family_type](output/tables/summary_by_family_type.md)).

## What this would add

The child penalty in earnings is well measured, and gender differences in credit have been studied mostly on the extensive margin, on who is approved and at what rate. Three things here would be new: measuring the penalty in the credit record rather than in earnings, since earnings recover after a birth while a file is a stock that carries the shock into the price of future borrowing; splitting the gap into the components a score is built from, because a penalty for failing to pay and a penalty for borrowing have different remedies, and rules that age derogatory marks off a file do nothing about the second; and comparing mothers with fathers raising children alone, which holds household structure fixed and varies only the gender of the parent. Doing it properly needs a credit bureau panel with an event study around a first birth. What this survey can do is say what to look for.

## Next steps

- **The limit itself.** Everything above infers it. A bureau panel measures it next to the balance and turns the indicator for hitting the ceiling into a ratio.
- **Whether it lasts.** The same person can be followed from one year to the next: who is still at the limit, and whether a limit cut predicts being at the ceiling at next year's interview.
- **The mortgage margin.** Mothers raising children alone apply for a mortgage less often than anyone and report needing one and not asking more often than every group but fathers raising children alone. Staying out of the market that builds equity is a penalty on wealth rather than on the price of credit.
- **Who is answering for the household.** Mothers living with a partner are the least likely of any group to make more than an equal share of the household's financial decisions, 29% against 39% of partnered fathers, and the only group whose expectations of being approved sit below what their band implies.
- **Policy.** The Medicaid expansion of 2014 as variation in the financial cost of health shocks, with the state identifier already in the sample. If the mechanism is the balance and not the missed payment, it should show in utilization before it shows in delinquency.

## Repository

```
run_all.R                every script in order
code/
  00_config.R            paths
  01_build_sample.R      raw files -> one record per person and year
  02_analysis_sample.R   sample restriction and variable construction
  03_descriptives.R      summary tables and figure
  04_regressions.R       regression tables (markdown and LaTeX), weighted
  05_mechanism.R         payment history against balances: where the gap sits
  06_credit_constraints.R what is rationed, and what the household can fall back on
  07_information.R       what a household knows that its score does not
  utils.R                table helpers
data/README.md           how to obtain the microdata
docs/project_outline.md  motivation, hypotheses and literature, from January 2025
docs/a_paper_from_this.md  the question the project ran into, and what it would need
output/                  tables and figures produced by the code
```

The code runs in R 4.5 with `dplyr`, `tidyr`, `readxl`, `ggplot2`, `fixest`, `MASS` and `sandwich`. Put the four raw files in `data/raw`, or point `SCE_DATA_DIR` at them, and run `run_all.R` from the repository root.

## On the code

The research is mine: the question, the choices about the data and what to conclude from the results. The scripts here were rewritten with Claude Code from my working versions, which is also how the documentation was drafted.

María Luján Puchot
