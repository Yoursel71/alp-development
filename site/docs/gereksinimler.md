# Sistem gereksinimleri

## Önerilen

- **İşlemci:** 64 bit x86 (x86_64) işlemci.
- **Bellek:** 4 GiB RAM veya fazlası. 4 GiB'lık sanal makinede masaüstü boştayken yaklaşık 900 MiB kullanıyor; tarayıcı ve büyük belgeler daha fazla ister.
- **USB bellek:** en az 8 GB (ISO 6,3 GB).
- **Açılış:** BIOS veya UEFI. Secure Boot kapalı olmalı.

## Ekran kartı

- **Intel ve AMD:** açık kaynak sürücülerle hazır gelir.
- **NVIDIA:** `sudo alp install nvidia` ile ya da kurulumdaki sürücü sayfasından kapalı kaynak sürücü kurulur. RTX 5060 ile gerçek bilgisayarda Plasma Wayland ve oyunlar çalışıyor.

## Ağ

Kablolu ağ gerçek bilgisayarda çalışıyor. NetworkManager ve kablosuz ağ bileşenleri sistemde var; gerçek bir Wi-Fi kartıyla test kaydı henüz yok.

## Okul bilgisayarları için

Birden çok kullanıcı hesabı, oturum kilidi ve Türkçe arayüz hazır gelir. Bir laboratuvara kurmadan önce bir bilgisayarda kendi ağın ve çevre birimlerinle denemen iyi olur.
