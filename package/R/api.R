validate_dengue <- function(data, mode=c('strict','manuscript'), calendar=c('fixed52','ISO')) {
  mode <- match.arg(mode); calendar <- match.arg(calendar)
  if (!is.data.frame(data) || !identical(names(data),c('year','week','cases'))) stop('Required columns in order: year,week,cases')
  if (!nrow(data) || nrow(data)>2650) stop('Expected 1 to 2650 rows')
  if (!all(vapply(data,is.numeric,logical(1))) || any(!is.finite(as.matrix(data))) || any(as.matrix(data)!=floor(as.matrix(data)))) stop('All values must be finite integers')
  if (any(data$cases<0 | data$cases>2^53-1) || sum(data$cases)>2^53-1 || any(data$week<1 | data$week>53) || any(data$year<1900 | data$year>as.integer(format(Sys.Date(),'%Y')))) stop('Invalid case count, week or Gregorian year')
  if (anyDuplicated(data[c('year','week')])) stop('Duplicate year-week records')
  years <- seq(min(data$year),max(data$year)); if(length(years)<5 || length(years)>50 || !all(years %in% data$year)) stop('Require 5 to 50 consecutive observed years')
  key <- function(y,w) sprintf('%04d-W%02d',as.integer(y),as.integer(w))
  expected <- unlist(lapply(years,function(y) key(y,seq_len(if(calendar=='ISO') as.integer(format(as.Date(sprintf('%d-12-28',y)),'%V')) else 52L))))
  observed <- key(data$year,data$week); missing <- setdiff(expected,observed); extra <- setdiff(observed,expected)
  if(mode=='strict' && (length(missing)||length(extra))) stop(paste('Calendar mismatch:',paste(c(missing,extra),collapse=', ')))
  warnings <- c(if(length(missing)) paste('Missing weeks interrupt episodes:',paste(missing,collapse=', ')),if(length(extra)) paste('Nonstandard weeks retained:',paste(extra,collapse=', ')),if(length(years)<10) 'Fewer than ten years; thresholds have limited resolution.',if(any(data$week==53)) 'Week 53 has a potentially sparse reference sample.',if(all(data$cases==0)) 'All case counts are zero.')
  list(data=data[order(data$year,data$week),,drop=FALSE],missing=missing,extra=extra,warnings=warnings,mode=mode,calendar=calendar)
}
read_dengue <- function(path, mode='strict', calendar='fixed52') {
  if(length(path)!=1 || !grepl('\\.csv$',path,ignore.case=TRUE) || !file.exists(path) || file.info(path)$size>1e6) stop('Provide a CSV file up to 1 MB')
  lines <- readLines(path,warn=FALSE,encoding='UTF-8'); if(!length(lines)||any(!validUTF8(lines))||any(!nzchar(trimws(lines)))) stop('Require nonempty UTF-8 CSV without blank lines')
  lines[1] <- sub('^\ufeff','',lines[1]); x <- read.csv(text=paste(lines,collapse='\n'),colClasses='character',check.names=FALSE,fill=FALSE,row.names=NULL,comment.char='')
  for(nm in names(x)) { v <- trimws(x[[nm]]); if(anyNA(v)||any(!grepl('^[0-9]+$',v))) stop('CSV values must be nonnegative integers'); x[[nm]] <- as.numeric(v) }
  v <- validate_dengue(x,mode,calendar); if(length(v$warnings)) warning(paste(v$warnings,collapse='\n'),call.=FALSE); v$data
}
data_quality <- function(data,mode='strict',calendar='fixed52') validate_dengue(data,mode,calendar)
weekly_baseline <- function(data,mode='strict',calendar='fixed52') weekly_threshold(data,mode=mode,calendar=calendar)[c('week','baseline','n')]
weekly_threshold <- function(data,threshold=.8,mode='strict',calendar='fixed52') {
 d <- validate_dengue(data,mode,calendar)$data; stopifnot(length(threshold)==1,is.finite(threshold),threshold>0,threshold<1); g <- split(d$cases,d$week); data.frame(week=as.integer(names(g)),baseline=vapply(g,median,numeric(1)),threshold=vapply(g,wolfram_quantile,numeric(1),p=threshold),n=lengths(g),row.names=NULL)
}
detect_outbreaks <- function(data,threshold=.8,min_weeks=2L,mode='strict',calendar='fixed52') {
 stopifnot(length(min_weeks)==1,is.finite(min_weeks),min_weeks>=2,min_weeks==floor(min_weeks)); v <- validate_dengue(data,mode,calendar); r <- detect_core(v$data,threshold,min_weeks); r$validation <- v; r
}
get_epi <- function(x) { if(is.list(x)&&!is.data.frame(x)) x <- x$episodes; stopifnot(is.data.frame(x),all(c('duration','total_cases') %in% names(x)),all(is.finite(x$duration)&x$duration>=1&x$duration==floor(x$duration)),all(is.finite(x$total_cases)&x$total_cases>=0)); x }
shorten_by_k <- function(outbreaks,k=1:4) { e <- get_epi(outbreaks); do.call(rbind,lapply(k,function(i) { z <- counterfactual(e,k=i); z$scenario <- rep(paste0('shorten_',i),nrow(z)); z })) }
shorten_to_target <- function(outbreaks,target=NULL,target_quantile=.25) { e <- get_epi(outbreaks); if(!nrow(e)) return(shorten_by_k(e,0)); if(is.null(target)) target <- wolfram_quantile(e$duration,target_quantile); z <- counterfactual(e,target=target); z$scenario <- rep(paste0('target_',target),nrow(z)); z }
bootstrap_averted <- function(outbreaks,k=2,target=NULL,n_boot=5000L,seed=21014L) {
 stopifnot(length(n_boot)==1,is.finite(n_boot),n_boot>=1,n_boot<=100000,n_boot==floor(n_boot)); e <- get_epi(outbreaks); if(!nrow(e)) return(NULL)
 had <- exists('.Random.seed',envir=.GlobalEnv,inherits=FALSE); if(had) old <- get('.Random.seed',envir=.GlobalEnv); on.exit(if(had) assign('.Random.seed',old,envir=.GlobalEnv) else if(exists('.Random.seed',envir=.GlobalEnv,inherits=FALSE)) rm('.Random.seed',envir=.GlobalEnv))
 bootstrap_core(if(is.null(target)) counterfactual(e,k=k) else counterfactual(e,target=target),n_boot,seed)
}
sensitivity_analysis <- function(data,thresholds=c(.7,.75,.8,.85,.9),min_weeks=2L,mode='strict',calendar='fixed52') do.call(rbind,lapply(thresholds,function(q) { e <- detect_outbreaks(data,q,min_weeks,mode,calendar)$episodes; data.frame(threshold=q,outbreaks=nrow(e),cases=sum(e$total_cases)) }))
analyse_dengue <- function(data,threshold=.8,min_weeks=2L,shorten_by=1:4,target_quantile=.25,n_boot=5000L,seed=21014L,validation_mode='strict',calendar='fixed52') {
 if(is.character(data)) data <- read_dengue(data,validation_mode,calendar); r <- detect_outbreaks(data,threshold,min_weeks,validation_mode,calendar); e <- r$episodes; cf <- rbind(shorten_by_k(e,shorten_by),shorten_to_target(e,target_quantile=target_quantile)); totals <- if(nrow(cf)) stats::aggregate(cf$cases_averted,list(scenario=cf$scenario),sum) else data.frame(scenario=character(),x=numeric()); names(totals)[2] <- 'cases_averted'; totals$pct_outbreak <- if(sum(e$total_cases)>0) 100*totals$cases_averted/sum(e$total_cases) else rep(NA_real_,nrow(totals)); totals$pct_all <- if(sum(data$cases)>0) 100*totals$cases_averted/sum(data$cases) else rep(NA_real_,nrow(totals)); b <- lapply(shorten_by,function(k) bootstrap_averted(e,k,n_boot=n_boot,seed=seed)); names(b) <- paste0('shorten_',shorten_by); if(nrow(e)) b[['target']] <- bootstrap_averted(e,target=wolfram_quantile(e$duration,target_quantile),n_boot=n_boot,seed=seed)
 structure(list(data=r$validation$data,validation=r$validation,weekly=r$weekly,outbreaks=e,counterfactual=cf,totals=totals,bootstrap=b,sensitivity=sensitivity_analysis(data,min_weeks=min_weeks,mode=validation_mode,calendar=calendar),settings=list(threshold=threshold,min_weeks=min_weeks,shorten_by=shorten_by,target_quantile=target_quantile,n_boot=n_boot,seed=seed,validation_mode=validation_mode,calendar=calendar)),class='dengue717_result')
}
print.dengue717_result <- function(x,...) { cat('Retrospective dengue response scenarios\nOutbreaks:',nrow(x$outbreaks),'\n'); print(x$totals); if(length(x$validation$warnings)) cat(paste(x$validation$warnings,collapse='\n'),'\n'); invisible(x) }
summary.dengue717_result <- function(object,...) list(outbreaks=object$outbreaks,scenarios=object$totals,bootstrap=object$bootstrap,sensitivity=object$sensitivity,warnings=object$validation$warnings,settings=object$settings)
plot.dengue717_result <- function(x,...) { w <- x$weekly; t <- w$year*53+w$week; graphics::plot(t,w$cases,type='p',xlab='Surveillance index',ylab='Weekly reported cases',...); graphics::points(t,w$threshold,col='orange',pch=3); invisible(x) }
export_results <- function(results,directory) { dir.create(directory,recursive=TRUE,showWarnings=FALSE); for(n in c('weekly','outbreaks','counterfactual','totals','sensitivity')) write.csv(results[[n]],file.path(directory,paste0(n,'.csv')),row.names=FALSE); saveRDS(results,file.path(directory,'results.rds')); invisible(directory) }
download_template <- function(path) { write.csv(data.frame(year=integer(),week=integer(),cases=integer()),path,row.names=FALSE); invisible(path) }
run_app <- function() { if(!requireNamespace('shiny',quietly=TRUE)) stop('Install shiny first: install.packages("shiny")'); shiny::runApp(system.file('shiny',package='dengue717'),host='127.0.0.1',launch.browser=TRUE) }
