#Memanggil Library Yang Digunakan
library(car)
library(lmtest)
library(zoo)
library(spgwr)
library(MASS)
library(coda)
library(LearnBayes)
library(ggplot2)
library(writexl)
# options(max.print = 1e9)

#Menginput Data
data<-read.table(file.choose(),header=T)
data
KabKot = data[,1]
Y = data$Y
X1 = data$X1
X2 = data$X2
X3 = data$X3
X4 = data$X4
X5 = data$X5
X6 = data$X6
X7 = data$X7
X8 = data$X8
X = cbind(1,X1,X2,X3,X4,X5,X6,X7,X8)
latitude = data$Latitude
longitude = data$Longitude
n = nrow(X)
p = ncol(X)

#Statistika Deskriptif
data_stat <- data.frame(Y, X1, X2, X3, X4, X5, X6, X7, X8)
statistika_deskriptif <- cbind(
  Mean = apply(data_stat, 2, mean),
  Minimum = apply(data_stat, 2, min),
  Maximum = apply(data_stat, 2, max),
  SD = apply(data_stat, 2, sd)
)
statistika_deskriptif

#Pemeriksaan Multikolinieritas dan Heterogenitas
reg.ols=lm(Y~X1+X2+X3+X4+X5+X6+X7+X8)
summary(reg.ols)
vif(reg.ols)
res_mut=abs(reg.ols$residuals)
glejser=lm(res_mut~X1+X2+X3+X4+X5+X6+X7+X8)
summary(glejser)

#Menghitung Jarak Euclidean
koordinat<-cbind(data$Latitude,data$Longitude)
jarak_euclid<-as.matrix(dist(koordinat,method="euclidean"))
round(jarak_euclid,4)

#Mencari Bandwidth Optimum
bw_opt <- numeric(n)
CV_opt <- numeric(n)
for(k in 1:n){
  lk <- k
  jarak_urut <- sort(jarak_euclid[lk, ])
  bw_coba <- seq(from=jarak_urut[n]/3, to=jarak_urut[n], length=100)
  CV <- numeric(length(bw_coba))
  for(i in 1:length(bw_coba)){
    W_coba <- numeric(n)
    for(j in 1:n){
      W_coba[j] <- exp(-1/2*(jarak_euclid[lk,j]/bw_coba[i])^2)
    }
    W_coba_matriks <- diag(W_coba)
    W_coba_matriks[lk,lk] <- 0
    beta <- solve(t(X)%*%W_coba_matriks%*%X)%*%(t(X)%*%W_coba_matriks%*%Y)
    y_prediksi <- t(beta)%*%X[lk, ]
    CV[i] <- (Y[lk]-y_prediksi)^2
  }
  plot(bw_coba, CV, main=paste("Penentuan Bandwidth Optimum pada", KabKot[k]),xlab="Bandwidth",ylab="CV", type="l")
  indeks <- which.min(CV)
  bw_opt[k] <- bw_coba[indeks]
  CV_opt[k] <- CV[indeks]
}
bandwidth_optimum <- data.frame(Lokasi=KabKot, Bandwidth = round(bw_opt,4), CV = round(CV_opt,4))
bandwidth_optimum

#Matriks Pembobot Adaptive Gaussian
W <- matrix(0, nrow(data), nrow(data))
for(i in 1:n){
  for(j in 1:n){
    if(i==j){
      W[i,j]=1
    }
    else{
      W[i,j]=exp(-1/2*(jarak_euclid[i,j]/bw_opt[i])^2)
    }
  }
}
round(W,4)

#Pengujian Heterogenitas Spasial
e <- reg.ols$residuals
sigma2 <- sum(e^2)/(n-p)
h <- (e^2/sigma2)-1
BP <- (0.5*t(h)%*%X%*%solve(t(X)%*%X)%*%t(X)%*%h)+((1/sum(diag(W)))*((t(e)%*%W%*% e)/sigma2)^2)
chi_tabel <- qchisq(0.95,p)
pvalue <- 1 - pchisq(BP, p)
if (pvalue<0.05){
  keputusan = "H0 ditolak"
} else{
  keputusan = "H0 gagal ditolak"
}
heterogenitas_spasial <- data.frame(
  BP = round(BP,4),
  chi_tabel = round(chi_tabel,4),
  pvalue = round(pvalue,4),
  Keputusan = keputusan
)
heterogenitas_spasial
  
#Estimasi Parameter GWR
beta_GWR <- matrix(0, nrow=p, ncol=n)
for(i in 1:n){
  W_i <- diag(W[i, ])
  beta_GWR[, i] <- solve(t(X)%*%W_i%*%X)%*%(t(X)%*%W_i%*%Y)
}
beta_GWR
GWR_pred <- matrix(0, nrow=n, ncol=1)
for(i in 1:n){
  GWR_pred[i] <- beta_GWR[, i] %*% X[i, ]
}

#Uji Kesesuaian Model GWR
I <- diag(1,n,n)
H <- X%*%solve(t(X)%*%X)%*%t(X)
L <- matrix(0, n, n)
for(i in 1:n){
  W_i <- diag(W[i, ])
  L[i, ] <- t(X[i, ])%*%solve(t(X)%*%W_i%*%X)%*%(t(X)%*%W_i)
}
JKE_OLS <- t(Y)%*%(I-H)%*%Y
JKE_GWR <- t(Y)%*%t(I-L)%*%(I-L)%*%Y
tau_matrix <- (I-H)-t(I-L)%*%(I-L)
tau1 <- sum(diag(tau_matrix))
tau2 <- sum(diag(tau_matrix%*%tau_matrix))
tau <- tau1^2/tau2
delta_matrix <- t(I-L)%*%(I-L)
df1_GWR <- sum(diag(delta_matrix))
df2_GWR <- sum(diag(delta_matrix%*%delta_matrix))
df_GWR <- df1_GWR^2/df2_GWR
F_bintang <- ((JKE_OLS-JKE_GWR)/tau1)/(JKE_GWR/df1_GWR)
pvalue_kesesuaian <- 1-pf(F_bintang,tau,df_GWR)
if (pvalue_kesesuaian<0.05){
  keputusan_kesesuaian = "H0 ditolak"
} else{
  keputusan_kesesuaian = "H0 gagal ditolak"
}
kesesuaian_model <- data.frame(
  F_bintang = round(F_bintang,4),
  F_tabel = round(qf(0.95,tau,df_GWR),4),
  pvalue = round(pvalue_kesesuaian,4),
  keputusan = keputusan_kesesuaian
)
kesesuaian_model

#Uji Simultan Model GWR
beta_GWR_X0 <- matrix(0, nrow=1, ncol=n)
X0 <- matrix(1, nrow=n, ncol=1)
for(i in 1:n){
  W_i <- diag(W[i, ])
  beta_GWR_X0[, i] <- solve(t(X0)%*%W_i%*%X0)%*%(t(X0)%*%W_i%*%Y)
}
GWR_pred_X0 <- matrix(0, nrow=n, ncol=1)
for(i in 1:n){
  GWR_pred_X0[i] <- beta_GWR_X0[, i] %*% X0[i, ]
}
L_X0 <- matrix(0, n, n)
for(i in 1:n){
  W_i <- diag(W[i, ])
  L_X0[i, ] <- t(X0[i, ])%*%solve(t(X0)%*%W_i%*%X0)%*%(t(X0)%*%W_i)
}
JKE_X0 <- sum((GWR_pred_X0-Y)^2)
delta_matrix2 <- t(I-L_X0)%*%(I-L_X0)
df1_X0 <- sum(diag(delta_matrix2))
df2_X0 <- sum(diag(delta_matrix2%*%delta_matrix2))
df_X0 <- df1_X0^2/df2_X0
Uji_Simultan <- (JKE_X0/df_X0)/(JKE_GWR/df_GWR)
pvalue_simultan <- 1-pf(Uji_Simultan,length(Y)-1,df_GWR)
if (pvalue_simultan<0.05){
  keputusan_simultan = "H0 ditolak"
} else{
  keputusan_simultan = "H0 gagal ditolak"
}
simultan_model <- data.frame(
  F2 = round(Uji_Simultan,4),
  F_tabel = round(qf(0.95,length(Y)-1,df_GWR),4),
  pvalue = round(pvalue_simultan,4),
  keputusan = keputusan_simultan
)
simultan_model

#Uji Parsial Model GWR
sigma_GWR <- sqrt((t(Y)%*%t(I-L)%*%(I-L)%*%Y)/sum(diag(t(I-L)%*%(I-L))))
b2<-matrix(0,n,p)
SE_beta_GWR <- matrix(0,n,p)
for(i in 1:n){
  W_i <- diag(W[i, ])
  C_i <- solve(t(X)%*%W_i%*%X)%*%t(X)%*%W_i
  Ci_Ci_T <- C_i%*%t(C_i)
  for(k in 1:p){
    SE_beta_GWR[i, k] <- sigma_GWR*sqrt(Ci_Ci_T[k,k])
    b2[i,k] <- beta_GWR[k,i]/(SE_beta_GWR[i, k])
  }
}
pvalue_parsial<-2*(1-pt(abs(b2),df_GWR))
round(pvalue_parsial,4)

#BGWR
bgwr <- function(W,Y,X,sigma_GWR,df_GWR,n_iter,r,batch){
  n <- nrow(X)
  p <- ncol(X)
  batch <- batch
  beta_init <- as.matrix(t(beta_GWR))
  beta_mean <- matrix(0, nrow = n, ncol = p)
  beta_se <- matrix(0, nrow = n, ncol = p)
  CI_lower <- matrix(0, nrow = n, ncol = p)
  CI_upper <- matrix(0, nrow = n, ncol = p)
  y_pred <- numeric(n)
  ypred <- numeric(n)
  beta_samples<-matrix(0,nrow=n_iter,ncol=n*p)
  sigma2_init <- sigma_GWR
  sigma2_full <- matrix(0, nrow = n, ncol = n_iter)
  sigma2 <- numeric(n)
  omega_list <- vector("list", n)
  omega_full <- vector("list", n)
  set.seed(1)
  for (j in 1:n){
    V<-matrix(0,nrow=n_iter,ncol=n)
    sigma2_samples<-numeric(n_iter)
    Ws <- W[j, ] #Keterangan Wi 1x56
    Ws <- diag(W[j, ]) #Matriks diagonal 56x56
    Xi <- Ws%*%X
    Yi <- Ws%*%Y
    omega_samples <- array(0, dim = c(n_iter, n, n))
    for (i in 1:n_iter){
      if (i==1){
        beta_initj <- matrix(beta_init[j, ], nrow=p, ncol=1)
        y_pred <- Xi%*%beta_initj
        epsilon <- Yi-y_pred
        V_a <- (r+2)/2
        V_b <- (sigma2_init^-1*(t(epsilon)%*%epsilon)+r)/2
        V[i, ] <- rigamma(n,V_a,V_b)
        V1 <- diag(V[i, ])
        omega_samples[i, , ] <- V1
        sigma2_samples_a <- n
        sigma2_samples_b <- sum(t(epsilon)%*%solve(V1)%*%epsilon)/2
        sigma2_samples[i] <- rigamma(1,sigma2_samples_a,sigma2_samples_b)
        sigma2_full[j, i] <- sigma2_samples[i]
      } else{
        beta_samples1 <- matrix(beta_samples[i-1, indeks_kolom], nrow=p, ncol=1 ,byrow=T)
        y_pred<- Xi%*%beta_samples1
        epsilon <- Yi-y_pred
        V_a <- (r+2)/2
        V_b <- (sigma2_init^-1*(t(epsilon)%*%epsilon)+r)/2
        V[i, ] <- rigamma(n,V_a,V_b)
        sigma2_samples_a <- n
        sigma2_samples_b <- sum(t(epsilon)%*%solve(V1)%*%epsilon)/2
        sigma2_samples[i] <- rigamma(1,sigma2_samples_a,sigma2_samples_b)
        V1 <- diag(V[i, ])
        omega_samples[i, , ] <- V1
        sigma2_full[j, i] <- sigma2_samples[i]
      }
      V_inv <- solve(V1)
      Xt_V_inv_X <- t(Xi) %*% V_inv %*% Xi  
      Xt_V_inv_Y <- t(Xi) %*% V_inv %*% Yi 
      Xt_V_inv_X <- solve(Xt_V_inv_X)
      beta_i_mean <- Xt_V_inv_X %*% Xt_V_inv_Y  
      beta_i_var <- sigma2_samples[i] * Xt_V_inv_X  
      #Melakukan Sampling Posterior Beta
      indeks_kolom <- ((j - 1) * p + 1):(j * p)
      beta_samples[i, indeks_kolom] <- mvrnorm(1, beta_i_mean, beta_i_var)
    }
    sigma2[j] <- mean(sigma2_samples)
    omega_list[[j]] <- apply(omega_samples, c(2,3), mean)
    omega_full[[j]] <- omega_samples
  }
  #Menghitung Rataan, Standar Deviasi dan Interval Kepercayaan Gibbs Sampling
  beta_mean <- colMeans(beta_samples)
  beta_se <- apply(beta_samples, 2, sd)
  beta_se <- matrix(beta_se,nrow=n,ncol=p,byrow=T)
  CI_lower <- apply(beta_samples, 2, quantile, probs = 0.025)
  CI_lower <- matrix(CI_lower,nrow=n,ncol=p,byrow=T)
  CI_upper <- apply(beta_samples, 2, quantile, probs = 0.975)
  CI_upper <- matrix(CI_upper,nrow=n,ncol=p,byrow=T)
  #Menghitung MC Error
  mc_error <- numeric(n*p) 
  e <- numeric(n_iter/batch) 
  for(i in 1:length(mc_error)){ 
    mean_beta <- rep(beta_mean[i], batch) 
    rata_batch <- numeric(batch) 
    for(j in 1:batch){ 
      ind1 <- length(e)*(j-1)+1 
      ind2 <- length(e)*j 
      rata_batch[j] <- mean(beta_samples[ind1:ind2, i]) 
    } 
    mc_error[i]<-sqrt((1/(batch*(batch-1)))*sum((rata_batch-mean_beta)^2)) 
  }
  mc_error <- matrix(mc_error,nrow=n,ncol=p,byrow=T)
  mc_errordf <- data.frame(mc_error)
  #Menghitung R2
  beta_mean <- matrix(beta_mean,nrow=n,ncol=p,byrow=T)
  for (j in 1:n){
    ypred[j] <- t(X[j, ])%*%beta_mean[j, ]
  }
  SSE <- sum((ypred - Y)^2)
  SST <- sum((Y - mean(Y))^2)
  R_squared <- 1 - (SSE / SST)
  #Hasil
  konvergen <- ifelse(mc_error<0.01*beta_se,1,0)
  konvergen_df <- as.data.frame(konvergen)
  beta_df <- as.data.frame(beta_mean)
  se_df <- as.data.frame(beta_se)
  CI_lower_df <- as.data.frame(CI_lower)
  CI_upper_df <- as.data.frame(CI_upper)
  names(mc_errordf) <- names(konvergen_df) <- names(beta_df) <- names(se_df) <- names(CI_lower_df) <- names(CI_upper_df) <- c("Intercept", "X1", "X2", "X3", "X4", "X5", "X6", "X7", "X8")
  tabel_hasil <- cbind(beta = beta_df, SE = se_df, Lower_CI = CI_lower_df, Upper_CI = CI_upper_df)
  tabel_signifikansi <- cbind(Lower_CI = CI_lower_df, Upper_CI = CI_upper_df)
  return(list(
    hasil = tabel_hasil,
    beta = beta_df,
    SE = se_df,
    signifikansi = tabel_signifikansi,
    R2 = R_squared,
    y_pred = ypred,
    MC_error = mc_errordf,
    konvergensi = konvergen,
    sigma2 = sigma2,
    omega=omega_list,
    sigma2_iterasi = sigma2_full,
    omega_iterasi = omega_full,
    beta_iterasi = beta_samples
  ))
}
bgwr_8<-bgwr(W,Y,X,sigma_GWR,df_GWR,15625,8,125)
bgwr_15<-bgwr(W,Y,X,sigma_GWR,df_GWR,15625,15,125)
bgwr_25<-bgwr(W,Y,X,sigma_GWR,df_GWR,15625,25,125)
bgwr_35<-bgwr(W,Y,X,sigma_GWR,df_GWR,15625,35,125)

#Pemilihan Model Terbaik
SSEGWR <- sum((GWR_pred-Y)^2)
SSTGWR <- sum((Y - mean(Y))^2)
R2GWR<- 1-(SSEGWR/SSTGWR)
R2<-cbind(R2GWR*100,bgwr_8$R2*100,bgwr_15$R2*100,bgwr_25$R2*100,bgwr_35$R2*100)
colnames(R2) <- c("GWR", "BGWR r = 8", "BGWR r = 15", "BGWR r = 25", "BGWR r = 35")
R2_tabel <- data.frame(Model = colnames(R2), 'R2(%)' = round(as.numeric(R2[1, ]), 4), check.names=F)
R2_tabel

#Menampilkan Output Versi Mini
round(bgwr_8$SE*0.01,4)
round(bgwr_15$SE*0.01,4)
round(bgwr_25$SE*0.01,4)
round(bgwr_35$SE*0.01,4)
round(bgwr_8$MC_error,4)
round(bgwr_15$MC_error,4)
round(bgwr_25$MC_error,4)
round(bgwr_35$MC_error,4)
round(bgwr_8$signifikansi[, -c(1,10)],4)
round(bgwr_15$signifikansi[, -c(1,10)],4)
round(bgwr_25$signifikansi[, -c(1,10)],4)
round(bgwr_35$signifikansi[, -c(1,10)],4)

#Menampilkan Output
# tampil_iterasi <- function(bgwr_obj, r_label){
#   n <- nrow(bgwr_obj$beta)
#   p <- ncol(bgwr_obj$beta)
#   n_iter <- nrow(bgwr_obj$beta_iterasi)
#   
#   cat("BGWR r =", r_label, "\n\n")
#   
#   for (j in 1:n){  
#     
#     cat("====================================\n")
#     cat("Lokasi", j, "\n")
#     cat("====================================\n\n")
#     
#     indeks_kolom <- ((j - 1) * p + 1):(j * p)
#     iter_pilihan <- c(1, 2, n_iter)
#     
#     for (i in iter_pilihan){  
#       
#       beta_ij <- bgwr_obj$beta_iterasi[i, indeks_kolom]
#       sigma_ij <- bgwr_obj$sigma2_iterasi[j, i]
#       omega_ij <- diag(bgwr_obj$omega_iterasi[[j]][i, , ])
#       
#       cat("Iterasi ke-", i, "\n")
#       
#       cat("beta =\n")
#       print(beta_ij)
#       
#       cat("sigma =\n")
#       print(sigma_ij)
#       
#       cat("omega (diagonal) =\n")
#       print(omega_ij)
#       
#       cat("------------------------------------\n")
#       
#       if(i == 2){
#         cat("...\n")
#       }
#     }
#     
#     # ===== HASIL AKHIR (POSTERIOR MEAN) =====
#     cat("\nEstimasi Parameter (Mean Posterior):\n")
#     print(bgwr_obj$beta[j, ])
#     
#     cat("\nMean Posterior Sigma:\n")
#     print(bgwr_obj$sigma2[j])
#     
#     cat("\nMean Posterior Omega (Diagonal):\n")
#     print(diag(bgwr_obj$omega[[j]]))
#     
#     cat("\n\n")
#   }
# }
# 
# tampil_iterasi(bgwr_8, 8)
# tampil_iterasi(bgwr_15, 15)
# tampil_iterasi(bgwr_25, 25)
# tampil_iterasi(bgwr_35, 35)