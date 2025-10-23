%project continuation: adding american options to the mix
%goal: build a NN that can price American regiem switching options as well
%by giving it an architecture similar to that used in "PRICING OF HIGH-DIMENSIONAL AMERICAN OPTIONS
%BY NEURAL NETWORKS". This entails generating M samples paths at each
%timestep. This script will serve as a blueprint for a function that will
%generate these paths.

%Cj Destefani, Spring 2023, Fin Math MS Clinic, Advisor: Dr. Liu.

%Q matrix must be given. Other inputs: S0, L (# of paths to generate), M (size of Q), N (#
%of steps), dt (width of time steps), all regime-depedent values (rates,  
%volatilities, and dividend rates), alpha0???

L=100000;
N=100;
T=1;
dt=T/N;
M=size(Q,1);
S0=100;
alpha0=1;
%{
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
cdf=cumsum(P'); %sums each column cumulatively like a cdf. now, a unif RV can be used to determine which state to jump to.
%}

%call function with logic in it
[S,alpha]=ARSOP_pathMkr(cdf,S0,alpha0,L,N,dt,R,D,Sig);

SN=S(:,N);
figure
histogram(SN)

SN2=S(:,N/2);
figure
histogram(SN2)

alphaN=alpha(:,N);
figure
histogram(alphaN)

alphaN2=alpha(:,N/2);
figure
histogram(alphaN2)

%{
function [S,alpha]=ARSOP_pathMkr1(cdf,S0,alpha0,L,N,dt,R,D,Sig)
S=zeros(L,N);
alpha=zeros(L,N);
S(:,1)=S0;
alpha(:,1)=alpha0;
M=size(cdf,1);
eps=randn([L,N]); %RV for S's brownian motion
U=rand([L,N]);  %RV for regime changes
for n=1:N-1
    %update stock price S
    S(:,n+1)=S(:,n).*(1+dt*(R(alpha(:,n))'-D(alpha(:,n))') + sqrt(dt).*Sig(alpha(:,n))'.*eps(:,n));
    %update alpha
    for l=1:L
        for m=1:M
            if U(l,n)<cdf(m,alpha(l,n))
                alpha(l,n+1)=m;
                break;
            end
        end
    end
end
end
%}