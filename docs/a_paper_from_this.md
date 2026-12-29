# A paper this survey can carry

Written September 2026, after the descriptive work in the README was done. It
records a question the project ran into rather than set out with, the evidence
for it that is already in [07_information.R](../code/07_information.R), and what
would have to happen next. It is a note to myself, not a draft.

## The question

A credit score is a lender's summary of a household. It is built from how the
household has repaid, how much of its available limit it uses, and how long and
how varied its file is. It contains no measure of whether the household could
find money tomorrow if it had to.

The sections in the README arrive at a household that was not late on a loan in
the past twelve months, sits close to its card limit, and has little to fall
back on. The score sees the first of those and not the third. That suggests a
question which is not about motherhood at all: **does a household know things
about its own credit behavior that its score leaves out?**

The Survey of Consumer Expectations is an unusually good place to ask, because
it carries on the same household a credit score, what actually happened to that
household, its own probability of missing a payment, its own probability of
being approved, and its own assessment of whether it could raise $2,000. Credit
bureau panels have the file and none of the beliefs. Household surveys have the
beliefs and no score. And a third of respondents are interviewed in two calendar
years, four or eight months apart, so this year's answers can be set against
what they report at next year's interview.

## What is already there

2,812 respondents appear in two consecutive years. Everything below holds this
year's score band fixed with a full set of dummies, so the coefficient is
whatever is left after a lender's summary statistic has been used.

A household's own stated probability of missing a debt payment over the next
three months predicts whether it reports a late payment at next year's
interview, 0.0041 per point (standard error 0.0005), and where its score band
goes, -0.0037 (0.0009). The lateness question covers the twelve months before
each interview, so next year's answer includes months before this year's
interview. The answer alone takes the R-squared on lateness at next year's
interview from 0.19 to 0.29
([inf_band_only](../output/tables/inf_band_only.md)). Its assessment of whether
it could raise $2,000 separately predicts next year's band, 0.0021 (0.0006)
([inf_next_year](../output/tables/inf_next_year.md)).

Two things could account for that and do not.

The first is that the household may simply be restating what already happened to
it, which the score contains. Holding this year's delinquency and this year's
use of the limit fixed as well, the coefficient falls by about a third and stays
where it was in significance, 0.0027 (0.0005).

The second is that the band is what the respondent says it is, so it measures
the real score with error, and a control measured with error leaves room for
anything correlated with the truth. Respondents who checked their score within
the past six months report it with less error than those who last checked it
more than a year ago or never, and attenuation predicts a larger coefficient in
the second group. It is larger, 0.0038 (0.0010) against 0.0026 (0.0006), but the
well-measured group keeps about seventy per cent of it
([inf_measurement](../output/tables/inf_measurement.md)). Measurement error
may inflate this result; it does not create it.

The slope for mothers, alone or with a partner, and for partnered fathers is not
distinguishable from that of respondents without children. For fathers raising
children alone it is 0.0058 higher (0.0012), on 17 pairs
([inf_by_family_type](../output/tables/inf_by_family_type.md)).

## Why it is worth writing

If it holds, it says something about credit allocation rather than about
mothers. A score that omits liquidity misprices the households that have none,
and those households know it. They are not wrong about lenders either: among
mothers raising children alone, the expectation of being approved tracks the
band they report almost exactly
([con_expectations](../output/tables/con_expectations.md)). They are right about
the lender and they know something the lender does not.

Motherhood then becomes the application rather than the subject. Mothers raising
children alone put the chance of raising $2,000 at 38.9%, against 72.6% for
respondents without children
([summary_by_family_type](../output/tables/summary_by_family_type.md)). The
question about all households is also the one this survey can support, because it
needs the whole sample rather than the cells that are thin.

## What it still needs

- **More years.** The sample runs from 2014 to 2019 because the core microdata
  on hand stop in 2019, while the credit module already reaches 2023. The Fed
  publishes a 2020 to 2024 core file. Adding it is a download, one more name in
  `00_config.R` and one more argument in `01_build_sample.R`, and it is worth
  roughly half a sample again, which is also what the thin cells need.
- **A second survey to repeat it on**, and a third for the ratio. See below.
- **Something with an actual score.** Everything here is a self-reported band.
  The measurement-error check above is a defense, not a solution.
- **A reason for the beliefs.** The paper says households hold information the
  score omits. It does not say what the information is. The buffer is one
  candidate and the survey has it; expected income and job loss are two more and
  the core survey has those too.

## Where else this can be looked at

Read from the questionnaires of each survey in September 2026, not from a
paper that uses them. The three do different jobs and none of them replaces
this one.

| | SCE (used here) | NFCS | SCF |
|:---|:---|:---|:---|
| Credit standing | Score in five bands (`N22`) | Self-rated credit record, five points, very bad to very good (`J32`); not a score | Not asked |
| Use of the limit | Reached the limit of a card, yes or no (`N3`) | Charged an over-the-limit fee for exceeding the credit line (`F2_5`); also carried a balance and was charged interest (`F2_2`), and paid the minimum only (`F2_3`) | **Credit limit and balance on bank cards**, so an actual ratio |
| Missed payments | Late by 30 and by 90 days (`N15`, `N16`) | Charged a late fee (`F2_4`) | Whether the bill is usually paid off each month |
| Buffer | Percent chance of needing and of raising $2,000 (`N24`, `N25`) | Confidence of raising $2,000, four points (`J20`), and where the money would come from (`J60`) | Not directly |
| Credit wanted and not applied for | By kind of credit (`N6`, `N7`) | Not checked | Reasons for being turned down, and reasons for not applying |
| Household | Children by age band, partner, gender | Financially dependent children (`A11`), partner status (`A7a`), gender | Children under 18 in the household, marital history |
| Design | Panel, respondents seen up to twelve months | Repeated cross-section, six waves 2009 to 2024 | Repeated cross-section, triennial |
| Size | 11,393 person-years | Over 25,000 per wave | 4,602 families in 2022 |

What each one is for:

- **The SCE is the only one that can do the panel test**, and the only one that
  has a credit score and the household's own expectations on the same person.
  Nothing below replaces it.
- **The NFCS is for power.** Its credit card battery separates a late fee from
  an over-the-limit fee, which is the distinction the whole argument rests on,
  and it asks the $2,000 question. Its outcome is a self-rated credit record
  rather than a score, which is a real difference and would have to be
  discussed. With more than 25,000 respondents a wave, the cells that are thin
  here stop being thin.
- **The SCF is for the denominator.** It records the credit limit on bank cards
  alongside the balance, which is the one thing this survey never asks and the
  quantity the argument is about. It also asks why someone was turned down and
  why they did not apply.

## What does not work

- Anything causal about motherhood. Family structure is chosen, and this survey
  observes composition once, at the respondent's first interview.
- The Medicaid expansion as a design. The state identifier is there, but the
  cells by state, year and family type are far too small.
- A utilization ratio. The survey asks for balances and never for limits.

## What to get, in the order worth getting it

None of this is on my machine. All of it is public and free, and the links
were checked in September 2026.

**1. The 2020-2024 core microdata of this survey.** The only item here that
improves work already written. The credit module on hand already runs to 2023
and the sample stops in 2019 because the core files stop there, so roughly half
of what has already been downloaded is sitting unused. The file is
`frbny-sce-public-microdata-20-24.xlsx` on
<https://www.newyorkfed.org/microeconomics/sce>; adding it is one more name in
`FILES_RAW` and one more argument to the `bind_rows` in `01_build_sample.R`. It
is worth about half a sample again, which is what the thin cells need. The
Credit Access and Household Spending files are served under a fixed name and
gain waves over time, so the copies on hand are probably behind as well.

**2. The NFCS**, the FINRA Foundation's National Financial Capability Study, at
<https://finrafoundation.org/data-and-downloads>. Six waves between 2009 and
2024, over 25,000 adults in each, representative by state, a flat file with no
imputation. Its credit card battery separates being charged a late fee from
being charged a fee for exceeding the credit line, which is the distinction the
whole argument turns on and is better measured there than here, and it asks the
$2,000 question. Its measure of standing is a self-rated credit record rather
than a score band, which is a real difference and would have to be argued. Use
it to find out whether the cross-sectional results in the README survive a
sample about thirteen times larger, with the six waves pooled.

**3. The SCF**, the Federal Reserve Board's Survey of Consumer Finances, at
<https://www.federalreserve.gov/econres/scfindex.htm>. Triennial, 4,602
families in 2022, with a heavy oversample of the wealthy. It is the only one of the
three that records the credit limit on bank cards next to the balance, so it is
the only one where utilization is measured rather than inferred, and it asks
why a household was turned down and why it did not apply. It is also the
hardest to use: the public file carries five implicates per household from
multiple imputation, so estimates have to be run on each and combined, and
standard errors come from replicate weights. Budget time for that before
starting.

**Also unused, and already free.** This survey has five modules and only two of
them are in `data/raw`. The Housing Survey would speak to the mortgage margin,
where mothers raising children alone apply least and report more unmet need
than every group but fathers raising children alone. The Labor Market Survey
carries actual earnings and job transitions, which is the link to the labor
market child penalty that the README currently asserts and cannot show. The
Public Policy Survey I have not looked at.

None of these observes a birth, so none of them makes the motherhood question
causal. For that it is still a credit bureau panel.
