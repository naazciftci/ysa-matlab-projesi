function [X4, etiketler, siniflar, X] = eeg_veri(kok)


if nargin < 1, kok = "Bonn"; end 

klasorler = ["o", "f", "s"];                       
siniflar  = ["normal", "preictal", "seizure"];

X = zeros(0, 4097);
etiketMetin = strings(0, 1); 

for j = 1:numel(klasorler) 
    d = dir(fullfile(kok, klasorler(j), "**", "*.txt")); 
    d = d(~startsWith({d.name}, "._") & ~contains({d.folder}, "__MACOSX")); 
    [~, sira] = sort({d.name});   
    d = d(sira);

    for i = 1:numel(d) 
        s = readmatrix(fullfile(d(i).folder, d(i).name)); 
        X(end+1, :) = s(:)';                              
        etiketMetin(end+1, 1) = siniflar(j);              
    end
end

etiketler = categorical(etiketMetin, siniflar);

Xz = zscore(X, 0, 2);  
X4 = reshape(Xz', size(X, 2), 1, 1, size(X, 1));

end
