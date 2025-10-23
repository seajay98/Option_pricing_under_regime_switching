
% Model and option parameters  
% Two regimes
% 05/2008

function Opara = OptionParameter 
    %{
    lamda=[0.415888 0.277259];         % jump rates of MC              
    r=[0.05 0.05];        % risk-free interest rate      
    Sigma=[0.4 0.1];     % volatility    
    T=1.0;               % maturity of option
    S=100;                % stock price
    K=S*exp(r(1)*T);
    %}
lamda=[3 1];
r=[.04 .06];
Sigma=[.6 .8];
T=1;
S=110;
K=100;
    Opara=[r Sigma lamda K T S]; 
    