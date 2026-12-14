# Retrospective manuscript-inspired analysis; input must be validated first.
wolfram_quantile <- function(x, p) as.numeric(quantile(x, p, type=1, names=FALSE))
detect_core <- function(data, q=0.8, min_weeks=2L) {
  stopifnot(length(q)==1, is.finite(q), q>0, q<1)
  d <- data[order(data$year,data$week),]
  groups <- split(d$cases,d$week)
  d$baseline <- vapply(groups, median, numeric(1))[match(d$week,as.numeric(names(groups)))]
  d$threshold <- vapply(groups,wolfram_quantile,numeric(1),p=q)[match(d$week,as.numeric(names(groups)))]
  d$above <- d$cases > d$threshold
  a <- d[d$above,]
  epi <- data.frame(year=numeric(),start_week=numeric(),end_week=numeric(),duration=integer(),total_cases=numeric(),peak_cases=numeric(),time_to_peak=integer())
  if(nrow(a)) {
    runs <- cumsum(c(TRUE,diff(a$year)!=0 | diff(a$week)!=1))
    for(r in split(a,runs)) if(nrow(r)>=min_weeks) epi <- rbind(epi,data.frame(year=r$year[1],start_week=min(r$week),end_week=max(r$week),duration=nrow(r),total_cases=sum(r$cases),peak_cases=max(r$cases),time_to_peak=which.max(r$cases)-1L))
  }
  list(weekly=d,episodes=epi)
}
counterfactual <- function(epi,k=NULL,target=NULL) {
  stopifnot(xor(is.null(k),is.null(target)),all(epi$duration>=1))
  if(!is.null(k)) stopifnot(length(k)==1,is.finite(k),k>=0,k==floor(k))
  if(!is.null(target)) stopifnot(length(target)==1,is.finite(target),target>=1,target==floor(target))
  epi$cf_duration <- if(!is.null(k)) pmax(1,epi$duration-k) else pmin(epi$duration,target)
  epi$cf_total_cases <- epi$total_cases*epi$cf_duration/epi$duration
  epi$cases_averted <- epi$total_cases-epi$cf_total_cases
  epi$pct_averted <- ifelse(epi$total_cases>0,100*epi$cases_averted/epi$total_cases,NA_real_)
  epi
}
bootstrap_core <- function(cf,n=5000L,seed=21014L) {
  a <- cf$cases_averted; m <- length(a)
  if(!m) return(NULL)
  set.seed(seed)
  totals <- replicate(n,sum(a[sample.int(m,m,replace=TRUE)]))
  c(mean=mean(totals),median=median(totals),lower=wolfram_quantile(totals,.025),upper=wolfram_quantile(totals,.975))
}
