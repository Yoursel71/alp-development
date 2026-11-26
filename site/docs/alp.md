# alp paket yöneticisi

`alp`, alpbahOS'un paket yöneticisidir. Sistem paketlerini kurar ve kaldırır; katalogda olmayan uygulamalar için Flathub'daki karşılığını önerir.

## Paket ara

```bash
alp search htop
```

## Paket kur

```bash
sudo alp install htop
```

Kurulumdan önce yapılacak işlemler gösterilir. Paket alp kataloğunda yoksa `alp install` aynı adlı Flathub uygulamasını önerir (örneğin `alp install steam`).

## Paket kaldır

```bash
sudo alp remove htop
```

## Güncellemeler

```bash
alp update
```

Sistem güncellemeleri ayrıca **alpbahOS Güncelleme** uygulamasından (ya da `alpbahos-update --check`) gelir. Bu güncellemeler imzalıdır ve sorun çıkarsa geri alınabilir (R52'den beri).

## NVIDIA sürücüsü

```bash
sudo alp install nvidia
```

## `apt` yazarsan

alpbahOS Debian tabanlı değildir. `apt install ...` yazarsan aynı işi yapan `alp` komutunu gösterir.

## Katalog ve güven

alp kataloğu imzalıdır: imzası tutmayan ya da değiştirilmiş bir katalog reddedilir. Paketler kum havuzunda (sandbox) derlenir.

## Flathub

Uygulamalar Flathub'dan gelir: `alp install <ad>` ya da doğrudan `flatpak install flathub <uygulama>`. Grafik bir uygulama mağazası henüz yok.

## Bir komut başarısız olursa

Hata metnini kaydet ve kullandığın sürümle birlikte [sorun bildiriminde](https://github.com/Yoursel71/alpbahOS/issues) paylaş; özel bilgileri çıkar.
