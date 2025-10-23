% 10/2006 
% 10/2008 Add timer.
% Pricing American put options under regime-switching model.
% We use an implicit Finte Difference method (see Hull's book)
% to solve the system of PDEs. Option prices as well as the early
% exercise boundaries (one for each state) are obtained.
%
% Two-state MC
% When parameters are set to be the same value for different states. It
% gives exactly the same result as GBM FD algorithm.

function price  = R_FiniteDifference
    Opara=R_OptionParameter; 
    S=Opara(1);  
    K=Opara(2);  
    T=Opara(3); 
    r1=Opara(4); 
    r2=Opara(5); 
    mu1=Opara(6); 
    mu2=Opara(7); 
    Sigma1=Opara(8);
    Sigma2=Opara(9);
    q12=Opara(10);
    q21=Opara(11);
    
    S0=[94 96 98 100 102 104 106];
    
    Smax=200;           % Sufficiently large stock price
    dS=0.1;             % grid size along S
    dt=0.002;            % grid size along t
    
%setup grids
    M=round(Smax/dS); 
    N=round(T/dt);
    dS=Smax/M;
    dt=T/N;
    M2=2*(M-1);
    A=zeros(M2, M2);       % coefficient matrix
    Be=linspace(0,1,M2)';  % constant vector for European option
    Ba=linspace(0,1,M2)';  % constant vector for American option
    Ve=linspace(0,1,M2)';  % solution vector for European option prices 
    Va=linspace(0,1,M2)';  % solution vector for American option prices
    Ef1=linspace(0,1,N+1); % early exercise frontier (state 1)
    Ef2=linspace(0,1,N+1); % early exercise frontier (state 2)
    Ef1(N+1)=K; Ef2(N+1)=K;
    
    sg1=Sigma1*Sigma1*dt;
    sg2=Sigma2*Sigma2*dt;
    
%Set up matrix A
    for i=2:M-2
        A(i,i-1)=0.5*i*mu1*dt-0.5*sg1*i*i;
        A(i,i)=1.0+sg1*i*i+r1*dt+q12*dt;
        A(i,i+1)=-0.5*i*mu1*dt-0.5*sg1*i*i;
        A(i+M-1,i+M-2)=0.5*i*mu2*dt-0.5*sg2*i*i;
        A(i+M-1,i+M-1)=1.0+sg2*i*i+r2*dt+q21*dt;
        A(i+M-1,i+M)=-0.5*i*mu2*dt-0.5*sg2*i*i;
        A(i,i+M-1)=-q12*dt;
        A(i+M-1,i)=-q21*dt;
    end
    A(1,1)=1.0+sg1+r1*dt+q12*dt;
    A(1,2)=-0.5*mu1*dt-0.5*sg1;
    A(1,M)=-q12*dt;
    A(M-1,M-2)=0.5*(M-1)*mu1*dt-0.5*sg1*(M-1)*(M-1);
    A(M-1,M-1)=1.0+sg1*(M-1)*(M-1)+r1*dt+q12*dt;
    A(M-1, M2)=-q12*dt;
    A(M,1)=-q21*dt;
    A(M,M)=1.0+sg2+r2*dt+q21*dt;
    A(M,M+1)=-0.5*mu2*dt-0.5*sg2;
    A(M2,M-1)=-q21*dt;
    A(M2,M2-1)=0.5*(M-1)*mu2*dt-0.5*sg2*(M-1)*(M-1);
    A(M2,M2)=1.0+sg2*(M-1)*(M-1)+r2*dt+q21*dt;
   
% Set up vector B
    for i=1:M-1
        Be(i)=max(K-i*dS, 0); 
        Ba(i)=Be(i);
        Be(i+M-1)=max(K-i*dS, 0); 
        Ba(i+M-1)=Be(i+M-1);
    end
    Be(1)=Be(1)-K*(0.5*mu1*dt-0.5*sg1);
    Ba(1)=Be(1);
    Be(M)=Be(M)-K*(0.5*mu2*dt-0.5*sg2);
    Ba(M)=Be(M);
     
    af1=K*(0.5*mu1*dt-0.5*sg1);
    af2=K*(0.5*mu2*dt-0.5*sg2);
    
% Set the begining time
    t0=clock;
    
% Iteratively solve the system of 2(M-1) equations
    for i=N-1:-1:0
        Ve=A\Be;
        Va=A\Ba; 
        Be=Ve;
        Be(1)=Be(1)-af1;
        Be(M)=Be(M)-af2;
% determine early exercise point for state 1
        i0=1;
        while Va(i0)<(K-i0*dS)
            i0 = i0+1;
        end
        if Va(i0) > (K-i0*dS)
            i0 = i0-1;
        end
        Ef1(i+1)=i0*dS;
% determine early exercise point for state 2
        i0=1;
        while Va(i0+M-1)<(K-i0*dS)
            i0 = i0+1;
        end
        if Va(i0+M-1) > (K-i0*dS)
            i0 = i0-1;
        end
        Ef2(i+1)=i0*dS;    
        
        for j=1:M-1
            Ba(j)=max(Va(j), K-j*dS);
            Ba(j+M-1)=max(Va(j+M-1), K-j*dS);
        end
        Ba(1)=Ba(1)-af1;    
        Ba(M)=Ba(M)-af2;  
    end
    
% Find the closest point to S on the grid and return the prices 
% using linear interpolation

  for k=1:7
      S=S0(k)
    jdown=floor(S/dS); 
    jup=ceil(S/dS); 
    if jdown == jup
        Eprice1=Ve(jdown); Eprice2=Ve(jdown+M-1);
        Aprice1=Va(jdown); Aprice2=Va(jdown+M-1);
    else
        Eprice1=Ve(jdown)+((S-jdown*dS)/dS)*(Ve(jup)-Ve(jdown));
        Eprice2=Ve(jdown+M-1)+((S-jdown*dS)/dS)*(Ve(jup+M-1)-Ve(jdown+M-1));
        Aprice1=Va(jdown)+((S-jdown*dS)/dS)*(Va(jup)-Va(jdown));
        Aprice2=Va(jdown+M-1)+((S-jdown*dS)/dS)*(Va(jup+M-1)-Va(jdown+M-1));
    end
%    Eprice1
%    Eprice2
    Aprice1 
    Aprice2  
  end
  
% Calculate the time used in second
    tused=etime(clock, t0)
  
 %   Ef1(1)
  %  Ef2(2)
% plot two early exercise frontier 
%    t=linspace(0, T, N+1);
 %   plot(t, Ef1);
%   plot(t, Ef1, t, Ef2);
%   axis([0 1 20 50]);
    
% End of Program

 
