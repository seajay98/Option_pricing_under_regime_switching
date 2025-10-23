%Cj Destefani, Spring 2023, UD clinic project.
%Data set generating script for option pricing NN for regime swithcing model
%Pick parameter ranges to make input data, then use semi-MC simulations to
% estimate the call and put prices starting in each regime

%This is clinicDataMaker2--made for m>2 regimes.

%% booleans/parameters for operation decisions
putOnly=true;           %boolean for put only or both call and put. true==only gives/saves put prices
useDividend=true;       %include dividends in model or not.
Datasetsize=1e5;        %number of datapoints put into dataset for NN.
M=3;                    %number of regimes. At least 2.
N=1e3;                  %number of monte carlo runs to get data.

%% Specify Option parameter ranges.
% The first value defines the lower bound and the second value is the upper bound.
moneyness = [0.5 5]; % S0/K
maturity = [0.1 2]; % time in years
r = [0.005 0.1]; %interest rates between .5% and 10%
sig = [0.05 1.25]; %volatilities between 5% and 100%
q = [.2 2]; %transition jump rates
if useDividend
    div = [0 0.03]; %dividend rates between 0% and 3%
end

%calculate number of parameters model has based on M and boolean decisions
if useDividend
    numParam = M^2 + 2*M + 2;
else
    numParam = M^2 + M + 2;
end

%generate quasi-random numbers for parameter spacing--gives numbers between 0 and 1
Quasi = sobolset(numParam,'Skip',1024);
Quasi = scramble(Quasi,'MatousekAffineOwen');
inputs = Quasi(1:Datasetsize,:); % quasi-random Initial samples

%% scale each input vector to be in the proper ranges
inputs(:,1) = inputs(:,1)*(moneyness(2)-moneyness(1))+moneyness(1);     % Moneyness S0/K
inputs(:,2) = inputs(:,2)*(maturity(2)-maturity(1))+maturity(1);        % Maturity time
for m=3:M+2
    inputs(:,m) = inputs(:,m)*(r(2)-r(1))+r(1);                     % Interest rates: indices 3 thru M+2
    inputs(:,m+M) = inputs(:,m+M)*(sig(2)-sig(1))+sig(1);           % Volatilities: indices M+3 thru 2M+2
end 
for m=(2*M+3):(M^2+M+2)
    inputs(:,m) = inputs(:,m)*(q(2)-q(1))+q(1);                     % Jump rates: indices 2M+3 thru M^2+M+2
end
if useDividend
    for m=(M^2+M+3):(M^2+2*M+2)
        inputs(:,m) = inputs(:,m)*(div(2)-div(1))+div(1);           % Dividend rates: indices M^2+M+3 thru M^2+2M+2
    end
end

%% Calculate Q matrices for each set of q's, and package data for RSEOP_sMC.m function call.
%packaging other vectors
R=zeros(Datasetsize,M);
D=zeros(Datasetsize,M);
Sig=zeros(Datasetsize,M);
offset_R=2;
offset_Sig=M+2;
for m=1:M
    R(:,m)=inputs(:,m+offset_R);
    Sig(:,m)=inputs(:,m+offset_Sig);
end
if useDividend      %if false, D left as 0s.
    offset_D=M^2+M+2;
    for m=1:M
        D(:,m)=inputs(:,m+offset_D);
    end
end

%make Q
Q=zeros(Datasetsize,M,M);
temp1=zeros(Datasetsize,M^2-M);
offset_temp=2*M+2;
for m=1:M^2-M
    temp1(:,m)=inputs(:,m+offset_temp); 
end
temp1=reshape(temp1,[Datasetsize,M,M-1]); %the order of this may get scrabled: it doesn't matter for our purposes; they're all iid
temp2=-sum(temp1,3); %row sums to put in as the diagonal entries of Q
for m=1:M
    for n=1:M
        if m==n
            Q(:,m,n)=temp2(:,m);
        elseif m>n
            Q(:,m,n)=temp1(:,m,n);
        else
            Q(:,m,n)=temp1(:,m,n-1);
        end
    end
end
    
%% Use the semi-MC regime switching formula to estimate the european option prices.
    if putOnly
        Price=zeros(Datasetsize,M);
        if ~useDividend
            for i = 1:Datasetsize
                [~,P] = RSEOP_sMC(M,N,inputs(i,1),1,inputs(i,2),R(i,:),D(i,:),Sig(i,:),squeeze(Q(i,:,:)));
                Price(i,:)=P;
            end
        else
            for i = 1:Datasetsize
                [~,P] = RSEOP_sMC(M,N,inputs(i,1),1,inputs(i,2),R(i,:),D(i,:),Sig(i,:),squeeze(Q(i,:,:)));
                Price(i,:)=P;
            end
        end
    else
        Price=zeros(Datasetsize,2*M);
        if ~useDividend
            for i = 1:Datasetsize
                [C,P] = RSEOP_sMC(M,N,inputs(i,1),1,inputs(i,2),R(i,:),D(i,:),Sig(i,:),squeeze(Q(i,:,:)));
                Price(i,:)=[C; P];
            end
        else
            for i = 1:Datasetsize
                [C,P] = RSEOP_sMC(M,N,inputs(i,1),1,inputs(i,2),R(i,:),D(i,:),Sig(i,:),squeeze(Q(i,:,:)));
                Price(i,:)=[C; P];
            end
        end
    end

%% save outputs
    if putOnly
        if ~useDividend
            save('clinic_m3_p2.mat', 'Price', 'inputs'); 
            %price=(datasetsize x m), inputs=(datasetsize x (M^2 + M + 2))
        else
            save('clinic_m3_div_p2.mat', 'Price', 'inputs');
            %price=(datasetsize x m), inputs=(datasetsize x (M^2 + 2M + 2))
        end
    else
        if ~useDividend
            save('clinic_m3_p4.mat', 'Price', 'inputs'); 
            %price=(datasetsize x 2m), inputs=(datasetsize x (M^2 + M + 2))
        else
            save('clinic_m3_div_p4.mat', 'Price', 'inputs'); 
            %price=(datasetsize x 2m), inputs=(datasetsize x (M^2 + 2M + 2))
        end
    end
