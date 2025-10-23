%Run and test analytical formula for two regime option pricing model
%Cj Destefani, 2/9/23

S=1.1;
K=1;
T=1;
r1=.04;
r2=.06;
sigma1=.6;
sigma2=.8;
lam1=3;
lam2=1;

%[p1,p2]=Euro_put_2(S,K,T,r1,r2,sigma1,sigma2,lam1,lam2);
%[p3,p4]=RSEOP_noDiv(S,K,T,r1,r2,sigma1,sigma2,lam1,lam2);

[p1,p2]=Euro_put_2(S,K,T,r1,r2,sigma1,sigma2,0,0);
[p3,p4]=RSEOP_noDiv(S,K,T,r1,r2,sigma1,sigma2,0,0); %these are now equivalent functions

%[p3,p4]=Euro_put_2(S/K,1,T,r1,r2,sigma1,sigma2,lam1,lam2);
%p3=p3*K; p4=p4*K;

%{
%try to get Euro_put_2 to agree with blsprice
r=r1;
r2=r;
sigma=sigma1;
sigma2=sigma;
[p5,p6]=Euro_put_2(S/K,1,T,r,r,sigma,sigma,0,0);
[~,p8]=blsprice(S/K,1,r,T,sigma); %p8=p5=p6, all agree.
%}
