%CJ Destefani, UD fin Math Clinic, 4/3/2023, Advisor: Dr. Liu

%Modification of ARSOP.m: try to use 1-step tree at each step
% Dr. Liu modified this, and my next task is to vectorize it to eliminate
% 3rd nested loop.


%% set network/system hyperparameters and option variables
L=10000; %# of sample paths generated at each timestep to train NN.
M=2; %# of regimes.
N=21; % # of time steps to maturity.
w=50; %width of NN used at each step.
put=true; %false=use call. determines payoff function used.

S0=100; %initial stock price
K=100; %strike price
alpha0=2; %initial regime--eventually set it up to loop through all of these
T=1; %time to maturity, in years

R=[0.05 0.05]';
D=[0 0]';
Sig=[0.15 0.25]';
Q=[-0.5 0.5; 0.5 -0.5];
%{

Use this only if you want random numbers for R, D, Sig, and Q.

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

%% Loop through several parameter setups to get statistics
const=25;
V=zeros(const,1);
for i=1:const
    V(i)=ARSOP3(L,M,N,w,put,P,cdf,S0,K,alpha0,T,R,D,Sig);
end

figure
histogram(V)
xlabel('Final Price Distribution')
ylabel('Counts')
