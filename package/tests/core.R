library(dengue717)
x <- expand.grid(week=1:52,year=2016:2020)[c('year','week')]; x$cases <- 10; x$cases[x$year==2020 & x$week %in% c(1,2,4,51,52)] <- 100
r <- analyse_dengue(x,n_boot=100); stopifnot(nrow(r$outbreaks)==2,sum(r$outbreaks$total_cases)==400,nrow(r$totals)==5)
stopifnot(nrow(detect_outbreaks(x,.9)$episodes)==0,nrow(analyse_dengue(x,threshold=.9,n_boot=10)$totals)==0)
stopifnot(inherits(try(validate_dengue(x[-1,]),silent=TRUE),'try-error'),length(validate_dengue(x[-1,],'manuscript')$missing)==1)
set.seed(10); old <- .Random.seed; bootstrap_averted(r$outbreaks,n_boot=10); stopifnot(identical(old,.Random.seed))
