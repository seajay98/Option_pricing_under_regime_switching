%CJ Destefani, 2/8/2023, modifications made to use NN to price regime
%swithcing models, from Dr. Liu's code.

% We implement the analytical formula for European put option prices with 
% two regimes.  
% Verified with Liu's original code.

function [p1, p2] = Euro_put_2(S,K,T,r1,r2,sig1,sig2,lam1,lam2)
    r=[r1 r2]; 
    Sigma=[sig1 sig2];
    lambda=[lam1 lam2];
    
    F1=@(t) Density_T1(t,T,lambda,1); %f1 in analytical formula
    F2=@(t) Density_T1(t,T,lambda,2); %f2 in analytical formula
    F3=@(t) Con_EP(S,T,K,r,Sigma,t);  %integral of density wrt y?
    fun1=@(t) F1(t).*F3(t); %integrand of P1(S)
    fun2=@(t) F2(t).*F3(t); %integrand of P2(S)

%  Price for regime 1
    PPrice = integral(fun1, 0, T);
    p1 = PPrice + exp(-lambda(1)*T)*F3(T); 
        
%  Price for regime 2
    PPrice = integral(fun2, 0, T);
    p2 = PPrice + exp(-lambda(2)*T)*F3(0); 
end

% A function implementing the density fuctions of T1=t for the two regimes 
function F = Density_T1(t,T,lamda,input)
    argu=2*sqrt(lamda(1)*lamda(2)*t.*(T-t));
    tm=exp(-lamda(2)*T+(lamda(2)-lamda(1))*t);
    tm1=sqrt(lamda(1)*lamda(2)*t./(T-t));
    tm2=sqrt(lamda(1)*lamda(2)*(T-t)./t);
    I0=besseli(0,argu);
    I1=besseli(1,argu);
    if input==1
        F= tm.*(tm1.*I1+lamda(1)*I0);
    else
        F= tm.*(tm2.*I1+lamda(2)*I0);
    end
end

% A function implementing the conditional option pricing given T1=t
function P = Con_EP(S,T,K,r,Sigma,t) 
    sig2=Sigma.*Sigma;
    Rt=(r(1)-r(2))*t+r(2)*T;
    Vt=(sig2(1)-sig2(2))*t+sig2(2)*T;
    d1=(log(S/K)+Rt+0.5*Vt)./sqrt(Vt); 
    d2=d1-sqrt(Vt);
    P=K*exp(-Rt)*0.5.*erfc(d2/sqrt(2))-S*0.5*erfc(d1/sqrt(2)); %for puts
end