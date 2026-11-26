# Başlarken

alpbahOS'un ilk sürümü, bilgisayarı USB'den başlatıp diske kurmadan masaüstünü denemeyi ve ardından grafik yükleyiciyle kurulumu hedefliyor.

::: warning Beta test sürümü
En yeni test ISO'su **R53c** (26 Kasım 2026), Internet Archive'da tek dosya olarak: <https://archive.org/details/alpbahos-beta-0.9-r53c>. Daha eski Beta 0.9 ISO'ları GitHub'da **ön sürüm** olarak duruyor: <https://github.com/Yoursel71/alpbahOS/releases>. Kararlı sürüm henüz yok; hata olabilir, önemli verilerini yedekle.
:::

## ISO'yu indirme ve doğrulama

1. R53c'yi Internet Archive sayfasından tek dosya olarak indir ([archive.org/details/alpbahos-beta-0.9-r53c](https://archive.org/details/alpbahos-beta-0.9-r53c)) ve `sha256sum` çıktısının `877465bc8102d0433d2322e64531558572b5a1d7c1be05ae4c1e2b2fce2c29bf` olduğunu kontrol et; birleştirme adımı gerekmez. GitHub'daki eski ön sürümler için: bütün `.part` dosyalarını ve `.sha256` dosyasını aynı klasöre indir (GitHub'ın dosya sınırı yüzünden ISO yaklaşık 1,9 GB'lık parçalara bölünür).
2. Parçaları birleştir: Windows'ta `birlestir.bat`, Linux'ta `cat alpbahos-*.iso.part* > alpbahos.iso`.
3. `sha256sum alpbahos.iso` çıktısının `.sha256` dosyasındaki değerle aynı olduğunu kontrol et.

## Canlı USB hazırlama

Doğruladığın ISO'yu güvenilir bir USB yazma aracıyla (örneğin Ventoy) yaz. USB'ye imaj yazmak **USB içeriğini siler**; önce doğru aygıtı seçtiğinden ve içindekileri yedeklediğinden emin ol.

## BIOS veya UEFI ile başlatma

1. Hazırlanan USB'yi tak ve bilgisayarı yeniden başlat.
2. Cihazının açılış menüsünü kullanarak USB aygıtını seç. Menü tuşu bilgisayar üreticisine göre değişir.
3. Canlı ortam açılırsa masaüstünü inceleyebilirsin. İç diske kurulum ayrı bir işlemdir.

BIOS ve UEFI açılışı sanal makinelerde denenmiştir. Bir UEFI gerçek bilgisayarda USB açılışı da test edilmiştir; donanımlar arasında sonuç değişebilir. Secure Boot şu anda desteklenmiyor; imzalama daha sonraki işlerden biridir.

## Sonraki adım

İç diske yüklemeyi düşünüyorsan önce [kurulum ve disk seçimi](/kurulum) bölümünü oku.

## Başlamadan önce kontrol listesi

- **Bilgisayarın mimarisini öğren:** Proje x86_64 bilgisayarları hedefler. Başka mimariler için destek belirtilmedi.
- **Dosyalarını yedekle:** Canlı ortamı yalnızca incelemek ile disk kurulumu farklı işlemlerdir; yine de kurulum düşünüyorsan yedeği önceden hazırla.
- **USB'deki verileri taşı:** İmaj yazma işlemi USB belleğin önceki içeriğini silebilir.
- **Güvenilir imajı bekle:** Resmî sürüm ve doğrulama yönergeleri yayımlanmadan üçüncü kişilerce paylaşılan test imajlarını resmî sürüm olarak kabul etme.

### ISO doğrulaması neden gerekir?

İmajın sağlama değerini resmî yayımlanan değerle karşılaştırmak, dosyanın aktarım sırasında değişip değişmediğini anlamaya yardımcı olur. ISO'lar henüz dijital imzayla gelmiyor; sağlama değerini bu sayfadan ve proje deposundan (README) al, başka yerlerde paylaşılan değerlere güvenme.

## Canlı ortamda neye bakabilirim?

Geliştirme hedefi, iç diskte değişiklik yapmadan Plasma masaüstünü inceleyebilmektir. Ekran çözünürlüğünü, klavyeni, fareyi ve varsa ağ bağlantısını kontrol etmek iyi bir başlangıçtır. Donanım farklılıkları nedeniyle bir özelliğin sanal makinede çalışması senin cihazında da çalışacağını göstermez.

::: tip Canlı oturum ve kalıcılık
Canlı oturumda yapılan kişisel değişikliklerin USB'de saklanıp saklanmayacağı bu dokümantasyonda doğrulanmadı. Önemli dosyalarının yalnızca canlı oturumda bulunan bir kopyasına güvenme.
:::

## USB açılmazsa

Önce cihazın açılış menüsünde doğru USB aygıtını seçtiğini kontrol et. Gerekirse üreticinin BIOS/UEFI yönergelerine bak. Secure Boot desteği henüz hazır olmadığından, test ortamındaki durum resmî sürüm duyurusunda ayrıca açıklanmalıdır. Sorunu bildirirken cihaz modelini, hangi açılış modunu kullandığını ve gördüğün hata mesajını kaydet; parola veya kişisel verileri paylaşma.
