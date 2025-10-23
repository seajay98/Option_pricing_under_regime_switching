%CJ Destefani, UD financial mathematics MS clinic, SPR 2023.

%Semi-MC simulation to find Regime Switching European Options Prices
% (RSEOP) for a general m states.

%% SCRIPT VERSION
%set hyperparameters
M=9;                    %number of states
N=1e4;                  %number of monte carlo runs
S=100;                  %initial stock price
K=100;                  %strike price
T=1;                    %maturity time

%Variables and initializations
%Q=ones(M)+diag(-M*ones(M,1)); %state jump matrix. This general construction works for any integer m>1.
C=zeros(N,M);   %call prices go here
P=zeros(N,M);   %put prices per sample path

%state change logic setup
Qlower = tril(Q, -1);
Qupper = triu(Q,  1);
newQ = (Qlower(:, 1:M-1) + Qupper(:, 2:M))'; %removes diagonal. size is (M-1 x M).
cdf=cumsum(newQ); %sums each column cumulatively like a cdf
for m=1:M
    cdf(:,m)=cdf(:,m)./cdf(M-1,m);  %normalize each column
end

%option parameters
R=rand(M,1)*(.1-.005)+.005; %risk free interest rates
D=rand(M,1)*(.03);          %dividend rates
sig=rand(M,1)*(1-.05)+.05;    %standard deviations
V2=sig.^2;                    %volatilities/variances

%% Semi-Monte Carlo Simulation loops
for m=1:M
    for n=1:N %MC runs
        alpha=m; %loops through the possible starting states, but for given m, each MC run starts with the same alpha
        t=0; Rt=0; Dt=0; Vt=0; %reset these for each MC run.
        while t<T
            dt=log(1-rand())/Q(alpha,alpha); %how long we spend in state alpha
            t=t+dt; %increment t
            if t<=T
                Vt = Vt + V2(alpha)*dt; %add up each regimes contribution to the overall quantites Vt, Rt, and Dt
                Rt = Rt + R(alpha)*dt;
                Dt = Dt + D(alpha)*dt;
            else %this catches if the last dt goes past T
                Vt = Vt + V2(alpha)*(dt-t+T);
                Rt = Rt + R(alpha)*(dt-t+T);
                Dt = Dt + D(alpha)*(dt-t+T);
            end

            % state change logic
            q=rand();
            for i=1:M
                if i<alpha
                    if q<cdf(i,alpha)
                        alpha=i;    %jump from state alpha to state i.
                        break;
                    end
                elseif i>alpha
                    if q<cdf(i-1,alpha) %i=alpha is ruled out, so i-1 fixes indexing
                        alpha=i;
                        break;
                    end
                end
            end
        end

        %find call and put prices for the given sample path.
        d1=(log(S/K)+Rt-Dt+0.5*Vt)./sqrt(Vt); %implementation of BSM formula
        d2=d1-sqrt(Vt);
        C(n,m) = S*exp(-Dt)*0.5.*erfc(-d1/sqrt(2)) - K*exp(-Rt)*0.5.*erfc(-d2/sqrt(2));
        P(n,m) = K*exp(-Rt)*0.5.*erfc(d2/sqrt(2)) - S*exp(-Dt)*0.5.*erfc(d1/sqrt(2));
    end
end

%find averages and final prices
C_fin=mean(C,1);
P_fin=mean(P,1);
disp([C_fin; P_fin]);

%{
%compare results--only works if M=2
[c1,c2,p1,p2]=RSEOP(S,K,T,R(1),R(2),D(1),D(2),sig(1),sig(2),Q(2,1),Q(1,2));
disp([c1, c2; p1, p2])
%}

%compare results with function version
[C_fin2, P_fin2] = RSEOP_sMC(M,N,S,K,T,R,D,sig,Q);
disp([C_fin2'; P_fin2']);