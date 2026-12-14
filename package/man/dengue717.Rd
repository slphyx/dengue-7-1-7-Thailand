\name{dengue717}
\alias{read_dengue}
\alias{validate_dengue}
\alias{data_quality}
\alias{weekly_baseline}
\alias{weekly_threshold}
\alias{detect_outbreaks}
\alias{shorten_by_k}
\alias{shorten_to_target}
\alias{bootstrap_averted}
\alias{sensitivity_analysis}
\alias{analyse_dengue}
\alias{run_app}
\alias{export_results}
\alias{download_template}
\title{Dengue surveillance and response scenarios}
\description{Import and validate weekly case counts, identify retrospective outbreak episodes, and calculate proportional counterfactual reductions. Strict mode requires complete calendar years; manuscript mode retains gaps and interrupts episodes. Quantiles use type 1. Bootstrap resamples episodes with replacement. These are not causal estimates.}
\details{Use analyse_dengue for the complete workflow, or detect_outbreaks followed by shorten_by_k, shorten_to_target and bootstrap_averted. Data must have numeric year, week and cases columns in that order. Use run_app to launch the optional Shiny interface. See the README for examples and limitations.}
\examples{
x <- read_dengue(system.file('extdata','example.csv',package='dengue717'))
r <- analyse_dengue(x,n_boot=100)
print(r)
}
