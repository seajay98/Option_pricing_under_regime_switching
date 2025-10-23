function [S,alpha]=ARSOP_pathMkr(cdf,S0,alpha0,L,N,dt,R,D,Sig)
S=zeros(L,N);
alpha=zeros(L,N);
S(:,1)=S0;
alpha(:,1)=alpha0;
M=size(cdf,1);
eps=randn([L,N]); %RV for S's brownian motion
U=rand([L,N]);  %RV for regime changes
for n=1:N-1
    %update stock price S
    S(:,n+1)=S(:,n).*(1+dt*(R(alpha(:,n))-D(alpha(:,n))) + sqrt(dt).*Sig(alpha(:,n)).*eps(:,n));
    %update alpha
    for l=1:L
        for m=1:M
            if U(l,n)<=cdf(m,alpha(l,n))  % Better to use <=. Liu
                alpha(l,n+1)=m;
                break;
            end
        end
    end
end
end

%{

this is an old version of the loops: it has several errors in the S
updating line and that S line doesn't need to be looped over L: it can be
vectorized. I think the alpha could be vectorized too, but I can't figure
it out, so it is left as is.

for l=1:L
    for n=1:N-1
        %update stock price S
        S(l,n+1)=S(l,n)*(1+dt*(R(alpha(l,n))-D(alpha(l,n)) + sqrt(dt)*Sig(alpha(l,n))*eps(l,n)));
        %update alpha
        for m=1:M
            if U(l,n)<cdf(m,alpha(l,n))
                alpha(l,n+1)=m;
                break;
            end
        end
    end
end
%}