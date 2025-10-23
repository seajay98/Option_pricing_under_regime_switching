
% We design a multinomial recombining tree for m-regime GBM model. Three 
% branches are emanated from each node. The tree is then used to price 
% European and American options. Second version of implemention, as given
% in the paper. The results obtained from this version are reported in the 
% paper.
% 
% 07/2008 

clear;clc;
% Two regime example from Boyle and Draviam's paper (Table 1) for European
% Calls. We also used them for American puts.
%     m=2;                 % Number of regimes
%     Q=[-0.5 0.5; 0.5 -0.5];
%     Sigma=[0.15 0.25];     % volatility
%     r=[0.05 0.05];       % risk-free interest rate
%     mu=[0.05 0.05];      % risk-neutral expected rate of return of the asset
%     S=106;               % initial stock price taking 94, 96, 98, 100, 102, 104, 106
%     T=1.0;
%     K=100;    
    
% Two regime example for testing the sensitivity to sigma0
%     m=2;                 % Number of regimes
%     Q=[-0.5 0.5; 0.5 -0.5];
%     Sigma=[0.15 0.25];     % volatility
%     r=[0.05 0.05];       % risk-free interest rate
%     mu=[0.01 0.01];      % risk-neutral expected rate of return of the asset
%     S=110;               % initial stock price
%     T=1.0;
%     K=100;      
     
% Four regime example
    m=4;                
    Q=[-3 1 1 1; 1 -3 1 1; 1 1 -3 1; 1 1 1 -3]/3;  
    Sigma=[0.9 0.5 0.7 0.2];
    r=[0.02 0.1 0.06 0.15];
    mu=[0.02 0.1 0.06 0.15];
    S=120;               % initial stock price
    K=100;               % strike price
    T=1.0;               % maturity of option
    
    sigma0=0.4;         % space between two adjacent branches. Sigma bar in the publication
    Smax=max(Sigma);
    b=floor(2*Smax/sigma0);
    if Smax>b*sigma0 
        b=b+1;
    end
    sg2=Sigma.*Sigma;
    a=mu-0.5*sg2;
    KK=1000;              % number of steps
    h=T/KK;               % step size
    sqh=sqrt(h);
    
% Calculate branch probabilities
    pm=zeros(m,3);            % branch probabilities
    Ib=linspace(1,2,m);       % indicator to the up emanating branch 
    for i=1:m
        Ib(i)=floor(2*Sigma(i)/sigma0);
        if Sigma(i)>Ib(i)*sigma0
            Ib(i)=Ib(i)+1;
        end
        temp=2*Ib(i)*sigma0*Ib(i)*sigma0;
        pm(i,1)=(sg2(i)+a(i)*Ib(i)*sigma0*sqh+a(i)*a(i)*h)/temp; % up
        pm(i,3)=(sg2(i)-a(i)*Ib(i)*sigma0*sqh+a(i)*a(i)*h)/temp; % down
        pm(i,2)=1-pm(i,1)-pm(i,3);                               % middle
    end 
%     Ib
%     pm
 
% Calculate transition probabilities of MC
    palpha=zeros(m,m);
% If the generator Q is given
    for i=1:m
        temp=exp(Q(i,i)*h);
        for j=1:m
            if i == j
                palpha(i,j)=temp; %probability of staying in state i at a given timestep
            else
                palpha(i,j)=(temp-1)*Q(i,j)/Q(i,i); %probability of changing from state i to state j
            end
        end
    end

%  If the transition probabilities are given.
%     palpha(1,1)=0.7; palpha(1,2)=0.3;
%     palpha(2,1)=0.2; palpha(2,2)=0.8;

    KK1=KK+1;
    KK2=b*KK;
    KK3=2*KK2+1; %total number of branches per timestep
    V=zeros(m,KK3); V0=zeros(m,KK3);
    
% set up terminal value
    for i = -KK2:KK2
        vvv=S*exp(sigma0*sqh*i); %possible end states
        for j=1:m
             V0(j, i+KK2+1)=max(K-vvv,0); % put
          %  V0(j, i+KK2+1)=max(vvv-K,0); % Call
        end
    end
    
% Calculate option value at the kth step
    for kkk=(KK-1):-1:0
        kkk2=b*kkk;
        for i = -kkk2:kkk2
            vvv=S*exp(sigma0*sqh*i);
            for j=1:m
                vC = 0;
                for l=1:m
                    temp = palpha(j,l)*(pm(j,1)*V0(l,i+KK2+1+Ib(j))+pm(j,2)*V0(l,i+KK2+1)+pm(j,3)*V0(l,i+KK2+1-Ib(j)));
                    vC = vC + exp(-r(j)*h)*temp;    %Note. This is the difference in the second version
                end
                     V(j,i+KK2+1)=max(K-vvv,vC); % American
                %     V(j,i+KK2+1)=vC;            % European
            end
        end
        V0=V; 
    end
    V(:, KK2+1)
    b
    sigma0*sqh
    
% End of Program