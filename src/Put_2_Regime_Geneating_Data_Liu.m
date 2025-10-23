
clear; clc;
% Option parameter ranges.
% The first value defines the lower bound 
% and the second value is the upper bound.
moneyness = [0.5 1.5]; % S0/K
maturity = [0.1 2];
r1 = [0.1 1.0]; %interest rate 1 between 1% and 10%
r2 = [0.1 1.0]; %interest rate 2 between 1% and 10%
sigma1 = [0.1 1]; %volatility between 10% and 100%
sigma2 = [0.1 1];
dividend1 = [0 0.03]; %dividend rate 1 between 0% and 3%
dividend2 = [0 0.03];
q12 = [0.5 5];  %transition jump rate from 1 to 2
q21 = [0.5 5];  %transition rate from 2 to 1
 
Datasetsize=2e5; % number of options

Quasi = sobolset(10,'Skip',1024);
Quasi = scramble(Quasi,'MatousekAffineOwen');
inputs = Quasi(1:Datasetsize, :); % Initial samples

% scale each random number to be in the proper ranges
inputs(:,1) = inputs(:,1)*(moneyness(2)-moneyness(1))+moneyness(1);     % Moneyness S0/K
inputs(:,2) = inputs(:,2)*(maturity(2)-maturity(1))+maturity(1);        % Maturity time
inputs(:,3) = inputs(:,3)*(r1(2)-r1(1))+r1(1);                          % Interest rate 1
inputs(:,4) = inputs(:,4)*(r2(2)-r2(1))+r2(1);                          % Interest rate 2
inputs(:,5) = inputs(:,5)*(sigma1(2)-sigma1(1))+sigma1(1);              % Volatility 1 
inputs(:,6) = inputs(:,6)*(sigma2(2)-sigma2(1))+sigma2(1);              % Volatility 2 
inputs(:,7) = inputs(:,7)*(q12(2)-q12(1))+q12(1);                       % transition 1 -> 2, jump rate
inputs(:,8) = inputs(:,8)*(q21(2)-q21(1))+q21(1);                       % transition 2 -> 1, jump rate
inputs(:,9) = inputs(:,9)*(dividend1(2)-dividend1(1))+dividend1(1);     % Dividend rate 1
inputs(:,10) = inputs(:,10)*(dividend2(2)-dividend2(1))+dividend2(1);   % Dividend rate 2
 
% Use the 2 regime analytical formula to calculate the European put option prices.
Price=zeros(Datasetsize, 2);
for i = 1:Datasetsize
    [~,~,Price(i,1), Price(i,2)] = RSEOP_Liu(inputs(i,1),1,inputs(i,2),inputs(i,3),inputs(i,4),inputs(i,9),inputs(i,10),inputs(i,5),inputs(i,6),inputs(i,7),inputs(i,8));
end
save('Training_set_put_2_regime.mat', 'Price', 'inputs');  
 
