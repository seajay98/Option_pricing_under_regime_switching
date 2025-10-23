%modified code from clinicNN_f--modify it to work with american option
%construction method outlined in paper.

%CJ Destefani, UD fin Math Clinic, Spr 2023, Advisor: Dr. Liu
%last modified: 3/27/23

%Implement American RS option pricing with a series of NN's with an architecture
%similar to that used in "PRICING OF HIGH-DIMENSIONAL AMERICAN OPTIONS
%BY NEURAL NETWORKS".

function net=clinicNN_f_2(w,Y,X)
%Define the neural network
numParam = size(X,2); %gives number of inputs (not datasetsize).
layers = [
    featureInputLayer(numParam,Normalization='zscore')
    fullyConnectedLayer(w,WeightsInitializer='he') %initialized as normal RVs with mean 0 and var 2/sample size
    leakyReluLayer
    fullyConnectedLayer(w,WeightsInitializer='he') %initialized as normal RVs with mean 0 and var 2/sample size
    leakyReluLayer
    fullyConnectedLayer(1,WeightsInitializer='he') %output/regression layer
    leakyReluLayer
    regressionLayer];

n = size(Y,1);
c = cvpartition(n,Holdout=1/5);     % Hold out 1/5 of the data set for testing
XTrain = X(training(c),:);     % 4/5 of the input for training
YTrain = Y(training(c),:);      % 4/5 of the target for training
XTest = X(test(c),:);          % 1/5 of the input for testing
YTest = Y(test(c),:);           % 1/5 of the target for testing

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
Verbose=false, ...          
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
fprintf('The RMSE is: %2.6f\n', sqrt(mean((YTest(:) - YPred(:)).^2)))


figure
histogram(YTest - YPred, 50) %combines results from all starting Ms into same histrogram
xlabel('Error Distribution')
ylabel('Counts')
%{
figure
plot([min(YTest),max(YTest)],[min(YTest),max(YTest)],'g')
hold on
plot(YTest,YPred,'.')
hold off
xlabel('Scaled Actual Price')
ylabel('Scaled Predicted Price')
title('Predictions on Test Data')
legend('Location','northwest')
%}
end
