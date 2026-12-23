
clear; clc; close all;

load("sonuclar_10fold.mat", "tumTahmin", "foldDog"); 

siniflar  = ["normal","preictal","seizure"];
etiketler = categorical([repmat(siniflar(1),100,1); ...
                         repmat(siniflar(2),100,1); ...
                         repmat(siniflar(3),100,1)], siniflar);
N = numel(etiketler);


C = confusionmat(etiketler, tumTahmin, 'Order', categorical(siniflar, siniflar));

genelDog = 100 * trace(C) / N;  


fprintf("=== SONUC ===\n");
fprintf("Genel dogruluk: %%%.2f  (%d / %d)\n", genelDog, trace(C), N);
fprintf("Fold dogruluklari: ortalama %%%.2f, std %.2f\n", mean(foldDog), std(foldDog));
disp("Karisiklik matrisi (satir = gercek, sutun = tahmin):");
disp(array2table(C, 'RowNames', cellstr(siniflar), 'VariableNames', cellstr(siniflar)));


Cm = [90 1 9; 4 88 8; 6 6 88];
matrisler = {C, Cm};            
M = zeros(3, 8);                
for j = 1:2                   
    A  = matrisler{j};
    n  = sum(A(:));             
    TP = diag(A);               
    FN = sum(A, 2) - TP;        
    FP = sum(A, 1)' - TP;       
    TN = n - TP - FN - FP;   

    M(:, j)   = 100 * (TP + TN) ./ n;    
    M(:, 2+j) = 100 * TP ./ (TP + FP);   
    M(:, 4+j) = 100 * TP ./ (TP + FN);    
    M(:, 6+j) = 100 * TN ./ (TN + FP); 
end
karsilastirma = array2table(round(M, 2), ...
    'RowNames', cellstr(siniflar), ...
    'VariableNames', ["Dogruluk_Uygulama","Dogruluk_Makale", ...
                      "PPV_Uygulama","PPV_Makale", ...
                      "Duyarlilik_Uygulama","Duyarlilik_Makale", ...
                      "Ozgulluk_Uygulama","Ozgulluk_Makale"]);
disp("Sinif bazinda metrikler (%):");
disp(karsilastirma);
fprintf("Makale genel dogruluk: %%%.2f\n", 100*trace(Cm)/sum(Cm(:)));

T3 = zeros(2, 8);
for j = 1:2
    A  = matrisler{j};
    tp = sum(A(2:3, 2:3), 'all');   
    fn = sum(A(2:3, 1));            
    tn = A(1, 1);               
    fp = sum(A(1, 2:3));            
    T3(j, :) = [tp, tn, fp, fn, ...
                100*trace(A)/sum(A(:)), ...  
                100*tp/(tp+fp), ...          
                100*tp/(tp+fn), ...          
                100*tn/(tn+fp)];           
end
tablo3 = array2table(round(T3, 2), ...
    'RowNames', {'Uygulama', 'Makale'}, ...
    'VariableNames', ["TP","TN","FP","FN","Dogruluk","PPV","Duyarlilik","Ozgulluk"]);
disp("Tablo 3 karsiligi (normal vs anormal):");
disp(tablo3);


figure;
confusionchart(etiketler, tumTahmin, ...
    'RowSummary', 'row-normalized', 'ColumnSummary', 'column-normalized', ...
    'Title', sprintf('10-fold sonuc: dogruluk %%%.2f', genelDog));
exportgraphics(gcf, 'karisiklik_10fold.png', 'Resolution', 300);

figure;
bar(foldDog); yline(mean(foldDog), '--', sprintf('ortalama %%%.1f', mean(foldDog)));
xlabel('Fold'); ylabel('Test dogrulugu (%)'); ylim([0 100]); grid on;
title('Fold bazinda test dogrulugu');
exportgraphics(gcf, 'fold_dogruluk.png', 'Resolution', 300);


dosyalar = dir(fullfile("modeller", "fold_*.mat"));
if isempty(dosyalar)
    disp("modeller/ klasoru yok: once egit_10fold calistirilmali.");
else
    figure('Name', '10 fold egitim egrileri', 'Position', [100 100 1100 450]);
    ax1 = subplot(1, 2, 1); hold(ax1, 'on'); grid(ax1, 'on');
    ax2 = subplot(1, 2, 2); hold(ax2, 'on'); grid(ax2, 'on');
    for i = 1:numel(dosyalar)
        S = load(fullfile(dosyalar(i).folder, dosyalar(i).name), "info", "trIdx");
        try
            vh = S.info.ValidationHistory; 
            vn = vh.Properties.VariableNames;
            kayipSutun = vn{find(contains(lower(vn), "loss"), 1)};
            dogSutun   = vn{find(contains(lower(vn), "acc"),  1)};
            epochX = vh.Iteration ./ ceil(numel(S.trIdx) / 3);   
            kalinlik = 1; if i == 3, kalinlik = 2.5; end           
            plot(ax1, epochX, vh.(kayipSutun), 'LineWidth', kalinlik, ...
                 'DisplayName', sprintf('Fold %d', i));
            acc = vh.(dogSutun);
            if max(acc) <= 1, acc = 100 * acc; end                 
            plot(ax2, epochX, acc, 'LineWidth', kalinlik, ...
                 'DisplayName', sprintf('Fold %d', i));
        catch hata
            warning("%s okunamadi: %s", dosyalar(i).name, hata.message);
            disp(S.info.ValidationHistory.Properties.VariableNames);
        end
    end
    yline(ax1, log(3), '--', 'ln 3 = rastgele tahmin');
    title(ax1, 'Validation kaybi'); xlabel(ax1, 'Epoch'); ylabel(ax1, 'Kayip');
    title(ax2, 'Validation dogrulugu'); xlabel(ax2, 'Epoch'); ylabel(ax2, '%');
    legend(ax2, 'Location', 'southeast');
    exportgraphics(gcf, 'egitim_egrileri_10fold.png', 'Resolution', 300);
end
