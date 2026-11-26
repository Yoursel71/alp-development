# Başlarken

alpbahOS'u USB bellekten açıp diske kurmadan deneyebilir, beğenirsen grafik kurulum programıyla kurabilirsin.

::: tip Beta 0.9
En yeni test ISO'su **R53c** (26 Kasım 2026): [Internet Archive](https://archive.org/details/alpbahos-beta-0.9-r53c). Aynı ISO GitHub'da [ön sürüm](https://github.com/Yoursel71/alpbahOS/releases/tag/beta-0.9-r53c-20261126) olarak parçalar halinde de var. Kararlı sürüm henüz yok; kurmadan önce önemli verilerini yedekle.
:::

## ISO'yu indirme ve doğrulama

1. [Internet Archive sayfasından](https://archive.org/details/alpbahos-beta-0.9-r53c) `alpbahos-beta-0.9-2026-11-25-r53c.iso` dosyasını indir (6,3 GB, tek dosya; sayfada torrent bağlantısı da var).
2. Dosyayı doğrula. `sha256sum alpbahos-beta-0.9-2026-11-25-r53c.iso` çıktısı şu olmalı:
   `877465bc8102d0433d2322e64531558572b5a1d7c1be05ae4c1e2b2fce2c29bf`
   Windows'ta: `certutil -hashfile alpbahos-beta-0.9-2026-11-25-r53c.iso SHA256`.

GitHub'daki [ön sürümde](https://github.com/Yoursel71/alpbahOS/releases/tag/beta-0.9-r53c-20261126) ISO 1,9 GB'lık parçalar halindedir: bütün `.part` dosyalarını ve `birlestir` dosyalarını aynı klasöre indir, Windows'ta `birlestir.bat`, Linux'ta `birlestir.sh` çalıştır; birleştirip doğrular.

## Canlı USB hazırlama

ISO'yu [Ventoy](https://www.ventoy.net) ile (ISO'yu USB'ye kopyalaman yeterli) ya da KDE ISO Image Writer, Rufus gibi bir araçla USB'ye yaz. Ventoy dışındaki araçlar **USB'nin içeriğini siler**.

## USB'den açma

1. Secure Boot'u BIOS/UEFI ayarlarından kapat.
2. USB'yi tak, bilgisayarı yeniden başlat ve açılış menüsünden (üreticiye göre F12, F11, F8 veya Esc) USB'yi seç.
3. Canlı masaüstü açılır. Bu oturum iç diske yazmaz.

BIOS ve UEFI açılışı her turda sanal makinede, ayrıca gerçek bir bilgisayarda test edildi.

## Canlı oturumda neye bakmalı?

Ekran çözünürlüğünü, klavyeyi, sesi ve ağ bağlantısını kontrol et. Canlı oturumda yaptığın değişiklikler ve kaydettiğin dosyalar kapatınca silinir.

## Sonraki adım

Kurmaya karar verdiysen [Kurulum](/kurulum) sayfasına geç.

## USB açılmazsa

Secure Boot'un kapalı olduğunu ve açılış menüsünde doğru USB'yi seçtiğini kontrol et. Sorun sürerse cihaz modelini, BIOS/UEFI modunu ve ekrandaki mesajı [bildir](https://github.com/Yoursel71/alpbahOS/issues).
