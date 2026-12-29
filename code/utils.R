# utils.R
# Small helpers to write tables as GitHub-flavored markdown.

# A note, if given, is written under the table as a paragraph of its own.
write_md_table <- function(df, path, align_first = "l", note = NULL) {
  df[] <- lapply(df, as.character)
  header <- paste0("| ", paste(names(df), collapse = " | "), " |")
  rule   <- paste0("|", paste(c(if (align_first == "l") ":---" else "---:",
                                rep("---:", ncol(df) - 1)), collapse = "|"), "|")
  body   <- apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))
  writeLines(c(header, rule, body, if (!is.null(note)) c("", note)), path, useBytes = TRUE)
}

# One row of the tables that save the contrast between mothers and fathers
# raising children alone: the difference between the two coefficients, its
# standard error, the z statistic, the two-sided p-value and the number of
# observations of the model.
contrast_row <- function(label, d, se, n) {
  data.frame(Model = label, `Mother alone minus father alone` = sprintf("%.3f", d),
             `Std Error` = sprintf("(%.3f)", se), z = sprintf("%.2f", d / se),
             p = sprintf("%.4f", 2 * pnorm(-abs(d / se))),
             Observations = format(n, big.mark = ","), check.names = FALSE)
}

# Labels of the family_type coefficients for setFixest_dict(). fixest names each
# coefficient by the variable followed by the level.
FAMILY_TYPE_LABELS <- c(
  "family_typeFather, alone" = "Father, alone", "family_typeFather, partnered" = "Father, partnered",
  "family_typeMother, alone" = "Mother, alone", "family_typeMother, partnered" = "Mother, partnered"
)

# fixest::etable() returns a data frame whose first column holds the row labels
# and whose separator rows are made of dashes or underscores; drop those rows.
etable_to_md <- function(tab, path) {
  names(tab)[1] <- " "
  names(tab) <- sub("^model (\\d+)$", "(\\1)", names(tab))
  is_rule <- apply(tab, 1, function(r) all(grepl("^[-_ ]*$", r)))
  tab <- tab[!is_rule, , drop = FALSE]
  tab[] <- lapply(tab, function(x) sub("^-+$", "", x))
  tab[[1]] <- sub(":$", "", tab[[1]])
  write_md_table(tab, path)
}
