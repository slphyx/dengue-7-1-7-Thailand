# dengue717 0.1.0 (development)
Install the source archive with `install.packages('dengue717_0.1.0.tar.gz', repos=NULL, type='source')`.

```r
library(dengue717)
x <- read_dengue(system.file('extdata','example.csv',package='dengue717'))
r <- analyse_dengue(x)
summary(r)
plot(r)
export_results(r,'results')
# Optional: install.packages('shiny'); run_app()
```
CSV must have year,week,cases in order, 5-50 consecutive years, max 1 MB, no duplicate or missing values. Strict fixed52 default; ISO optional. Manuscript mode permits missing weeks and extra week 53, never imputes. Missing weeks and year boundaries split episodes. Thresholds calculated from all observed years including evaluation years. Case reductions assume constant average cases per outbreak week, not causal effectiveness. Sparse thresholds and few episodes limit inference. Bootstrap intervals use episode resampling and do not account for all uncertainty. Synthetic example only; Thailand data excluded pending redistribution permission. Maintainer identity and GPL-3 license are provisional and must be approved before publication. Shiny interface is experimental.
