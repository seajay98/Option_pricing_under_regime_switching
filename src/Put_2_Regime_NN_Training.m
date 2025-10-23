
clear; clc;
% Load the training data.
load('Training_set_put_2_regime.mat', 'Price', 'inputs');  

%Define the neural network
numFeatures = size(inputs,2);
layers = [
    featureInputLayer(numFeatures,Normalization='zscore')    
    fullyConnectedLayer(100,WeightsInitializer='he')
    leakyReluLayer
    fullyConnectedLayer(100,WeightsInitializer='he')
    leakyReluLayer
    fullyConnectedLayer(100,WeightsInitializer='he')
    leakyReluLayer
    fullyConnectedLayer(100,WeightsInitializer='he')
    leakyReluLayer
    fullyConnectedLayer(2,WeightsInitializer='he')
    leakyReluLayer
    regressionLayer];

n = size(Price,1);
c = cvpartition(n,Holdout=1/5);     % Hold out 1/5 of the data set for testing
XTrain = inputs(training(c),:);     % 4/5 of the input for training
YTrain = Price(training(c),:);      % 4/5 of the target for training
XTest = inputs(test(c),:);          % 1/5 of the input for testing
YTest = Price(test(c),:);           % 1/5 of the target for testing

nTrain = size(XTrain,1);
idx = randperm(nTrain,floor(nTrain*0.1)); % 10% validation data
XValidation = XTrain(idx,:);
XTrain(idx,:) = [];
YValidation = YTrain(idx,:);
YTrain(idx,:) = [];

opts = trainingOptions('adam', ...
    MaxEpochs=30, ...
    Shuffle='every-epoch', ...
    Plots='none', ...
    Verbose=false, ...
    VerboseFrequency=50, ...
    MiniBatchSize=265, ...
    ValidationData={XValidation,YValidation}, ...
    ValidationFrequency=50, ...
    ValidationPatience=Inf, ...
    L2Regularization=1.9e-7, ...
    InitialLearnRate=8.8e-3, ...
    LearnRateSchedule='piecewise', ...
    LearnRateDropPeriod=4, ...
    LearnRateDropFactor=0.128, ...
    SquaredGradientDecayFactor=0.55, ...
    GradientDecayFactor=0.62);

 t0=clock; 
% Train the network.
net = trainNetwork(XTrain,YTrain,layers,opts);
  
YPred = predict(net,XTest);
% Measure the results and plot the outputs.
fprintf('The RMSE of alpha0=1 is: %2.6f\n', sqrt(mean((YTest(:,1) - YPred(:,1)).^2)));
fprintf('The RMSE of alpha0=2 is: %2.6f\n', sqrt(mean((YTest(:,2) - YPred(:,2)).^2)));
tused=etime(clock, t0)
%  
% XxTest=[0.9 0.5 0.05 0.5 0.02; 1 1.5 0.05 0.3 0.01; 1.1 1 0.02 0.8 0.01; 1 1 0.05 0.5 0] 
% YyPred = predict(net,XxTest);
% YyPred 

figure
histogram(YTest - YPred, 50) %combines results from alpha0= {1 and 2} into same histrogram
xlabel('Error Distribution')
ylabel('Counts')

figure
plot(YTest,YPred,'.',[min(YTest),max(YTest)],[min(YTest),max(YTest)],'g')
xlabel('Scaled Actual Price')
ylabel('Scaled Predicted Price')
title('Predictions on Test Data')
legend('alpha0=1', 'alpha0=2', 'ground truth', 'Location','northwest')
