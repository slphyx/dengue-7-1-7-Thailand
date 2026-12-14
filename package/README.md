## R Package: dengue717

The `dengue717` R package provides a reusable implementation of the analytical framework described in our manuscript:

*How much could faster outbreak response reduce dengue burden? A 7-1-7–inspired analysis using national surveillance data from Thailand.*

The package supports surveillance data validation, outbreak detection, counterfactual response scenarios, bootstrap uncertainty estimation, and an offline interactive Shiny application.

### Installation

```r
install.packages("remotes")

remotes::install_github(
  "slphyx/dengue-7-1-7-Thailand",
  subdir = "package"
)
```

### Getting started

```r
library(dengue717)

help(package = "dengue717")
```

### Launch the offline application

```r
install.packages("shiny")

dengue717::run_app()
```

### Development status

Version 0.1.0 is an initial development release. The package estimates potential reductions in reported dengue burden under hypothetical outbreak-shortening scenarios. It does not establish the causal effectiveness of implementing the 7-1-7 framework.

The graphical interface is currently experimental.
