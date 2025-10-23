%CJ Destefani, UD fin Math Clinic, Spr 2023, Advisor: Dr. Liu

%Implement American RS Option Pricing (ARSOP) with a series of NN's with an architecture
%similar to that used in "PRICING OF HIGH-DIMENSIONAL AMERICAN OPTIONS
%BY NEURAL NETWORKS".

%run this with Q and all other option parameters known.
% option parameters include: Q, rates, dividend rates, volatilities,
% initial stock price and regime, and time to maturity


%% set network/system hyperparameters
L=10000; %# of sample paths generated at each timestep to train NN.
M=10; %# of regimes.
N=21; % # of time steps to maturity.  %Liu
w=30; %width of NN used at each step.
put=true; %false=use call. determines payoff function used.

%% set option variables
S0=100; %initial stock price
K=100; %strike price
alpha0=1; %initial regime--eventually set it up to loop through all of these
T=1; %time to maturity, in years
dt=T/(N-1); %width of timesteps in years %Liu

R=rand([1,M])*(.1-.005)+.005; %randomly generate interest rates
D=rand([1,M])*(.03); %randomly generate dividend rates
Sig=rand([1,M])*(1.25-.1)+.1; %randomly generate volatilities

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
%}

%% Set up American option pricing scheme
if put
    g=@(S) K-S; %payoff function for put
else
    g=@(S) S-K; %payoff function for call
end

%Rewritten by Liu
yn=zeros(L,1);
qn=zeros(L,1);
[S_N,alpha_N]=ARSOP_pathMkr(cdf,S0,alpha0,L,N,dt,R,D,Sig);
X_np1=[S_N(:,N), alpha_N(:,N)];
X=[S_N(:,N-1), alpha_N(:,N-1)]; 
yn=exp(-R(X(:,2))*dt)'.* max(g(X_np1(:,1)),qn(:));
net=clinicNN_f_2(w,yn,X);  

for n=(N-1):-1:2 %loops from N to 1 
    %generate new sample paths
    [S_n,alpha_n]=ARSOP_pathMkr(cdf,S0,alpha0,L,n,dt,R,D,Sig); %note that only needs to get n time samples
    X_np1=[S_n(:,n), alpha_n(:,n)];
    X=[S_n(:,n-1), alpha_n(:,n-1)]; %grabs column for n+1--the only one you need.
    qn=predict(net,X_np1);
    yn=exp(-R(X(:,2))*dt)'.* max(g(X_np1(:,1)),qn(:));

    %train next NN and predict from it
    net=clinicNN_f_2(w,yn,X); %+n^2
end

% yn=zeros(L,1);
% qn=zeros(L,1);
% [S_N,alpha_N]=ARSOP_pathMkr(cdf,S0,alpha0,L,N,dt,R,D,Sig);
% X_np1=[S_N(:,N), alpha_N(:,N)];
% for n=N:-1:1 %loops from N to 1 
%     %generate new sample paths
%     [S_n,alpha_n]=ARSOP_pathMkr(cdf,S0,alpha0,L,n,dt,R,D,Sig); %note that only needs to get n time samples
%     X=[S_n(:,n), alpha_n(:,n)]; %grabs column for n+1--the only one you need.
% 
%     %find ground truth y values
%     yn=exp(-R(X(:,2))*dt)'.* max(g(X_np1(:,1)),qn(:));
% 
%     %train next NN and predict from it
%     net=clinicNN_f_2(w,yn,X); %+n^2
%     qn=predict(net,X);
% 
%     %save some data for next loop
%     X_np1=X;
% end
%{
for n=N:-1:1 %loops from N to 1 
    %generate new sample paths
    [S_np1,alpha_np1]=ARSOP_pathMkr(cdf,S0,alpha0,L,n,dt,R,D,Sig); %note that only needs to get n time samples
    X=[S_np1(:,n), alpha_np1(:,n)]; %grabs column for n+1--the only one you need.

    %find ground truth y values
    yn=exp(-R(X(:,2))*dt)'.* max(g(X(:,1)),qn(:));
    %{
    for l=1:L
        yn(l)=exp(-R(alpha_np1(l,n))*dt) * max(g(X(l,1)),qn(l));   
    end
    %}

    %train next NN and predict from it
    net=clinicNN_f_2(w,yn,X);
    qn=predict(net,X);
end
%}
V=max(predict(net,[S0,alpha0]),g(S0)); %put in initial values for final estimation.
disp(V)