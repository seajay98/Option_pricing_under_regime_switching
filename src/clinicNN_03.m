%CJ Destefani, 2/20/23, clinic project

%NN #3, Price=(datasetsize x 4), and 10 inputs.
%goal: predict both call and put prices with both starting states in 1 NN.
%results: Doesn't really work. NN predicts puts with significantly greater
% accuracy.

%% Load the training data.
load('clinic01_div_p4.mat', 'Price', 'inputs');  

%% Define the neural network and all options, then Train and Test it.
numFeatures = size(inputs,2); %should give 10
w=30; %width of network
layers = [
    featureInputLayer(numFeatures,Normalization='zscore')    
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
    fullyConnectedLayer(4,WeightsInitializer='he') %output/regression layer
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

%% Measure the results and plot the outputs.
fprintf('The RMSE of a Call with alpha0=1 is: %2.6f\n', sqrt(mean((YTest(:,1) - YPred(:,1)).^2)))
fprintf('The RMSE of a Call with alpha0=2 is: %2.6f\n', sqrt(mean((YTest(:,2) - YPred(:,2)).^2)))
fprintf('The RMSE of a Put  with alpha0=1 is: %2.6f\n', sqrt(mean((YTest(:,3) - YPred(:,3)).^2)))
fprintf('The RMSE of a Put  with alpha0=2 is: %2.6f\n', sqrt(mean((YTest(:,4) - YPred(:,4)).^2)))

figure
histogram(YTest(:,1) - YPred(:,1), 50)
hold on
histogram(YTest(:,2) - YPred(:,2), 50)
xlabel('Error Distribution')
ylabel('Counts')
title('Call Errors')
legend('alpha0=1', 'alpha0=2', 'Location','northwest')

figure
histogram(YTest(:,3) - YPred(:,3), 50)
hold on
histogram(YTest(:,4) - YPred(:,4), 50)
xlabel('Error Distribution')
ylabel('Counts')
title('Put Errors')
legend('alpha0=1', 'alpha0=2', 'Location','northwest')

figure
plot(YTest(:,1),YPred(:,1),'b.')
hold on
plot(YTest(:,2),YPred(:,2),'r.')
plot([min(YTest),max(YTest)],[min(YTest),max(YTest)],'g')
xlabel('Scaled Actual Price')
ylabel('Scaled Predicted Price')
title('Predictions on Call Test Data')
legend('alpha0=1', 'alpha0=2', 'ground truth', 'Location','northwest')

figure
plot(YTest(:,3),YPred(:,3),'b.')
hold on
plot(YTest(:,4),YPred(:,4),'r.')
plot([min(YTest(:,3)),max(YTest(:,3))],[min(YTest(:,3)),max(YTest(:,3))],'g')
xlabel('Scaled Actual Price')
ylabel('Scaled Predicted Price')
title('Predictions on Put Test Data')
legend('alpha0=1', 'alpha0=2', 'ground truth', 'Location','northwest')