library(ggplot2)
library(gridExtra)
source("plot_functions_compareOBS.R")
all_years = c(2002,2004:2006)
biocro_all = readRDS('BioCro_standalone_CO2_372ppm.rds')
ExpBiomass <- list()
ExpBiomass.std <- list()

plist = list()
for (i in 1:length(all_years)){
  year = all_years[i]
  res = biocro_all[[i]]
  ExpBiomass <- read.csv(file=paste0('./biomasses_with_seed/',year,'_ambient_biomass.csv'))
  colnames(ExpBiomass)<-c("DOY","Leaf","Stem","Pod0","Seed")
  Shell = ExpBiomass$Pod0 - ExpBiomass$Seed
#  Pod[which.max(Pod):length(Pod)] = max(Pod) #make Pod not decline
  ExpBiomass$Shell = Shell


  ExpBiomass.std <- read.csv(file=paste0('./biomasses_with_seed/',year,'_ambient_biomass_std.csv'))
  colnames(ExpBiomass.std)<-c("DOY","Leaf","Stem","Pod0","Seed")
  ExpBiomass.std$Shell = sqrt((ExpBiomass.std$Pod0)^2 + (ExpBiomass.std$Seed)^2)
  plist[[i]] = plot_all_tissues(res, year, ExpBiomass, ExpBiomass.std)

}

pdf_name = paste0("figures/FigS1.pdf")
pdf(pdf_name,height = 8, width=8,bg='transparent')
grid.arrange(grobs = plist,nrow=2,ncol=2)
dev.off()
