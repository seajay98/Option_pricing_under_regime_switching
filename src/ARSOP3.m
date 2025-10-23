%CJ Destefani, UD fin Math Clinic, 4/3/2023, Advisor: Dr. Liu

%Modification of ARSOP2.m: make function to loop over various parameters
%and try to get running statistics of final price grouping.

function V=ARSOP3(L,M,N,w,put,P,cdf,S0,K,alpha0,T,R,D,Sig)
dt=T/(N-1); %width of timesteps in years
ui=exp(Sig.*sqrt(dt)); di=1./ui; %up and down factors for 1 step tree
pi=(exp((R-D).*dt)-di)./(ui-di); %probability of up move for 1 step tree

if put
    g=@(S) K-S; %payoff function for put
else
    g=@(S) S-K; %payoff function for call
end

alpha_all=(1:M).*ones(L,1);
alpha_all=alpha_all(:);
Os=zeros(L*M,1);
qn=zeros(L,1);
[S_N,alpha_N]=ARSOP_pathMkr(cdf,S0,alpha0,L,N-1,dt,R,D,Sig);
X=[S_N(:,N-1), alpha_N(:,N-1)]; 
T1=(pi(X(:,2)).*max(g(X(:,1).*ui(X(:,2))),qn) + (1-pi(X(:,2))).*max(g(X(:,1).*di(X(:,2))),qn));
Yn=T1.*P(X(:,2),:);
yn=exp(-R(X(:,2))*dt).*sum(Yn,2);
net=clinicNN_f_2(w,yn,X);  

for n=(N-2):-1:1 %loops from N to 1 
    [S_n,alpha_n]=ARSOP_pathMkr(cdf,S0,alpha0,L,n,dt,R,D,Sig); %note that only needs to get n time samples
    X=[S_n(:,n), alpha_n(:,n)]; %grabs column for n+1--the only one you need.
    
    Su=repmat(X(:,1).*ui(X(:,2)),[M,1]);
    Sd=repmat(X(:,1).*di(X(:,2)),[M,1]);
    qnu=predict(net,[Su, alpha_all]);
    qnd=predict(net,[Sd, alpha_all]);
    Yn=reshape(P(X(:,2),:),[L*M,1]).*(repmat(pi(X(:,2)),[M,1]).*max([g(Su),qnu,Os],[],2) + repmat(1-pi(X(:,2)),[M,1]).*max([g(Sd),qnd,Os],[],2));
    Yn=reshape(Yn,[L,M]);
    yn=exp(-R(X(:,2))*dt).*sum(Yn,2);

    net=clinicNN_f_2(w,yn,X); % predict(net,[]) is the q(n+1) function
end

V=max(predict(net,[S0,alpha0]),g(S0)); %put in initial values for final estimation.
end