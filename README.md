# clinChat

**Conversational interfaces for clinical data using Large Language Models in R.**

`clinChat` helps clinical researchers, biostatisticians, and data scientists explore structured clinical datasets through natural language chat interfaces. Built on `ellmer` and `shinychat`, it prioritizes privacy: your data stays local; the model only sees tool results you explicitly allow.

## Features

- Privacy-aware chat with clinical data frames
- Pre-built tools for summarization, counting, grouping, filtering, and graphing
- Clinical-specific tools for demographics and adverse event summaries
- Ready-to-launch Shiny chat applications
- Easy integration with ellmer providers (OpenAI, Anthropic, local models, etc.)
- Improved validation and error handling (version 0.3.0+)

## Installation

```r
install.packages("clinChat")
```

## Quick Start

```r
library(clinChat)

# Example clinical trial data
set.seed(42)
trial_data <- data.frame(
  subject_id = paste0("S", 1:50),
  age = sample(20:80, 50, replace = TRUE),
  sex = sample(c("M", "F"), 50, replace = TRUE),
  treatment = sample(c("Drug A", "Placebo"), 50, replace = TRUE),
  response = sample(c("Yes", "No"), 50, replace = TRUE),
  hemoglobin = round(rnorm(50, 13.5, 1.5), 1),
  ae_term = sample(c("Headache", "Nausea", "Fatigue", "None"), 50, replace = TRUE)
)

# Create chat — uses local Ollama by default (no API key needed)
chat <- create_clinical_chat(trial_data)

# Or use a cloud provider
# chat <- create_clinical_chat(trial_data, provider = "openai/gpt-4o-mini")

# Example questions
# chat$chat("What is the response rate by treatment?")
# chat$chat("Create a histogram of age")
# chat$chat("Give me a demographics summary")
# chat$chat("Summarize the adverse events")
# chat$chat("Summarize the hemoglobin lab values")
# chat$chat("Show treatment arm distribution")
# chat$chat("Which variables have the most missing data?")
```

## Launch a Shiny App

```r
# Local Ollama (default)
run_clinchat_app(trial_data, title = "Trial Data Chat")

# Or with OpenAI
# run_clinchat_app(trial_data, provider = "openai/gpt-4o-mini")
```

## Available Tools

- Dataset summarization
- Column description
- Counting and frequency tables
- Grouped summaries (mean, median, sum)
- Histogram, bar plot, and boxplot summaries
- Data filtering
- Demographics and baseline characteristics
- Adverse event summaries
- Laboratory parameter summaries
- Treatment arm summaries
- Missing data overview

## Privacy Notes

- Raw patient-level data is never sent to the LLM by default.
- Tools return aggregated summaries, counts, or filtered results.
- The default local Ollama provider keeps everything on your machine.
- Always review tool outputs before relying on model responses in regulated environments.

## Development Status

Version 0.2.0 includes local Ollama support, clinical tools, graphing, filtering, and improved error handling. Contributions and feedback are welcome.

## License

MIT
