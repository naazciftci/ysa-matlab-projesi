<img width="1895" height="802" alt="image" src="https://github.com/user-attachments/assets/aa3c7b55-9762-4cf4-90aa-130a662d6d5c" />
# EEG Sinyallerinden Nöbet Tespiti: 1-D CNN (MATLAB)

Bu proje, Acharya ve arkadaşlarının (2018) önerdiği **13 katmanlı 1-D evrişimli sinir ağının (CNN)** MATLAB'da yeniden uygulanmasıdır. Model, ham EEG sinyallerini öznitelik çıkarmadan **normal**, **preictal** ve **nöbet** olarak üç sınıfa ayırır.

İzmir Bakırçay Üniversitesi, Elektrik-Elektronik Mühendisliği, EEM4039 Yapay Sinir Ağları dersi dönem projesi.
Naz Çiftci

## Makale

Acharya, U. R., Oh, S. L., Hagiwara, Y., Tan, J. H., & Adeli, H. (2018). *Deep convolutional neural network for the automated detection and diagnosis of seizure using EEG signals.* Computers in Biology and Medicine, 100, 270–278. 
https://doi.org/10.1016/j.compbiomed.2017.09.017 

## Veri

Bonn Üniversitesi EEG veri seti kullanılmıştır: Set B (normal), Set D (preictal), Set E (nöbet). Her kümede 100 sinyal; her sinyal 4097 örnek, 173,61 Hz, ≈23,6 s.

Veri bu depoya eklenmemiştir. İndirmek için:
- https://ukbonn.de/epileptologie/arbeitsgruppen/ag-lehnertz-neurophysik/downloads
- http://hdl.handle.net/10230/42894

`O.zip` (Set B), `F.zip` (Set D) ve `S.zip` (Set E) dosyalarını indirip proje klasöründe sırasıyla `Bonn/o`, `Bonn/f` ve `Bonn/s` klasörlerine çıkarın.

Kaynak: Andrzejak, R. G., Lehnertz, K., Mormann, F., Rieke, C., David, P., & Elger, C. E. (2001). Indications of nonlinear deterministic and finite-dimensional structures in time series of brain electrical activity: Dependence on recording region and brain state. *Physical Review E*, 64, 061907.


## Yöntem

- **Ön işleme:** Her sinyale ayrı z-score normalizasyonu
- **Mimari:** 5 evrişim (filtre 4-4-10-10-15, çekirdek 6-5-4-4-4) + 5 max-pooling + 3 tam bağlantılı katman (50-20-3), LeakyReLU, softmax; ≈96,2 bin parametre
- **Eğitim:** SGDM, öğrenme oranı 0,001, momentum 0,3, L2 = 0,7 / n, mini-yığın 3, 150 epoch, cross-entropy kaybı
- **Doğrulama:** Tabakalı 10-katlı çapraz doğrulama; her fold'da 189 eğitim / 81 validation / 30 test sinyali; en düşük validation kaybındaki ağ seçilir

## Dosyalar

 Dosya | Görevi 
`eeg_veri.m` : Veriyi okur, z-score uygular, 4097×1×1×300 biçimine getirir 
`eeg_ag.m` : Ağ mimarisini tanımlar 
`eeg_egit.m` : Eğitim ayarları ve `trainnet` ile eğitim 
`egit_10fold.m` : 10-katlı çapraz doğrulama; 10 ağı eğitip `modeller/` klasörüne kaydeder 
`degerlendir.m` : Karışıklık matrisi, sınıf metrikleri, makale ile karşılaştırma, grafikler 
`sunum.m` : Kayıtlı modellerle eğitim yapmadan test ve tahmin (demo) 

## Kullanım

MATLAB R2026b ve Deep Learning Toolbox gerekir. MATLAB'ın Current Folder'ı proje klasörü olmalıdır.

```matlab
egit_10fold     % 10 ağı eğitir ve kaydeder (~25–30 dk, CPU)
degerlendir     % sonuç tablolarını ve grafikleri üretir
sunum           % kayıtlı modellerle demo (bölüm bölüm çalıştırılabilir)
```

## Sonuçlar (10-katlı, 300 test sinyali)

 Ölçüt / Makale / Bu uygulama 
| Doğruluk (3 sınıf) | %88,67 | **%84,33** (253 / 300) |
| Duyarlılık (normal / anormal) | %95 | %94 |
| Özgüllük (normal / anormal) | %90 | %82 |

Fold doğrulukları %50 ile %96,67 arasında değişmektedir (standart sapma 13,06). Farkın büyük kısmı tek bir fold'dan (fold 3, %50) gelmektedir.
