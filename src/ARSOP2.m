%CJ Destefani, UD fin Math Clinic, 4/3/2023, Advisor: Dr. Liu

%Modification of ARSOP.m: try to use 1-step tree at each step
% Dr. Liu modified this, and my next task is to vectorize it to eliminate
% 3rd nested loop.


%% set network/system hyperparameters
L=20000; %# of sample paths generated at each timestep to train NN.
M=2; %# of regimes.
N=21; % # of time steps to maturity.
w=50; %width of NN used at each step.
put=true; %false=use call. determines payoff function used.

%% set option variables

S0=100; %initial stock price
K=100; %strike price
alpha0=2; %initial regime--eventually set it up to loop through all of these
T=1; %time to maturity, in years
dt=T/(N-1); %width of timesteps in years

R=[0.05 0.05]';
D=[0 0]';
Sig=[0.15 0.25]';
Q=[-0.5 0.5; 0.5 -0.5];
%{
R=rand([M,1])*(.1-.005)+.005; %randomly generate interest rates
D=rand([M,1])*(.03); %randomly generate dividend rates
Sig=rand([M,1])*(1.25-.1)+.1; %randomly generate volatilities

%generate Q
temp1=rand([M,M-1]).*(2-.2)+.2; %the order of this may get scrabled: it doesn't matter as they're all iid
temp2=-sum(temp1,2); %row sums to put in as the diagonal entries of Q
Q=diag(temp2);
for m=1:M
    for n=1:M
        if m>n
            Q(m,n)=temp1(m,n);
        elseif m<n
            Q(m,n)=temp1(m,n-1);
        end
    end
end
%}
%state change logic setup
qii=diag(Q); %extracts diagonal
Pii=exp(qii*dt); %exponentiates diagonal
P=diag(Pii); %sets as diag of P matrix
for m=1:M
    for n=1:M
        if m ~= n
            P(m,n)=(1-Pii(m))*Q(m,n)/-qii(m); %fill in other entries
        end
    end
end
cdf=cumsum(P'); %sums each column cumulatively like a cdf. unif RV used to determine which state to jump to.

%% Set up American option pricing scheme
% one-step binomial tree set up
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

str1="net";
Nstr=1:(N-1); Nstr=string(Nstr);
str3=str1+Nstr;
save(str3(N-1),"net");

for n=(N-2):-1:1 %loops from N to 1 
    %generate new sample paths
    [S_n,alpha_n]=ARSOP_pathMkr(cdf,S0,alpha0,L,n,dt,R,D,Sig); %note that only needs to get n time samples
    X=[S_n(:,n), alpha_n(:,n)]; %grabs column for n+1--the only one you need.
    
    Su=repmat(X(:,1).*ui(X(:,2)),[M,1]);
    Sd=repmat(X(:,1).*di(X(:,2)),[M,1]);
    qnu=predict(net,[Su, alpha_all]);
    qnd=predict(net,[Sd, alpha_all]);
    Yn=reshape(P(X(:,2),:),[L*M,1]).*(repmat(pi(X(:,2)),[M,1]).*max([g(Su),qnu,Os],[],2) + repmat(1-pi(X(:,2)),[M,1]).*max([g(Sd),qnd,Os],[],2));
    Yn=reshape(Yn,[L,M]);
    yn=exp(-R(X(:,2))*dt).*sum(Yn,2);

    %train next NN and predict from it
    net=clinicNN_f_2(w,yn,X); % predict(net,[]) is the q(n+1) function
    save(str3(n),"net");
end

V=max(predict(net,[S0,alpha0]),g(S0)); %put in initial values for final estimation.
disp(V)

%use this line to pull each saved net into memory again, and can predict
%from them normally: predict(net,[100,2]). I think this works.
load('net20.mat',"net") %gives the first net trained--from outside loop
%can only load 1 at a time since they're all called 'net'.