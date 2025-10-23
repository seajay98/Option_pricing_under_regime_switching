%Cj Destefani, Spring 2023, UD clinic project.
%Data set generating script for option pricing NN for regime swithcing model
%Pick parameter ranges to make input data, then find the 'exact' price of European options with the 2 regime analytical solution.

%% booleans/parameters for operation decisions
put=false; %boolean for put only or both call and put. true==only gives/saves put prices
giveAlpha0=false; %by default keep false/don't give alpha0: the network doesn't need it. It can give both outputs accurately (shown in clinicNN_02).
useDividend=true; %include dividends in model or not.
Datasetsize=1e5;


%% Specify Option parameter ranges.
% The first value defines the lower bound and the second value is the upper bound.
moneyness = [0.5 5]; % S0/K
maturity = [0.1 2]; % time in years
r1 = [0.005 0.1]; %interest rate 1 between .5% and 10%
r2 = [0.005 0.1]; %interest rate 2 between .5% and 10%
sigma1 = [0.05 1]; %volatility between 5% and 100%
sigma2 = [0.05 1];
if useDividend
    dividend1 = [0 0.03]; %dividend rate 1 between 0% and 3%
    dividend2 = [0 0.03];
end
q12 = [.2 2]; %transition jump rate from 1 to 2
q21 = [.2 2]; %transition rate from 2 to 1

%generate quasi-random numbers for parameter spacing
if (useDividend & giveAlpha0)
    Quasi = sobolset(11,'Skip',1024); %11 dimensional sobolset--one dim for each input
elseif useDividend
    Quasi = sobolset(10,'Skip',1024); %11 dimensional sobolset--one dim for each input
elseif giveAlpha0
    Quasi = sobolset(9,'Skip',1024); %11 dimensional sobolset--one dim for each input
else
    Quasi = sobolset(8,'Skip',1024); %11 dimensional sobolset--one dim for each input
end
Quasi = scramble(Quasi,'MatousekAffineOwen');
inputs = Quasi(1:Datasetsize,:); % quasi-random Initial samples

%% scale each random number to be in the proper ranges
inputs(:,1) = inputs(:,1)*(moneyness(2)-moneyness(1))+moneyness(1);     % Moneyness S0/K
inputs(:,2) = inputs(:,2)*(maturity(2)-maturity(1))+maturity(1);        % Maturity time
inputs(:,3) = inputs(:,3)*(r1(2)-r1(1))+r1(1);                          % Interest rate 1
inputs(:,4) = inputs(:,4)*(r2(2)-r2(1))+r2(1);                          % Interest rate 2
inputs(:,5) = inputs(:,5)*(sigma1(2)-sigma1(1))+sigma1(1);              % Volatility 1 
inputs(:,6) = inputs(:,6)*(sigma2(2)-sigma2(1))+sigma2(1);              % Volatility 2 
inputs(:,7) = inputs(:,7)*(q12(2)-q12(1))+q12(1);                       % transition 1 -> 2, jump rate
inputs(:,8) = inputs(:,8)*(q21(2)-q21(1))+q21(1);                       % transition 2 -> 1, jump rate

if (giveAlpha0 & useDividend)
    inputs(:,9) = inputs(:,9)*(dividend1(2)-dividend1(1))+dividend1(1);     % Dividend rate 1
    inputs(:,10) = inputs(:,10)*(dividend2(2)-dividend2(1))+dividend2(1);   % Dividend rate 2
    for i=1:Datasetsize
        if inputs(i,11)> inputs(i,7)/(inputs(i,7)+inputs(i,8)); inputs(i,11) = 1; else; inputs(i,11)=2; end
        %input(:,11) initially ~unif(0,1), and steady state (SS) probability is q12/(q12+q21), so P(alpha0=1)=said SS.
    end
elseif useDividend
    inputs(:,9) = inputs(:,9)*(dividend1(2)-dividend1(1))+dividend1(1);     % Dividend rate 1
    inputs(:,10) = inputs(:,10)*(dividend2(2)-dividend2(1))+dividend2(1);   % Dividend rate 2
elseif giveAlpha0
    for i=1:Datasetsize
        if inputs(i,9)> inputs(i,7)/(inputs(i,7)+inputs(i,8)); inputs(i,9) = 1; else; inputs(i,9)=2; end
        %input(:,9)~unif(0,1), and steady state (SS) probability is q12/(q12+q21), so P(alpha0=1)=said SS.
    end
end

%% Use the 2 regime analytical formula to calculate the european put option prices.
if giveAlpha0
    Price =zeros(Datasetsize,1);
    for i = 1:Datasetsize
        %[p1,p2] = Euro_put_2(inputs(i,1),1,inputs(i,2),inputs(i,3),inputs(i,4),inputs(i,5),inputs(i,6),inputs(i,7),inputs(i,8));
        [~,~,p1,p2] = RSEOP_noDiv(inputs(i,1),1,inputs(i,2),inputs(i,3),inputs(i,4),inputs(i,5),inputs(i,6),inputs(i,7),inputs(i,8));
        if inputs(i,9)==1
            Price(i) = p1;
        else
            Price(i) = p2;
        end
    end
else %by default, don't give alpha0, since the network doesn't need it. The network can learn to give both outputs accurately (shown in clinicNN_02)
    if put
        if ~useDividend
            Price=zeros(Datasetsize,2);
            for i = 1:Datasetsize
                [~,~,Price(i,1), Price(i,2)] = RSEOP_noDiv(inputs(i,1),1,inputs(i,2),inputs(i,3),inputs(i,4),inputs(i,5),inputs(i,6),inputs(i,7),inputs(i,8));
            end
        else
            Price=zeros(Datasetsize,2);
            for i = 1:Datasetsize
                [~,~,Price(i,1), Price(i,2)] = RSEOP(inputs(i,1),1,inputs(i,2),inputs(i,3),inputs(i,4),inputs(9,i),inputs(10,i),inputs(i,5),inputs(i,6),inputs(i,7),inputs(i,8));
            end
        end
    else
        if ~useDividend
            Price=zeros(Datasetsize,4); %first column: call, regime 1. second: call starting in regime 2. 3rd: put, r1. 4th: put, r2.
            for i = 1:Datasetsize
                [Price(i,1), Price(i,2), Price(i,3), Price(i,4)] = RSEOP_noDiv(inputs(i,1),1,inputs(i,2),inputs(i,3),inputs(i,4),inputs(i,5),inputs(i,6),inputs(i,7),inputs(i,8));
            end
        else
            Price=zeros(Datasetsize,4);
            for i = 1:Datasetsize
                [Price(i,1), Price(i,2), Price(i,3), Price(i,4)] = RSEOP(inputs(i,1),1,inputs(i,2),inputs(i,3),inputs(i,4),inputs(i,9),inputs(i,10),inputs(i,5),inputs(i,6),inputs(i,7),inputs(i,8));
            end
        end
    end
end

%% save outputs
if giveAlpha0
    save('clinic01_p1.mat', 'Price', 'inputs'); %clinic01 has 10^5 datapoints, clinic02 has 10^6.
    %price=(datasetsize x 1), inputs=(datasetsize x 9)
else
    if put
        if ~useDividend
            save('clinic01_p2.mat', 'Price', 'inputs'); 
            %price=(datasetsize x 2), inputs=(datasetsize x 8)
        else
            save('clinic01_div_p2.mat', 'Price', 'inputs');
            %price=(datasetsize x 2), inputs=(datasetsize x 10)
        end
    else
        if ~useDividend
            save('clinic01_p4.mat', 'Price', 'inputs'); 
            %price=(datasetsize x 4), inputs=(datasetsize x 8)
        else
            save('clinic01_div_p4.mat', 'Price', 'inputs'); 
            %price=(datasetsize x 4), inputs=(datasetsize x 10)
        end
    end
end