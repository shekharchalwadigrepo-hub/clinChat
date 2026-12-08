\name{create_clinical_chat}
\alias{create_clinical_chat}
\title{Create a clinical data chat object}
\usage{
create_clinical_chat(
  data,
  system_prompt = NULL,
  provider = NULL,
  model = "llama3.2",
  ...
)
}
\arguments{
\item{data}{A data.frame containing clinical data.}

\item{system_prompt}{Character. System prompt for the model. Defaults to a
clinical analyst persona that emphasizes accuracy and privacy.}

\item{provider}{Character or NULL. Provider string for ellmer::chat(),
e.g. "openai/gpt-4o-mini". If NULL (default), uses a local Ollama model.}

\item{model}{Character. Model name when using local Ollama (default "llama3.2").}

\item{...}{Additional arguments passed to ellmer::chat().}
}
\value{
An ellmer Chat object with clinical tools registered.
}
\description{
Creates an ellmer::Chat object pre-configured with tools for exploring
a clinical dataset. Data remains local; only tool results are shared with
the model.
}
\examples{
# Create sample clinical data (executable)
data <- data.frame(
  patient_id = 1:20,
  age = sample(25:80, 20, replace = TRUE),
  sex = sample(c("M", "F"), 20, replace = TRUE),
  outcome = sample(c("responder", "non-responder"), 20, replace = TRUE)
)

# Inspect available tools (no API key required)
tools <- clinical_tools(data)
length(tools)

# Create a chat (requires a valid provider or local Ollama)
if (FALSE) {
  chat <- create_clinical_chat(data)
}
}
