all_years = c(2002,2004:2006)
biocro_all = readRDS('BioCro_standalone_CO2_400ppm.rds')

#this is the result with ephoto's init at 239 but biocro alone for 240
biocro_alone_240 = readRDS('../Github/BioCro-ePhotosynthesis/BioCro_standalone_doy240.rds')
biocro_alone_240 = biocro_alone_240[[1]]

year_to_run = '2006'
result_biocro = biocro_all[[which(all_years==year_to_run)]]

folder_prefix1 = "results_r2_V2V13_sf1_"     #Control has sf = 1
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
    }
  start_day = start_day+run_days
}

time=result_ctl$doy+result_ctl$hour/24

result_biocro = result_biocro[1:length(time),]


##An
linewidth=2
shift_days= 0
axislabelspace = 2
days_to_plot = c(180,210,240)
par(mfrow=c(2,2),mar=c(4,4,3,3),mai=c(1,1,0.5,0.5),cex=1.5)
ylim_max = max(cumsum(result_biocro$canopy_assimilation_rate))+1
plot(time,cumsum(result_ctl$canopy_assimilation_rate),
     type="l",col="black",xlab="",ylab="",ylim=c(0,ylim_max),lwd=linewidth)
lines(time,cumsum(result_biocro$canopy_assimilation_rate),col="blue",lwd=linewidth)
legend(x=140,y=ylim_max, legend=c("BioCro-ePhoto", "BioCro"),
       col=c("black","blue"), lty=1, cex=0.8,bty="n",lwd = linewidth,
       seg.len=0.5, x.intersp = 0.2, y.intersp = 0.3)
title(xlab = "DOY", line = axislabelspace)            # Add x-axis text
title(ylab = "cumulative An (t/ha)", line = axislabelspace)            # Add y-axis text

xlabs = c("HOD 180","HOD 210","HOD 240")
for (i in 1:length(days_to_plot)){
  dayi = days_to_plot[i]
  y1 = result_ctl$canopy_assimilation_rate[result_ctl$doy==dayi]
  y2 = result_biocro$canopy_assimilation_rate[result_biocro$doy==dayi]
  plot(0:23,y1, type="l",col="black",xlab="",ylab="",lwd=linewidth,ylim=c(-0.01,max(y2)+0.01))
  title(xlab = xlabs[i], line = axislabelspace)            # Add x-axis text
  title(ylab = "An (t/ha)", line = axislabelspace)            # Add y-axis text
  lines(0:23,y2,col="blue",lwd=linewidth)
}

# linewidth=3
# axislabelspace=2.5
# dayi = 240
# y1 = result_ctl$canopy_assimilation_rate[result_ctl$doy==dayi]
# y2 = result_biocro$canopy_assimilation_rate[result_biocro$doy==dayi]
# y3 = biocro_alone_240$canopy_assimilation_rate
# plot(0:23,y1, type="l",col="black",xlab="",ylab="",lwd=linewidth,xlim=c(9,15),ylim=c(0.01,0.02),cex.lab = 2,cex.axis=2)
# title(xlab = xlabs[i], line = axislabelspace,cex.lab = 2)            # Add x-axis text
# title(ylab = "An (t/ha)", line = axislabelspace,cex.lab = 2)            # Add y-axis text
# lines(0:23,y2,col="blue",lwd=linewidth)
# lines(0:23,y3,col="red",lwd=linewidth,lty=2)
# legend(x=12,y=0.02, legend=c("BioCro-ePhoto", "BioCro","BioCro(test)"),
#        col=c("black","blue","red"), lty=c(1,1,2), cex=1.2,bty="n",lwd = linewidth,
#        seg.len=1, x.intersp = 0.2, y.intersp = 0.3)
# dev.copy2pdf(file=paste0("figures/An_year",year_to_run,"_TEST_zoom.pdf"),
#              width = 11, height = 8.5 # Width and height in inches
#              # bg = "white"          # Background color
#              # colormodel = "cmyk"    # Color model (cmyk is required for most publications)
# )
# dev.off()
# 
y1 = result_ctl$lai#[result_ctl$doy==dayi]
y2 = result_biocro$lai#[result_biocro$doy==dayi]
y3 = biocro_alone_240$lai
plot(result_ctl$time,y1, type="l",col="black",xlab="",ylab="",lwd=linewidth,cex.lab = 2,cex.axis=2)
title(xlab = "DOY", line = axislabelspace,cex.lab = 2)            # Add x-axis text
title(ylab = "LAI (m2/m2)", line = axislabelspace,cex.lab = 2)            # Add y-axis text
lines(result_biocro$time,y2,col="blue",lwd=linewidth)
legend(x=150,y=8, legend=c("BioCro-ePhoto", "BioCro"),
       col=c("black","blue"), lty=1, cex=1.6,bty="n",lwd = linewidth,
       seg.len=1, x.intersp = 0.2, y.intersp = 0.5)
dev.copy2pdf(file=paste0("figures/lai_year",year_to_run,".pdf"),
             width = 11, height = 8.5 # Width and height in inches
             # bg = "white"          # Background color
             # colormodel = "cmyk"    # Color model (cmyk is required for most publications)
)
dev.off()

dev.copy2pdf(file=paste0("figures/An_year",year_to_run,"_BioCro.pdf"),
             width = 11, height = 8.5 # Width and height in inches
             # bg = "white"          # Background color
             # colormodel = "cmyk"    # Color model (cmyk is required for most publications)
)
dev.off()

##

##biomass 
# Customizing the output
linewidth=2
par(mfrow=c(2,2),mar=c(4,4,3,3),mai=c(1,1,0.5,0.5),cex=1.5) #c(bottom, left, top, right)
plot(time,result_ctl$Leaf,type="l",ylab="",xlab="",lwd=linewidth,
     ylim=c(0,max(result_biocro$Leaf)+0.5))
lines(time,result_biocro$Leaf,col="blue",lwd=linewidth)
legend(x=140,y=3.0,legend=c("BioCro-ePhoto", "BioCro"),
       col=c("black","blue"), lty=1, cex=0.8,bty="n",lwd = linewidth,
       seg.len=0.5, x.intersp = 0.2, y.intersp = 0.3)
title(xlab = "DOY", line = axislabelspace)            # Add x-axis text
title(ylab = "Leaf (t/ha)", line = axislabelspace)            # Add y-axis text

plot(time,result_ctl$Stem,type="l",ylab="",xlab="",lwd=linewidth,
     ylim=c(0,max(result_biocro$Stem)+0.5))
lines(time,result_biocro$Stem,col="blue",lwd=linewidth)
title(xlab = "DOY", line = axislabelspace)            # Add x-axis text
title(ylab = "Stem (t/ha)", line = axislabelspace)            # Add y-axis text

plot(time,result_ctl$Grain,type="l",ylab="",xlab="",lwd=linewidth,
     ylim=c(0,max(result_biocro$Grain)+0.5))
lines(time,result_biocro$Grain,col="blue",lwd=linewidth)
title(xlab = "DOY", line = axislabelspace)            # Add x-axis text
title(ylab = "Seed (t/ha)", line = axislabelspace)            # Add y-axis text

plot(time,result_ctl$Shell,type="l",ylab="",xlab="",lwd=linewidth,
     ylim=c(0,max(result_biocro$Shell)+0.5))
lines(time,result_biocro$Shell,col="blue",lwd=linewidth)
title(xlab = "DOY", line = axislabelspace)            # Add x-axis text
title(ylab = "Shell (t/ha)", line = axislabelspace)            # Add y-axis text
# 
dev.copy2pdf(file=paste0("figures/biomass_year",year_to_run,"_BioCro.pdf"),
             width = 11, height = 8.5 # Width and height in inches
             # bg = "white"          # Background color
             # colormodel = "cmyk"    # Color model (cmyk is required for most publications)
)
dev.off()
#
return()

##gs
linewidth = 2
days_to_plot = c(180,210,240)
par(mfrow=c(2,2),mar=c(4,4,3,3),mai=c(1,1,0.5,0.5),cex=1.2)
y1 = cumsum(result_ctl$canopy_conductance)
y2 = cumsum(result_biocro$canopy_conductance)
plot(time,y1,type="l",ylab="",xlab="",lwd=linewidth,ylim=c(0,max(y2)))
lines(time,y2,col=rgb(0,0,1),lwd=linewidth)
legend(x=145,y=4e5,legend=c("BioCro-ePhoto", "BioCro"),
       col=c("black","blue"), lty=1, cex=0.8,bty="n",lwd = linewidth,
       seg.len=0.5, x.intersp = 0.2, y.intersp = 0.3)
title(xlab = "DOY", line = axislabelspace)            # Add x-axis text
title(ylab = paste0("Cumulative canopy conductance","\n(mmol m-2 s-1)"), line = axislabelspace)            # Add y-axis text
xlabs = c("HOD 180","HOD 210","HOD 240")
for (i in 1:length(days_to_plot)){
  dayi = days_to_plot[i]
  y1 = result_ctl$canopy_conductance[result_ctl$doy==dayi]
  y2 = result_biocro$canopy_conductance[result_biocro$doy==dayi]
  plot(0:23,y1, type="l",col="black",xlab="",ylab="",lwd=linewidth,ylim=c(-0.01,max(y2)+0.01))
  title(xlab = xlabs[i], line = axislabelspace)            # Add x-axis text
  title(ylab = paste0("Canopy conductance","\n(mmol m-2 s-1)"), line = axislabelspace)            # Add y-axis text
  lines(0:23,y2,col="blue",lwd=linewidth)
}

dev.copy2pdf(file=paste0("figures/Gs_year",year_to_run,"_BioCro.pdf"),
             width = 11, height = 8.5 # Width and height in inches
             # bg = "white"          # Background color
             # colormodel = "cmyk"    # Color model (cmyk is required for most publications)
)
dev.off()

##others
par(mfrow=c(2,2),mar=c(3,4,3,3),cex=1.1)

plot(time_ctl,ctl$DVI,type="l",ylab="DVI",xlab="DOY")
lines(time,result_ephoto$DVI,col="blue")

plot(time_ctl,ctl$TTc,type="l",ylab="TTC",xlab="DOY")
lines(time,result_ephoto$TTc,col="blue")

plot(time_ctl,ctl$lai,type="l",ylab="LAI",xlab="DOY",ylim=c(0,10))
lines(time,result_ephoto$lai,col="blue")

plot(time_ctl,ctl$Grain,type="l",ylim=c(0,10),xlim=c(160,288),ylab="POD (t/ha)",xlab="DOY")
lines(time,result_ephoto$Grain,col="blue")
legend(150, 10, legend=c("BioCro-ePhoto", "BioCro"),
       col=c("blue", "black"), lty=1, cex=0.8,bty="n",y.intersp = 0.2)

plot(time_ctl,ctl$LeafWS,type="l",ylab="WS",xlab="DOY")
lines(time,result_ephoto$LeafWS,col="red")

plot(time_ctl,ctl$kLeaf,type="l",ylab="kleaf",xlab="DOY")
lines(time,result_ephoto$kLeaf,col="red")

plot(time_ctl,ctl$kStem,type="l",ylab="kStem",xlab="DOY")
lines(time,result_ephoto$kStem,col="red")

plot(time_ctl,ctl$LeafLitter,type="l",ylab="leaf litter (t/ha)",xlab="DOY")
lines(time,result_ephoto$LeafLitter,col="red")

plot(time_ctl,ctl$sunlit_leaf_temperature_layer_0,type="l",ylab="leaf",xlab="DOY")
lines(time,result_ephoto$sunlit_leaf_temperature_layer_0,col="red")



##scatter plot
y1 = result_ctl$canopy_assimilation_rate
y2 = result_biocro$canopy_assimilation_rate
plot(y1,y2,type='p',ylim=c(-0.01,0.05),xlim=c(-0.01,0.05),
     xlab='ctl An (t/ha/hour)',ylab = 'sen An (t/ha/hour)')
lfit=lm(y2~y1 -1 )
abline(lfit,col='red')
lines(y1,y1,col='blue')

##diurnal changes
doy1 = result_biocro$doy-shift_days
doys_to_plot = c(160,180,210,240)
par(mfrow=c(2,2),cex=1.2,mar=c(4,2,2,2),xpd=TRUE)
for (doy_to_plot in doys_to_plot){
  plot(result_biocro$canopy_assimilation_rate[doy1==doy_to_plot],type="b",col="red",
       xlab=paste0("Hrs of day ",doy_to_plot),ylab="An (t/ha)",
       ylim=range(c(result_ctl$canopy_assimilation_rate,result_biocro$canopy_assimilation_rate)))
  points(result_ctl$canopy_assimilation_rate[result_ctl$doy==doy_to_plot])
  # legend(2, 0.1, legend=c("BioCro-ePhoto", "BioCro"),
  #        col=c("red", "black"), lty=1, cex=0.8)
}

plot(time,result_biocro$canopy_assimilation_rate - result_ctl$canopy_assimilation_rate,xlim=c(180,182))
