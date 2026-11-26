#!/usr/bin/env python3
"""Rebuilds website/index.html (Turkish landing page) for the current round. Run: python3 website/build-index.py

Content facts come from CURRENT.md and docs/verification/round-53-2026-11-25.md. Images: public/images/selected/screens/r53-*.webp
(QEMU, clean install of R53b, 2026-11-26). Video: public/video/alpbahos-r53-tanitim.mp4 (edited from the same session).
"""
from html import escape
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCR = 'public/images/selected/screens/'
RELEASES = 'https://github.com/Yoursel71/alpbahOS/releases'
IA = 'https://archive.org/details/alpbahos-beta-0.9-r53c'
SHA = '877465bc8102d0433d2322e64531558572b5a1d7c1be05ae4c1e2b2fce2c29bf'
REPO = 'https://github.com/Yoursel71/alpbahOS'

SHOTS = [  # file, small label, title, alt
    ('r53-02-hosgeldin', 'İLK AÇILIŞ', 'Hoş Geldin', 'Tema, görünüm ve görev çubuğu seçenekleri ile hızlı başlangıç kartları olan Hoş Geldin ekranı'),
    ('r53-03-giris-ekrani', 'BAŞLANGIÇ', 'Giriş ekranı', 'Saat, tarih ve kullanıcı seçimi olan alpbahOS giriş ekranı'),
    ('r53-04-baslat-menusu', 'MASAÜSTÜ', 'Başlat menüsü', 'Kategoriler ve sık kullanılan uygulamalarla başlat menüsü'),
    ('r53-05-dolphin-onizleme', 'DOSYALAR', 'Dosya önizlemeleri', 'Dolphin dosya yöneticisinde duvar kâğıdı önizlemeleri'),
    ('r53-06-terminal-fastfetch', 'TERMİNAL', 'Terminal', 'Konsole içinde alpbahOS logolu fastfetch sistem özeti'),
    ('r53-07-terminal-alp', 'PAKETLER', 'alp paket yöneticisi', 'Terminalde alp search komutu ve sonuçları'),
    ('r53-08-renkler', 'GÖRÜNÜM', 'Renk düzenleri', 'Sistem Ayarları içinde koyu ve açık renk düzenleri'),
    ('r53-09-sistem-bilgisi', 'SİSTEM', 'Sistem bilgisi', 'alpbahOS 0.9 Beta yazan Sistem Hakkında sayfası'),
    ('r53-10-kurulum-kullanici', 'KURULUM', 'Kullanıcı ve bilgisayar adı', 'Kurulum programında ad, kullanıcı adı, bilgisayar adı ve parola alanları'),
    ('r53-11-kurulum-suruculer', 'KURULUM', 'Sürücüler', 'Kurulum sırasında açık kaynak ve NVIDIA sürücü seçimi'),
    ('r53-12-kurulum-kopyalama', 'KURULUM', 'Dosyalar kopyalanıyor', 'Kurulum ilerleme çubuğu ve tanıtım ekranı'),
    ('r53-13-kurulum-bitti', 'KURULUM', 'Kurulum tamamlandı', 'Kurulumun bittiğini gösteren son ekran'),
]

FEATURES = [
    ('Türkçe hazır', 'Arayüz, klavye (Türkçe Q), saat dilimi ve tarih biçimi ilk açılışta Türkçe.'),
    ('Tanıdık düzen', 'Altta tek görev çubuğu ve başlat menüsü. Win+E, Alt+Tab gibi alışık olduğun kısayollar.'),
    ('alp paket yöneticisi', '<code>alp search</code>, <code>alp install</code>. alp’de olmayan uygulamalar Flathub’dan gelir.'),
    ('İmzalı güncellemeler', 'Sistem güncellemeleri imzalı gelir ve gerekirse geri alınabilir.'),
    ('Windows’un yanına kurulum', 'UEFI/GPT disklerde Windows’u silmeden yanına kur. İstersen disk şifreleme (LUKS).'),
    ('NVIDIA tek adımda', 'Kurulumda sürücü sayfasından seç ya da sonra <code>sudo alp install nvidia</code>.'),
    ('Bluetooth ses ve önizlemeler', 'Bluetooth hoparlör ve kulaklık, Dolphin’de resim ve belge önizlemeleri (R53).'),
    ('Bash ve öneriler', 'Terminal yazarken geçmişten soluk öneriler ve komut renklendirme gösterir (R53).'),
]


def shot(i, f, small, title, alt):
    src = SCR + f + '.webp'
    cls = 'shot feature' if i == 0 else 'shot'
    return (f'<button class="{cls}" data-full="{src}" data-caption="{escape(title)}"><div class="shot-image">'
            f'<img loading="lazy" src="{src}" alt="{escape(alt)}"></div><div class="shot-caption"><div>'
            f'<small>{i + 1:02d} / {small}</small><strong>{escape(title)}</strong></div><span>↗</span></div></button>')


def main():
    head = (HERE / 'index.html').read_text(encoding='utf-8')
    top = head[:head.index('<body>')]
    top = top.replace('alpbahOS, Türkçe bir Linux masaüstü projesi.',
                      'alpbahOS: okullar ve Windows’tan geçenler için Türkçe Linux masaüstü. Beta test sürümleri GitHub’da.')
    gallery = ''.join(shot(i, *s) for i, s in enumerate(SHOTS))
    features = ''.join(f'<div><span>{i + 1:02d}</span><div><h3>{t}</h3><p>{d}</p></div></div>' for i, (t, d) in enumerate(FEATURES))
    body = f'''<body><a class="skip" href="#icerik">İçeriğe geç</a>
<header class="header"><div class="header-inner"><a class="brand" href="#ust"><img src="public/images/selected/logo/alpbahOS-mark.svg" alt="" width="38" height="38"><span>alpbah<span>OS</span></span></a><nav aria-label="Ana menü"><a href="#video">Tanıtım</a><a href="#ozellikler">Özellikler</a><a href="#galeri">Ekran görüntüleri</a><a href="#indir">İndir</a><a href="#hakkinda">Proje</a></nav><div class="header-actions"><button id="theme" class="theme" type="button" aria-label="Açık temaya geç">☼</button><a class="github" href="{REPO}">GitHub <span>↗</span></a></div></div></header>
<main id="icerik"><section class="hero" id="ust"><div class="hero-inner"><div class="hero-copy"><div class="overline"><span class="status-dot"></span> BETA 0.9 <span class="divider">/</span> TÜRKÇE LINUX MASAÜSTÜ</div><h1>Bir bilgisayar.<br><span>Bir sürü olasılık.</span></h1><p>alpbahOS, okullar ve Windows’tan geçiş yapanlar için kaynak koddan geliştirilen Türkçe bir Linux masaüstü.</p><div class="actions"><a class="primary" href="#indir">Beta sürümü indir <span>↘</span></a><a class="secondary" href="#video">Tanıtımı izle <span>↘</span></a></div><div class="release-note"><span>i</span><p><strong>Beta test sürümü: R53c (26 Kasım 2026).</strong><br>Kararlı sürüm henüz yok; önemli verilerini yedekle.</p></div></div><div class="hero-window"><div class="window-title"><div class="window-dots"><i></i><i></i><i></i></div><span>alpbahOS — masaüstü</span><span class="window-right">● &nbsp; R53</span></div><img src="{SCR}r53-01-masaustu.webp" width="1280" height="800" alt="alpbahOS masaüstü: ortada parlayan alpbahOS logolu duvar kâğıdı, altta görev çubuğu"><div class="window-bottom"><span>GERÇEK MASAÜSTÜ GÖRÜNTÜSÜ (QEMU)</span><span>26.11.2026</span></div></div></div><div class="hero-index"><span>BAŞLANGIÇ</span><span>↓ KEŞFETMEK İÇİN KAYDIR</span></div></section>
<section class="overview wrap" id="video"><div class="section-label"><span>01</span> TANITIM</div><div class="video-grid"><div><h2>100 saniyede<br><span>alpbahOS.</span></h2><p>Açılış, giriş, Hoş Geldin, başlat menüsü, terminal, dosya önizlemeleri ve kurulum. Görüntüler R53’ün sanal makinedeki temiz kurulumundan, hızlandırma yok.</p></div><video class="tanitim" controls preload="none" playsinline poster="public/video/alpbahos-r53-tanitim-kapak.webp"><source src="public/video/alpbahos-r53-tanitim.mp4" type="video/mp4">Tarayıcın videoyu oynatamıyor. <a href="public/video/alpbahos-r53-tanitim.mp4">Videoyu indir</a>.</video></div></section>
<section class="overview wrap" id="ozellikler"><div class="section-label"><span>02</span> NELER VAR</div><div class="overview-grid"><div><h2>Tanıdık bir düzen.<br><span>Kendine ait bir yer.</span></h2><p>KDE Plasma üzerine kurulu, Türkçe başlayan ve Windows alışkanlıklarını koruyan bir masaüstü.</p></div><div class="details features">{features}</div></div></section>
<section class="showcase" id="galeri"><div class="wrap"><div class="section-label"><span>03</span> EKRAN GÖRÜNTÜLERİ</div><div class="showcase-heading"><div><h2>İçeriye bir bakış.</h2><p>R53 temiz kurulumundan (QEMU). Büyütmek için bir görsele dokun.</p></div><span class="index-label">ALPBAHOS / {len(SHOTS):02d} GÖRSEL</span></div><div class="gallery">{gallery}</div></div></section>
<section class="about wrap" id="indir"><div class="section-label"><span>04</span> İNDİR</div><div class="about-grid"><h2>Beta sürümü<br><span>dene.</span></h2><div><ol class="steps"><li>R53c ISO’sunu <a class="text-link" href="{IA}">Internet Archive</a>’dan tek dosya olarak indir (6,3 GB; sayfada torrent bağlantısı da var).</li><li>Dosyayı doğrula: <code>sha256sum</code> çıktısı <code class="sha">{SHA}</code> olmalı.</li><li>Daha eski sürümler GitHub’daki <a class="text-link" href="{RELEASES}">ön sürümlerde</a>, 1,9 GB’lık parçalar halinde.</li><li>Ventoy ya da bir USB yazma aracıyla USB belleğe yaz, bilgisayarı USB’den başlat. Secure Boot kapalı olmalı.</li><li>Masaüstündeki <strong>alpbahOS’u Kur</strong> simgesiyle kurulumu başlat. Başlamadan önce verilerini yedekle.</li></ol><p>Bu bir <strong>beta</strong>: hatalar olabilir. Bilinen eksikler ve test kayıtları GitHub’daki belgelerde.</p></div></div></section>
<section class="about wrap" id="hakkinda"><div class="section-label"><span>05</span> PROJE HAKKINDA</div><div class="about-grid"><h2>Kaynak koddan<br><span>başlayan bir yol.</span></h2><div><p>alpbahOS, Linux From Scratch temeli üzerine inşa edilen bir masaüstü Linux projesidir. KDE Plasma (Wayland) ve projenin kendi paket yöneticisi <code>alp</code> etrafında geliştiriliyor.</p><p>Her test turu sanal makinede BIOS ve UEFI kurulumlarıyla denenir. Beta sürümleri gerçek bir bilgisayarda da (Ryzen 7 5700, RTX 5060) kuruldu ve günlük kullanımda; Wi-Fi ve Secure Boot henüz doğrulanmadı.</p><a class="text-link" href="{REPO}">Kaynak kodunu incele <span>↗</span></a></div></div></section>
<section class="contact" id="iletisim"><div class="wrap contact-inner"><div><div class="section-label"><span>06</span> İLETİŞİM</div><h2>Projeye yakından bak.</h2><p>Gelişmeleri takip et, bir sorun bildir veya katkıda bulun.</p></div><a class="primary" href="{REPO}/issues">GitHub’da sorun bildir <span>↗</span></a></div></section></main><footer class="footer wrap"><a class="brand" href="#ust"><img src="public/images/selected/logo/alpbahOS-mark.svg" alt="" width="34" height="34"><span>alpbah<span>OS</span></span></a><span>Kaynak koddan geliştirilen bir Linux masaüstü. Kod GPL-3.0.</span><a href="#ust">Başa dön ↑</a></footer>
<dialog id="lightbox" aria-label="Görsel görüntüleyici"><div class="lightbox-top"><span id="caption"></span><button id="close" type="button" aria-label="Görseli kapat">Kapat ✕</button></div><img id="large-image" alt=""><p>Çıkmak için Esc tuşuna basabilirsin.</p></dialog></body></html>
'''
    (HERE / 'index.html').write_text(top + body, encoding='utf-8')
    print('index.html yazıldı:', len(top + body), 'bayt,', len(SHOTS), 'görsel')


if __name__ == '__main__':
    main()
