library(urca)
library(ARDL)
library(vars)
library(ggplot2)
library(tseries)
library(ARDL)
library(dynlm)
library(lmtest)
library(sandwich)
library(strucchange)
data('denmark')
head(denmark)
# Transformer en série temporelle
denmark_ts <- ts(denmark[,], start = c(1974, 1), frequency = 4)

# Vérifier
head(denmark_ts)

train_ts <- window(denmark_ts, start = c(1974,1), end = c(1985,4))
full_test <- window(full_data, start = c(1985,3), end = c(1987,3))
test_df <- as.data.frame(full_test)
#VIsualisation 
#tracer des series
par(mfrow = c(2,2))
plot(denmark_ts[,"LRM"], main="LRM", ylab="", xlab="")
plot(denmark_ts[,"LRY"], main="LRY", ylab="", xlab="")
plot(denmark_ts[,"IBO"], main="IBO", ylab="", xlab="")
plot(denmark_ts[,"IDE"], main="IDE", ylab="", xlab="")


#tests de stastionnarité
#ADF
library(tseries)
adf.test(denmark_ts[,"LRM"])
adf.test(denmark_ts[,"LRY"])
adf.test(denmark_ts[,"IBO"])
adf.test(denmark_ts[,"IDE"])
#kpss plus robuste
kpss.test(denmark_ts[,"LRM"])
kpss.test(denmark_ts[,"LRY"])
kpss.test(denmark_ts[,"IBO"])
kpss.test(denmark_ts[,"IDE"])
kpss.test(denmark_ts[,"IDE"])

#ordre d'intégration
library(forecast)
ndiffs(denmark_ts[,"LRM"])
ndiffs(denmark_ts[,"LRY"])
ndiffs(denmark_ts[,"IBO"])
ndiffs(denmark_ts[,"IDE"])

#choix du model ardl 
# Sélection automatique
auto_ardl(LRM ~ LRY + IBO + IDE, data = train_ts,max_order = 5 )



#estimation du model 
model_ardl<- ardl(LRM ~ LRY + IBO + IDE, data = denmark,order=c(3,0,3,3))
summary(model_ardl)

#test de cointégrationau borne 
bounds_f_test(model_ardl,case = 2)
bounds_f_test(model_ardl,case= 3)
#il a cointegration 

#model a corection d'erreur 
model_ecm<- recm(model_ardl,case = 3)
summary(model_ecm)
#coeficients a long term 
multipliers(model_ardl)


#validation du model 
#autocorrelation 
bgtest(model_ardl)
#hétéroscédasticité 
bptest(model_ardl)
#normanité 
jarque.bera.test(residuals(model_ardl))

#qualiter du model 
summary(model_ardl)

