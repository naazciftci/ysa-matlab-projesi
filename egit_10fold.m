%% 10-fold capraz dogrulama: egit, MODELLERI KAYDET, test et

clear; clc; close all;

[X4, etiketler, siniflar] = eeg_veri("Bonn"); 
N = numel(etiketler);                         
K = 10;                                      
if ~isfolder("modeller"), mkdir("modeller"); end  

rng(1);  
cv = cvpartition(etiketler, 'KFold', K);   

tumTahmin = etiketler;      
tumSkor   = zeros(N, 3);   
foldDog   = zeros(K, 1);
t0 = tic;  

for k = 1:K            

    testIdx = find(test(cv, k));      
    tvIdx   = find(training(cv, k)); 
    rng(k);           
    ic      = cvpartition(etiketler(tvIdx), 'HoldOut', 0.30); 
    trIdx   = tvIdx(training(ic)); 
    valIdx  = tvIdx(test(ic));     

    [net, info] = eeg_egit(X4(:,:,:,trIdx), etiketler(trIdx), ...
                           X4(:,:,:,valIdx), etiketler(valIdx), 150, "none");

    skor = minibatchpredict(net, X4(:,:,:,testIdx)); 
    tumSkor(testIdx, :)  = skor;                    
    tumTahmin(testIdx)   = scores2label(skor, categories(etiketler));  
    foldDog(k) = 100 * mean(tumTahmin(testIdx) == etiketler(testIdx)); 

    save(fullfile("modeller", sprintf("fold_%02d.mat", k)), ...
         "net", "info", "trIdx", "valIdx", "testIdx");
    fprintf("Fold %2d/%d: dogruluk %%%.2f   (gecen sure %s)\n", ...
            k, K, foldDog(k), string(duration(0, 0, toc(t0), 'Format', 'hh:mm:ss')));

    save("sonuclar_10fold.mat", "tumTahmin", "tumSkor", "foldDog", "k", "cv");
end
fprintf("\n10-fold dogruluk: %%%.2f\n", 100 * mean(tumTahmin == etiketler));
disp("Tablolar ve sekiller icin: degerlendir");