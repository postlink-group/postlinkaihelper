\name{generate_report}
\alias{generate_report}
\title{Generate an Analysis Report from One or More Fitted Models}
\usage{
generate_report(
  fit,
  output_file = NULL,
  output_format = c("rmd", "qmd", "html", "text"),
  context = NULL,
  provider = NULL,
  api_key = NULL,
  model = NULL,
  render = FALSE
)
}
\arguments{
\item{fit}{Either a single fitted postlink object (e.g. from \code{plglm()}),
or a named list of fitted objects (mix of postlink and standard
\code{glm}/\code{lm}). The last postlink object in the list is treated
as the primary adjusted model. List names are used as column headers.
Example: \code{list("Naive" = fit_glm, "Adjusted" = fit_plglm)}.}

\item{output_file}{File path for the output including extension.
Defaults to \code{"postlink_report.Rmd"}.}

\item{output_format}{One of \code{"rmd"} (default), \code{"qmd"},
\code{"html"}, or \code{"text"}.}

\item{context}{An optional named list with study context. All fields are
optional: \code{study}, \code{dataset}, \code{n_total},
\code{outcome_label}, \code{predictor_label},
\code{linkage_description}.}

\item{provider}{Character string. LLM provider for the AI-generated Results
summary. One of \code{"anthropic"} (default if \code{ANTHROPIC_API_KEY}
is set), \code{"openai"}, \code{"gemini"}, or \code{"ollama"} (local,
no key needed). If \code{NULL}, auto-detected from available environment
variables.}

\item{api_key}{Character string. API key for the chosen provider. If
\code{NULL} (default), read from the appropriate environment variable
(\code{ANTHROPIC_API_KEY}, \code{OPENAI_API_KEY}, or
\code{GEMINI_API_KEY}).}

\item{model}{Character string. Model name for the chosen provider.
Defaults: Anthropic -> \code{"claude-sonnet-4-6"}, OpenAI ->
\code{"gpt-4o"}, Gemini -> \code{"gemini-3.8-flash"}, Ollama ->
\code{"llama3"}.}

\item{render}{Logical. Render after writing. Default \code{FALSE}.}
}
\value{
Invisibly returns the file path, or the report text if
\code{output_format = "text"}.
}
\description{
Extracts numerical results from fitted model objects and produces a
structured analysis report with four sections: Data, Methods, Results,
and References. When \code{fit} is a named list, a comparison table is
automatically included in the Results section.
}
\details{
Requires the \code{httr2} package for LLM-generated summaries
(\code{install.packages("httr2")}). The report can also be generated
without an LLM provider, in which case the Results section will contain
only the coefficient tables.
}
\examples{
\dontrun{
data("lifem", package = "postlink")
adj <- postlink::adjMixture(
  linked.data  = lifem,
  m.formula    = ~ commf + comml,
  m.rate       = 0.05,
  safe.matches = hndlnk
)
fit_adj   <- postlink::plglm(
  age_at_death ~ poly(unit_yob, 3, raw = TRUE),
  family = "gaussian", adjustment = adj
)
fit_naive <- glm(
  age_at_death ~ poly(unit_yob, 3, raw = TRUE),
  data = lifem, family = "gaussian"
)

# Single model
generate_report(fit_adj)

# List of models with comparison table
generate_report(
  list("Naive" = fit_naive, "Adjusted" = fit_adj),
  output_file   = "lifem_report.Rmd",
  output_format = "rmd"
)
}
}
