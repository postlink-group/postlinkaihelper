\name{explain}
\alias{explain}
\title{Explain One or More Fitted postlink Models in Plain Language}
\usage{
explain(
  fit,
  context = NULL,
  provider = NULL,
  api_key = NULL,
  model = NULL,
  max_tokens = 2048,
  temperature = NULL,
  seed = NULL,
  verbose = TRUE
)
}
\arguments{
\item{fit}{A single fitted postlink object (e.g. from \code{plglm()},
\code{plcoxph()}), or a named list of fitted objects (postlink or
standard \code{glm}/\code{lm}). When a list is provided, comparison
mode is triggered automatically.}

\item{context}{Optional character string or file path. Study context passed
to the LLM to improve interpretation. Can be a short description or a
path to a \code{.txt} file containing longer context (e.g. a variable
dictionary or study background).}

\item{provider}{Character string. LLM provider to use. One of
\code{"anthropic"} (default if \code{ANTHROPIC_API_KEY} is set),
\code{"openai"}, \code{"gemini"}, or \code{"ollama"} (local, no key
needed). If \code{NULL}, auto-detected from available environment
variables.}

\item{api_key}{Character string. API key for the chosen provider. If
\code{NULL} (default), the key is read from the appropriate environment
variable (\code{ANTHROPIC_API_KEY}, \code{OPENAI_API_KEY}, or
\code{GEMINI_API_KEY}).}

\item{model}{Character string. Model name for the chosen provider.
Defaults: Anthropic -> \code{"claude-sonnet-4-6"}, OpenAI ->
\code{"gpt-4o"}, Gemini -> \code{"gemini-3.8-flash"}, Ollama ->
\code{"llama3"}.}

\item{max_tokens}{Integer. Maximum number of tokens in the LLM response.
Default \code{2048}.}

\item{temperature}{Numeric in \code{[0, 1]}. Controls randomness of the LLM
output. \code{0} gives the most deterministic output. Default is the
provider's own default.}

\item{seed}{Integer. Random seed for reproducibility (supported by OpenAI;
ignored by other providers).}

\item{verbose}{Logical. Print to console. Default \code{TRUE}.}
}
\value{
Invisibly returns the explanation as a character string with a
\code{"postlink_metadata"} attribute containing provider, model, and
token usage information.
}
\description{
Sends coefficient estimates and standard errors from one or more fitted
postlink models to a large language model (LLM) and returns a
plain-language interpretation. When a named list of models is provided,
the LLM compares results across all models.
}
\details{
For postlink objects, the LLM is informed that the coefficients are already
linkage-error-corrected and will not warn about bias that has been addressed.

Requires the \code{httr2} package (\code{install.packages("httr2")}).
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
fit_adj <- postlink::plglm(
  age_at_death ~ poly(unit_yob, 3, raw = TRUE),
  family     = "gaussian",
  adjustment = adj
)

Sys.setenv(ANTHROPIC_API_KEY = "sk-ant-...")
result <- explain(fit_adj)

# Multi-model comparison
fit_naive <- glm(age_at_death ~ poly(unit_yob, 3, raw = TRUE),
                 data = lifem, family = "gaussian")
explain(list(naive = fit_naive, adjusted = fit_adj))
}
}
