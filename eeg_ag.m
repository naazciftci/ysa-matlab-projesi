function layers = eeg_ag()


pool = @() maxPooling2dLayer([2 1], 'Stride', [2 1]);  
act  = @() leakyReluLayer(0.01);                        

layers = [
    imageInputLayer([4097 1 1], 'Normalization', 'none') 

    convolution2dLayer([6 1], 4);  act(); pool()   
    convolution2dLayer([5 1], 4);  act(); pool()  
    convolution2dLayer([4 1], 10); act(); pool()  
    convolution2dLayer([4 1], 10); act(); pool()   
    convolution2dLayer([4 1], 15); act(); pool()   

    fullyConnectedLayer(50); act()              
    fullyConnectedLayer(20); act()               
    fullyConnectedLayer(3)                        
    softmaxLayer];                            
end
