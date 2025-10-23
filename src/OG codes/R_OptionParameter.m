% 10/2006
% Option parameters (put) for regime-switching model. 
% Two-state MC

function Opara = R_OptionParameter
    lamda1=6;       % Generator of MC     
    lamda2=9;          
    r1=0.1;       % risk-free interest rate
    r2=0.05;       
    mu1=0.1;       % risk-neutral expected rate of return
    mu2=0.05;         
    Sigma1=0.8;     % volatility 
    Sigma2=0.3;      
    S=9;           % initial stock price
    K=9;           % strike price
    T=1.0;         % maturity of option
%     lamda1=0.5;       % Generator of MC     
%     lamda2=0.5;          
%     r1=0.05;       % risk-free interest rate
%     r2=0.05;       
%     mu1=0.05;       % risk-neutral expected rate of return
%     mu2=0.05;         
%     Sigma1=0.25;     % volatility 
%     Sigma2=0.15;      
%     S=100;           % initial stock price
%     K=100;           % strike price
%     T=1.0;         % maturity of option
    Opara=[S K T r1 r2 mu1 mu2 Sigma1 Sigma2 lamda1 lamda2];
    