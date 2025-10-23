%modified code from clinicNN_02--this adds dividends to it.
%CJ Destefani, 3/6/23, clinic project

%NN #5, M= number of regimes, variable. 
% Price=(datasetsize x M), and M^2 + M + 2 inputs. 

%3 regime model, approximate data found with semi monte carlo sim, generating put prices only,
%input data includes dividends. data from clinicDataMaker2.m script.

% Load the training data.
load('clinic_m3_div_p2.mat', 'Price', 'inputs');  
M=3;

%Define the neural network
numParam = size(inputs,2); %gives number of inputs (not datasetsize).
w=30; %width of network
layers = [
    featureInputLayer(numParam,Normalization='zscore')    
    fullyConnectedLayer(w,WeightsInitializer='he') %initialized as normal RVs with mean 0 and var 2/sample size
    leakyReluLayer
    fullyConnectedLayer(w,WeightsInitializer='he') %hidden layer 2
    leakyReluLayer
    fullyConnectedLayer(w,WeightsInitializer='he') %hidden layer 3
    leakyReluLayer
    fullyConnectedLayer(w,WeightsInitializer='he') %hidden layer 4
    leakyReluLayer
    fullyConnectedLayer(w,WeightsInitializer='he') %hidden layer 5
    leakyReluLayer  
    fullyConnectedLayer(w,WeightsInitializer='he') %final hidden layer
    leakyReluLayer
    fullyConnectedLayer(M,WeightsInitializer='he') %output/regression layer
    leakyReluLayer
    regressionLayer];

n = size(Price,1);
c = cvpartition(n,Holdout=1/5);     % Hold out 1/5 of the data set for testing
XTrain = inputs(training(c),:);     % 4/5 of the input for training
YTrain = Price(training(c),:);      % 4/5 of the target for training
XTest = inputs(test(c),:);          % 1/5 of the input for testing
YTest = Price(test(c),:);           % 1/5 of the target for testing

nTrain = size(XTrain,1); %size of training set
idx = randperm(nTrain,floor(nTrain*0.1)); % 10% validation data
XValidation = XTrain(idx,:);
XTrain(idx,:) = []; %removes validation data from xTrain
YValidation = YTrain(idx,:);
YTrain(idx,:) = [];

opts = trainingOptions('adam', ...
    MaxEpochs=30, ... %was 30
    Shuffle='once', ... %was 'every-epoch'
    Plots='none', ...
    Verbose=true, ... %was false
    VerboseFrequency=500, ... %was 50
    MiniBatchSize=200, ... %batch size. was 265
    ValidationData={XValidation,YValidation}, ...
    ValidationFrequency=500, ... %was 50
    ValidationPatience=Inf, ...
    InitialLearnRate=1e-2, ... %was 8.8e-3
    LearnRateSchedule='piecewise', ...
    LearnRateDropPeriod=5, ... %was 4
    LearnRateDropFactor=0.2, ... %was .128
    L2Regularization=1.9e-7, ...
    SquaredGradientDecayFactor=0.55, ... %was .55
    GradientDecayFactor=0.62);

% Train the network.
net = trainNetwork(XTrain,YTrain,layers,opts);

% Test the network.
YPred = predict(net,XTest);

% Measure the results and plot the outputs.
for m=1:M
    fprintf('The RMSE of alpha0=%i is: %2.6f\n', m, sqrt(mean((YTest(:,m) - YPred(:,m)).^2)))
end

figure
histogram(YTest - YPred, 50) %combines results from all starting Ms into same histrogram
xlabel('Error Distribution')
ylabel('Counts')

figure
plot([min(YTest),max(YTest)],[min(YTest),max(YTest)],'g')
hold on
for m=1:M
    plot(YTest(:,m),YPred(:,m),'.')
end
hold off
xlabel('Scaled Actual Price')
ylabel('Scaled Predicted Price')
title('Predictions on Test Data')
legend('Location','northwest')