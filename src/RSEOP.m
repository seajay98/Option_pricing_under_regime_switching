%Regime Switching European Options Pricing (RSEOP) 2 regime analytical formula.
%CJ Destefani, reimplementation including dividends
%2/17/23

function [c1,c2,p1,p2]=RSEOP(S,K,T,r1,r2,div1,div2,sig1,sig2,lam1,lam2)
    p_bsm=@(t) P_BSM(S,K,T,r1,r2,div1,div2,sig1,sig2,t);
    c_bsm=@(t) C_BSM(S,K,T,r1,r2,div1,div2,sig1,sig2,t);
    pdf1=@(t) Density(t,T,lam1,lam2,1);
    pdf2=@(t) Density(t,T,lam1,lam2,2); 

    int1=@(t) pdf1(t) .* p_bsm(t);  %integrand of p1
    int2=@(t) pdf2(t) .* p_bsm(t);  %integrand of p2
    int3=@(t) pdf1(t) .* c_bsm(t);  %integrand of c1
    int4=@(t) pdf2(t) .* c_bsm(t);  %integrand of c2

    p1=integral(int1,0,T) + exp(-lam1*T)*P_BSM(S,K,T,r1,r2,div1,div2,sig1,sig2,T); 
    p2=integral(int2,0,T) + exp(-lam2*T)*P_BSM(S,K,T,r1,r2,div1,div2,sig1,sig2,0);
    c1=integral(int3,0,T) + exp(-lam1*T)*C_BSM(S,K,T,r1,r2,div1,div2,sig1,sig2,T); 
    c2=integral(int4,0,T) + exp(-lam2*T)*C_BSM(S,K,T,r1,r2,div1,div2,sig1,sig2,0);
end

function P = P_BSM(S,K,T,r1,r2,div1,div2,sig1,sig2,t) 
    Rt=(r1-r2)*t + r2*T;
    Dt=(div1-div2)*t + div2*T;
    Vt=(sig1^2-sig2^2)*t + sig2^2*T;
    d1=(log(S/K)+Rt-Dt+0.5*Vt)./sqrt(Vt); 
    d2=d1-sqrt(Vt);
    P=K*exp(-Rt)*0.5.*erfc(d2/sqrt(2)) - S*exp(-Dt)*0.5.*erfc(d1/sqrt(2));
    %[~,P] =blsprice(S,K,Rt,T,sqrt(Vt),Dt); %the put price only
end

function C = C_BSM(S,K,T,r1,r2,div1,div2,sig1,sig2,t) 
    Rt=(r1-r2)*t + r2*T;
    Dt=(div1-div2)*t + div2*T;
    Vt=(sig1^2-sig2^2)*t + sig2^2*T;
    d1=(log(S/K)+Rt-Dt+0.5*Vt)./sqrt(Vt); 
    d2=d1-sqrt(Vt);
    C = S*exp(-Dt)*0.5.*erfc(-d1/sqrt(2)) - K*exp(-Rt)*0.5.*erfc(-d2/sqrt(2));
    %[C,~] =blsprice(S,K,Rt,T,sqrt(Vt),Dt); %the call price only
    %C = S*exp(-Dt)*normcdf(d1) - K*exp(-Rt)*normcdf(d2);
end

function F = Density(t,T,lam1,lam2,in1)
    argu=2*sqrt(lam1*lam2*t.*(T-t)); %internal to bessel functions
    tm=exp(-lam2*T+(lam2-lam1)*t); %constant in front of ?all? terms
    tm1=sqrt(lam1*lam2*t./(T-t)); %constant 1 for I1 term
    tm2=sqrt(lam1*lam2*(T-t)./t); %constant 2 for I1 term
    I0=besseli(0,argu);
    I1=besseli(1,argu);
    if in1==1
        F= tm.*(tm1.*I1+lam1*I0); %alpha0=1
    else
        F= tm.*(tm2.*I1+lam2*I0); %alpha0=2
    end
end