<!-- README.md is generated from README.Rmd. Please edit that file -->

# postlinkai

<!-- badges: start -->
[![R-CMD-check](https://github.com/postlink-group/postlinkaihelper/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/postlink-group/postlinkaihelper/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

AI-powered helper functions for the
[postlink](https://github.com/postlink-group/postlink) R package.
Provides plain-language interpretation of linkage-corrected model
results and formatted analysis report generation.

## Overview

- **`explain()`** -- sends coefficient estimates from a fitted postlink
  model to an LLM and returns a plain-language interpretation
- **`generate_report()`** -- produces a structured analysis report
  (Markdown, HTML, Quarto, or Quarto manuscript)

## Supported LLM Providers

| Provider | Environment variable |
|----------|---------------------|
| Anthropic (default) | `ANTHROPIC_API_KEY` |
| OpenAI | `OPENAI_API_KEY` |
| Google Gemini | `GEMINI_API_KEY` |
| Ollama (local) | -- (no key needed) |

## Installation

``` r
# Using pak (recommended)
pak::pak("postlink-group/postlinkaihelper")

# Using remotes
remotes::install_github("postlink-group/postlinkaihelper")
```

Requires the [postlink](https://github.com/postlink-group/postlink)
package and [httr2](https://httr2.r-lib.org/) for LLM API calls.

## Usage

``` r
library(postlink)
library(postlinkai)

# Load the LIFE-M demo dataset
data("lifem", package = "postlink")

# Fit an adjMixture model
adj <- adjMixture(
  linked.data  = lifem,
  m.formula    = ~ commf + comml,
  m.rate       = 0.05,
  safe.matches = hndlnk
)
fit_adj <- plglm(
  age_at_death ~ poly(unit_yob, 3, raw = TRUE),
  family     = "gaussian",
  adjustment = adj
)

# Get a plain-language explanation (Anthropic)
Sys.setenv(ANTHROPIC_API_KEY = "sk-ant-...")
explain(fit_adj)

# Generate a full report
fit_naive <- glm(
  age_at_death ~ poly(unit_yob, 3, raw = TRUE),
  data   = lifem,
  family = "gaussian"
)
generate_report(
  list("Naive" = fit_naive, "Adjusted" = fit_adj),
  output_file   = "lifem_report.Rmd",
  output_format = "rmd"
)
```
