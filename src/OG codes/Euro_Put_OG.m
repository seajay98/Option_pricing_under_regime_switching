%% Dr. Liu's code 
%CJ Destefani, 2/3/2023
% Goal: to use NN to price regime swithcing models. This function will
% furnish the ground truth values for the two-regime model. This function
% implements the analytical formula for a European Put with 2 regimes.


% We implement the analytical formula for European put option prices with 
% two regimes.  
% Verified. Compared with Semi Monte-Carlo simulations.

function Price_put = Euro_put
    Opara=OptionParameter;
    r=[Opara(1) Opara(2)]; 
    Sigma=[Opara(3) Opara(4)];
    lamda=[Opara(5) Opara(6)];
    K=Opara(7); T=Opara(8); 
    S=Opara(9);
    
%  Price for regime 1
        PPrice = quad(@EPDen1, 0, T); Pone=Con_EP(S,T,K,r,Sigma,T);
        Price1 = PPrice + exp(-lamda(1)*T)*Pone(1); 
        PDelta = quad(@DEPDen1, 0, T); 
        Delta1 = PDelta + exp(-lamda(1)*T)*Pone(2);  
        Price=[Price1 Delta1] 
        
%  Price for regime 1
        PPrice = quad(@EPDen2, 0, T); Pone=Con_EP(S,T,K,r,Sigma,0);
        Price2 = PPrice + exp(-lamda(2)*T)*Pone(1); 
        PDelta = quad(@DEPDen2, 0, T); 
        Delta2 = PDelta + exp(-lamda(2)*T)*Pone(2);  
        Price=[Price2 Delta2] 
 
% A function defined as the product of the conditional option price and
% the density fuction of T1, to be used in the integration for option
% pricing. For regime 1.
  function FF = EPDen1(t) 
    Opara=OptionParameter;
    r=[Opara(1) Opara(2)]; 
    Sigma=[Opara(3) Opara(4)];
    lamda=[Opara(5) Opara(6)];
    K=Opara(7); T=Opara(8); 
    S=Opara(9);
       
    F1=Density_T1(t,T,lamda);
    F2=Con_EP(S,T,K,r,Sigma,t);
    FF=F1(1,:).*F2(1,:);
    
% A function defined as the product of the conditional Delta and
% the density fuction of T1, to be used in the integration for option
% Delta. For regime 1.
  function FF = DEPDen1(t)    
    Opara=OptionParameter;
    r=[Opara(1) Opara(2)]; 
    Sigma=[Opara(3) Opara(4)];
    lamda=[Opara(5) Opara(6)];
    K=Opara(7); T=Opara(8); 
    S=Opara(9);
       
    F1=Density_T1(t,T,lamda);
    F2=Con_EP(S,T,K,r,Sigma,t);
    FF=F1(1,:).*F2(2,:);
    
% A function defined as the product of the conditional option price and
% the density fuction of T1, to be used in the integration for option
% pricing. For regime 2.
  function FF = EPDen2(t)
    Opara=OptionParameter;
    r=[Opara(1) Opara(2)]; 
    Sigma=[Opara(3) Opara(4)];
    lamda=[Opara(5) Opara(6)];
    K=Opara(7); T=Opara(8); 
    S=Opara(9);
       
    F1=Density_T1(t,T,lamda);
    F2=Con_EP(S,T,K,r,Sigma,t);
    FF=F1(2,:).*F2(1,:);
    
% A function defined as the product of the conditional Delta and
% the density fuction of T1, to be used in the integration for option
% Delta. For regime 2.
  function FF = DEPDen2(t)
    Opara=OptionParameter;
    r=[Opara(1) Opara(2)]; 
    Sigma=[Opara(3) Opara(4)];
    lamda=[Opara(5) Opara(6)];
    K=Opara(7); T=Opara(8); 
    S=Opara(9);
       
    F1=Density_T1(t,T,lamda);
    F2=Con_EP(S,T,K,r,Sigma,t);
    FF=F1(2,:).*F2(2,:);
      
% A function implementing the density fuctions of T1=t for the two regimes 
function F = Density_T1(t,T,lamda)
    argu=2*sqrt(lamda(1)*lamda(2)*t.*(T-t));
    tm=exp(-lamda(2)*T+(lamda(2)-lamda(1))*t);
    tm1=sqrt(lamda(1)*lamda(2)*t./(T-t));
    tm2=sqrt(lamda(1)*lamda(2)*(T-t)./t);
    I0=besseli(0,argu);
    I1=besseli(1,argu);
    F=[tm.*(tm1.*I1+lamda(1)*I0); tm.*(tm2.*I1+lamda(2)*I0)];
       
% A function implementing the conditional option pricing given T1=t
function PD = Con_EP(S,T,K,r,Sigma,t)
    sig2=Sigma.*Sigma;
    Rt=(r(1)-r(2))*t+r(2)*T;
    Vt=(sig2(1)-sig2(2))*t+sig2(2)*T;
    d1=(log(S/K)+Rt+0.5*Vt)./sqrt(Vt); 
    d2=d1-sqrt(Vt);
    Price=K*exp(-Rt)*0.5.*erfc(d2/sqrt(2))-S*0.5*erfc(d1/sqrt(2));
    Delta=-0.5*erfc(d1/sqrt(2));
    PD=[Price; Delta];
