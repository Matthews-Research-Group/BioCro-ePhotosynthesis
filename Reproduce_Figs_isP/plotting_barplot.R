library(ggplot2)
get_yield_data<-function(year_to_run){
  folder_prefix1 = "results_r2_V2V13_sf1_"     #Control
  folder_prefix2 = "results_r2_V2V13_sf2_"  #Sensitivity
  if(year_to_run<=2006){
    dates <- data.frame("year" = 2001:2006,"sow" = c(143,152,147,149,148,148),
                        "harvest" = c(291, 288, 289, 289, 270, 270))
    sowdate <- dates$sow[which(dates$year == year_to_run)] #
    harvestdate <- dates$harvest[which(dates$year == year_to_run)] #
  }else{
    sowdate     =   158
    harvestdate =   275
  }
  run_days = harvestdate - sowdate
  run_hours = run_days * 24
  result_ctl = c()
  result_sen = c()
  start_day = sowdate #starting day of year, minimal from the sowdate! 
  for (i in 1:1){
    end_day   = start_day+run_days-1
    print(c(start_day,end_day))
    enddate = sowdate+run_days-1
      for (dayi in sowdate:enddate){
        #first result
        fn = paste0(folder_prefix1,year_to_run,"/results_ephoto_doy",dayi,".rds")
        result = readRDS(fn)
        #remove the last record since it's the extra hour saved
        if(dayi<enddate)      result = result[1:24,]
        result_ctl = rbind(result_ctl,result)
        #second result
        fn = paste0(folder_prefix2,year_to_run,"/results_ephoto_doy",dayi,".rds")
        result = readRDS(fn)
        #remove the last record since it's the extra hour saved
        if(dayi<enddate)      result = result[1:24,]
        result_sen = rbind(result_sen,result)
      }
    start_day = start_day+run_days
  }
  
  time=result_ctl$doy+result_ctl$hour/24
  result_sen = result_sen[1:length(time),]
  
  seed_sen = tail(result_sen$Grain,1)
  seed_ctl = tail(result_ctl$Grain,1)
  df_output = data.frame(year = year_to_run, seed_sen,seed_ctl)
  return(df_output)
}

year_all = c('2002','2004','2005','2006')
df2plot = c()
for (i in 1:length(year_all)){
  year_to_run = year_all[i]
  seed_i = get_yield_data(year_to_run)
  df2plot = rbind(df2plot,seed_i)
}

#plot 
ylabel_name = "Seed yield (t/ha)"
df2 <- reshape2::melt(df2plot, id.vars='year')
df2$variable <- factor(df2$variable, levels = c('seed_ctl','seed_sen'))

p<-ggplot(df2, aes(x=year, y=value, fill=variable)) +
  geom_col(colour="black",width=0.8,
           position=position_dodge(0.8))+
  # scale_x_continuous(breaks=cwrf_year)+
  # scale_y_continuous(labels=scales::comma)+
  scale_fill_manual(name = "",values = c("black", "red"),labels=c('Wildtype','PGK-PRK'))+
  # scale_fill_discrete(name = "",labels=c('Wildtype','PGK-PRK'))+
  labs(x="Year", y = ylabel_name)+
  theme_bw() +
  theme(text = element_text(size=20))
p
