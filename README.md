# Dengue 7-1-7 Analysis — Thailand

This repository contains the Mathematica notebook, supporting data, figures, and R software associated with our manuscript:

**How much could faster outbreak response reduce dengue burden? A 7-1-7–inspired analysis using national surveillance data from Thailand.**

The analytical framework estimates potential reductions in reported dengue burden under hypothetical scenarios of faster outbreak response and shorter outbreak duration.

![Outbreak episodes](figures/fig1.png)

## Overview

This repository provides three ways to use the analytical framework:

- **Wolfram Mathematica notebook** — reproduce the original manuscript analysis.
- **`dengue717` R package** — apply the analytical methodology to other dengue surveillance datasets using R commands.
- **Dengue 7-1-7 Explorer** — an interactive Shiny application for researchers and public health practitioners without programming experience.

## Repository contents

| Directory | Description |
|---|---|
| `notebooks/` | Original Mathematica analysis notebook |
| `figures/` | Saved manuscript figures |
| `package/` | Source code of the `dengue717` R package |
| `package/R/` | Core analytical functions |
| `package/man/` | R function documentation |
| `package/inst/shiny/` | Interactive Shiny application |
| `package/tests/` | Automated software tests |

## 1. Reproducing the original Mathematica analysis

The original analytical workflow is provided in:

`notebooks/dengue_7-1-7_analysis.nb`

### Requirements

- Wolfram Mathematica >= 14 (tested).
- Recommended memory: 8 GB for bootstrap analysis.

To reproduce the original analysis, open the notebook in Mathematica and execute the cells in order.

## 2. R package: dengue717

**Current version: 0.1.0 (development release)**

The `dengue717` R package provides a reusable implementation of the analytical framework developed in the manuscript. It allows researchers to investigate potential reductions in dengue burden using their own weekly surveillance data.

### Main features

- Surveillance data import and validation.
- Data completeness and quality assessment.
- Historical weekly baseline estimation.
- Percentile-based outbreak threshold calculation.
- Automatic outbreak episode detection.
- Counterfactual outbreak-duration reduction scenarios.
- Estimation of potentially averted dengue cases.
- Bootstrap uncertainty estimation.
- Threshold sensitivity analysis.
- Visualization and export of analytical results.
- Interactive offline Shiny application.

### Installation

The development version can be installed directly from this GitHub repository using R:

```r
install.packages("remotes")

remotes::install_github(
  "slphyx/dengue-7-1-7-Thailand",
  subdir = "package"
)
```

Load the package:

```r
library(dengue717)
```

Check the installed version:

```r
packageVersion("dengue717")
```

View package documentation:

```r
help(package = "dengue717")
```

### Example usage

Import weekly dengue surveillance data:

```r
dengue <- read_dengue("my_dengue_data.csv")
```

Perform the complete analysis:

```r
results <- analyse_dengue(
  data = dengue,
  threshold = 0.80,
  min_weeks = 2
)
```

Display and visualize the results:

```r
print(results)

summary(results)

plot(results)
```

Access individual analytical outputs:

```r
results$outbreaks
results$counterfactual
results$bootstrap
results$sensitivity
```

Export analytical results:

```r
export_results(
  results,
  directory = "dengue_results"
)
```

### Available R functions

| Function | Description |
|---|---|
| `read_dengue()` | Import weekly surveillance data |
| `validate_dengue()` | Validate input data |
| `data_quality()` | Assess surveillance data completeness |
| `weekly_baseline()` | Calculate historical weekly baselines |
| `weekly_threshold()` | Calculate percentile-based thresholds |
| `detect_outbreaks()` | Identify outbreak episodes |
| `shorten_by_k()` | Simulate fixed reductions in outbreak duration |
| `shorten_to_target()` | Simulate a target outbreak duration |
| `bootstrap_averted()` | Estimate bootstrap uncertainty |
| `sensitivity_analysis()` | Evaluate alternative outbreak thresholds |
| `analyse_dengue()` | Perform the complete analytical workflow |
| `export_results()` | Export analytical results |
| `download_template()` | Generate a CSV input template |
| `run_app()` | Launch the local Shiny application |

## 3. Dengue 7-1-7 Explorer: Shiny application

Dengue 7-1-7 Explorer is an interactive graphical interface built on the `dengue717` R package.

The application is designed to enable users to upload their own dengue surveillance data, identify outbreaks, explore hypothetical response scenarios, visualize results, and export analytical outputs without writing R code.

### Offline application

Install the R package as described above, followed by Shiny:

```r
install.packages("shiny")
```

Launch the application:

```r
library(dengue717)

run_app()
```

The application runs locally and opens in the user's web browser. Once R and the required packages have been installed, an internet connection is not required for local analysis.

This option is particularly suitable for researchers and public health institutions working with sensitive surveillance data.

### Online application

A publicly accessible online version of Dengue 7-1-7 Explorer is planned.

The online application will allow users to perform analyses directly through a web browser without installing R or additional software.

Both the online and offline applications will use the same core analytical functions provided by the `dengue717` R package.

## 4. Input data requirements

The R package and Shiny application use weekly reported dengue case counts provided in CSV format.

The standardized CSV file must contain three columns:

| Column | Description |
|---|---|
| `year` | Surveillance year in the Gregorian calendar |
| `week` | Surveillance week number |
| `cases` | Number of reported dengue cases during the week |

Example input:

```csv
year,week,cases
2020,1,125
2020,2,148
2020,3,172
2020,4,156
2020,5,189
```

The values above are illustrative.

### Data restrictions

- CSV file format.
- Weekly reported dengue case counts.
- A minimum of five consecutive surveillance years.
- Ten or more years of comparable surveillance data are recommended.
- A maximum of 50 surveillance years.
- One geographical area per dataset.
- Non-negative integer case counts.
- No duplicate year–week combinations.
- No missing case counts.
- Maximum input file size of 1 MB.

The five-year minimum is a provisional software requirement rather than a scientifically established minimum sample size.

Two validation modes are provided:

- **Strict mode:** requires complete surveillance years and a consistent reporting calendar.
- **Manuscript-compatible mode:** permits missing surveillance weeks with explicit warnings to support reproduction of the original analytical approach.

Missing observations are not automatically imputed. In manuscript-compatible mode, missing weeks interrupt the detection of consecutive outbreak weeks.

## 5. Reproducibility

The original Mathematica notebook serves as the reference implementation of the analytical methodology.

The R implementation is intended to reproduce the deterministic analytical results while extending the framework to surveillance datasets from other geographical areas.

The original Thailand surveillance data can be analysed using:

```r
raw <- read.csv("59-67.csv")

dengue <- raw[, c("year", "week", "cases")]

results <- analyse_dengue(
  data = dengue,
  validation_mode = "manuscript"
)

summary(results)
```

Bootstrap estimates may differ slightly between Mathematica and R because of differences in random-number generation.

## 6. Scientific interpretation and limitations

The analytical framework is inspired by the 7-1-7 approach to outbreak detection, notification, and response.

It is important to recognize that:

- The analysis is retrospective and is not a prospective outbreak forecasting or early warning system.
- Estimated reductions in dengue cases represent hypothetical counterfactual scenarios.
- The estimates do not establish the causal effectiveness of implementing the 7-1-7 framework.
- Weekly surveillance data alone cannot determine whether individual 7-1-7 timeliness targets were achieved.
- The results depend on surveillance completeness, outbreak definitions, threshold selection, and assumptions regarding outbreak-duration reduction.
- The counterfactual model assumes a proportional relationship between outbreak duration and reported outbreak-associated cases.
- Missing surveillance weeks may affect outbreak identification and estimated outbreak duration.
- The original methodology identifies outbreak episodes separately within each surveillance year.

Users should interpret the results in the context of their local epidemiology, surveillance practices, and public health response capacity.

## 7. Development status

The `dengue717` package is currently under active development.

| Component | Status |
|---|---|
| Original Mathematica analysis | Available |
| Core R analytical engine | Implemented |
| CSV data validation | Implemented |
| Outbreak detection | Implemented |
| Counterfactual analysis | Implemented |
| Bootstrap uncertainty analysis | Implemented |
| Threshold sensitivity analysis | Implemented |
| Offline Shiny application | Experimental |
| Online Shiny application | Planned |
| CRAN distribution | Planned |

Additional scientific validation, software testing, documentation, and interface improvements are ongoing.

## 8. Citation

If you use this repository, R package, or Shiny application in your research, please cite the associated manuscript:

*How much could faster outbreak response reduce dengue burden? A 7-1-7–inspired analysis using national surveillance data from Thailand.*

Full bibliographic details and a permanent software identifier will be provided when available.

## 9. Feedback and contributions

Bug reports, suggestions, and contributions are welcome.

Please use the [GitHub Issues](https://github.com/slphyx/dengue-7-1-7-Thailand/issues) section to report software problems or suggest improvements.

## Contact

For questions regarding the manuscript, analytical methodology, R package, or Shiny application, please contact:

**Sompob Saralamba**

Email: [sompob@tropmedres.ac](mailto:sompob@tropmedres.ac)