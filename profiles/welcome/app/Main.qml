// alpbahOS Hoş Geldin (WELCOME-01, D121; design 4 "Başlangıç merkezi", WELCOME-02, D177).
// WELCOME-03 (owner 2026-11-27): a step-by-step first-start guide for people coming from Windows:
//   Hoş geldin → Görünüm (wallpaper, light/dark, taskbar Windows-style or classic, Solid/Glass) → Güncelleme
//   (check and install the signed system update) → Uygulamalar (popular apps, one click, from Flathub through alp)
//   → Windows'tan geçiş (what replaces what) → Sistem turu (screenshots of the desktop, menu, Dolphin, settings,
//   terminal, updates) → Hazır (quick settings tiles). Long jobs run in the C++ backend (baslat/isSatiri/isBitti).
import QtQuick
import QtQuick.Window

Window {
    id: win
    required property var backend
    width: 960; height: 720
    minimumWidth: 960; maximumWidth: 960
    minimumHeight: 720; maximumHeight: 720
    visible: true
    title: "Hoş Geldin"
    color: "#11171c"

    Mantik { id: m; backend: win.backend }
    property string ad: win.backend.kullanici()
    readonly property string ikonlar: "file:///usr/share/icons/breeze-dark/"
    readonly property string yazi: "Inter Variable"
    readonly property var adimlar: ["Hoş geldin", "Görünüm", "Güncelleme", "Uygulamalar", "Windows'tan geçiş",
                                    "Sistem turu", "Hazır"]
    property int sayfa: 0

    // ---- job state (update, apps) ----
    property string gDurum: "bekliyor"       // bekliyor, denetleniyor, guncel, var, kuruluyor, kuruldu, hata
    property string gMetin: ""
    property var kurulu: win.backend.kuruluFlatpaklar()
    property var secili: ({})
    property var uDurum: ({})                // id -> "kuruluyor" | "tamam" | "hata"
    property bool uMesgul: false

    Connections {
        target: win.backend
        function onIsSatiri(is, satir) {
            if (is === "uygulama-kur") {
                var p = satir.split(" ");
                if (p.length === 2 && (p[0] === "BASLA" || p[0] === "TAMAM" || p[0] === "HATA")) {
                    var d = Object.assign({}, win.uDurum);
                    d[p[1]] = p[0] === "BASLA" ? "kuruluyor" : (p[0] === "TAMAM" ? "tamam" : "hata");
                    win.uDurum = d;
                }
            } else if (is === "guncelleme-kur") {
                win.gMetin = satir;
            }
        }
        function onIsBitti(is, kod, cikti) {
            if (is === "guncelleme-denetle") {
                if (kod !== 0) { win.gDurum = "hata"; win.gMetin = "Denetlenemedi. İnternet bağlantısını kontrol edin."; }
                else if (cikti.indexOf("Sistem güncel") === 0) { win.gDurum = "guncel"; win.gMetin = cikti.split("\n")[0]; }
                else { win.gDurum = "var"; win.gMetin = cikti; }
            } else if (is === "guncelleme-kur") {
                if (kod === 0) { win.gDurum = "kuruldu"; win.gMetin = "Güncelleme kuruldu. Turu bitirince oturumu kapatıp açın."; }
                else { win.gDurum = "var"; win.gMetin = kod === 126 || kod === 127 ? "Parola girilmedi; tekrar deneyebilirsiniz."
                                                                                  : "Kurulamadı: " + cikti.split("\n").slice(-1)[0]; }
            } else if (is === "uygulama-kur") {
                win.uMesgul = false;
                win.kurulu = win.backend.kuruluFlatpaklar();
                win.secili = ({});
            }
        }
    }

    function ileri() {
        if (sayfa === 1) {
            m.mesaj = m.uygulaGorunum();
            if (m.mesaj !== "") return;
        }
        if (sayfa < adimlar.length - 1) sayfa++;
        else bitir();
    }
    function bitir() { m.gec(); }   // the look was applied on the Görünüm page; this only writes the marker and quits
    onSayfaChanged: if (sayfa === 2 && gDurum === "bekliyor") { gDurum = "denetleniyor"; backend.baslat("guncelleme-denetle", []); }

    // ---- left: steps ----
    Rectangle {
        id: yan
        width: 220; height: parent.height
        color: "#0d1317"
        Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: "#29404f" }
        Column {
            x: 24; y: 28; spacing: 6
            Image {
                source: "mark.png"   // LOGO-ICON-02: the app icon tile (branding/icons/hicolor/128x128/apps/alpbahos.png)
                width: 48; height: 48
                smooth: true; mipmap: true
            }
            Text {
                textFormat: Text.StyledText
                text: "alpbah<font color=\"#00aeef\">OS</font>"
                color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 20; font.bold: true
            }
            Item { width: 1; height: 22 }
            Repeater {
                model: win.adimlar
                Rectangle {
                    id: adim
                    required property int index
                    required property string modelData
                    width: 176; height: 38; radius: 9
                    color: win.sayfa === index ? "#16313f" : (am.containsMouse ? "#121d24" : "transparent")
                    Rectangle {
                        x: 12; anchors.verticalCenter: parent.verticalCenter
                        width: 22; height: 22; radius: 11
                        color: win.sayfa > adim.index ? "#00aeef" : "transparent"
                        border.width: 2; border.color: win.sayfa >= adim.index ? "#00aeef" : "#3a5262"
                        Text {
                            anchors.centerIn: parent
                            text: win.sayfa > adim.index ? "✓" : (adim.index + 1)
                            color: win.sayfa > adim.index ? "#0b1014" : "#d4e0e8"
                            font.family: win.yazi; font.pixelSize: 11; font.bold: true
                        }
                    }
                    Text {
                        x: 44; anchors.verticalCenter: parent.verticalCenter
                        text: adim.modelData
                        color: win.sayfa === adim.index ? "#f4f8fb" : "#a9bac6"
                        font.family: win.yazi; font.pixelSize: 14
                        font.weight: win.sayfa === adim.index ? Font.DemiBold : Font.Normal
                    }
                    MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: if (adim.index !== 1 || win.sayfa !== 1) win.sayfa = adim.index }
                }
            }
        }
    }

    // ---- right: pages ----
    Item {
        id: icerik
        anchors.left: yan.right; anchors.right: parent.right
        anchors.top: parent.top; anchors.bottom: alt.top
        clip: true

        // 0. Hoş geldin
        Item {
            anchors.fill: parent; visible: win.sayfa === 0
            Image {
                width: parent.width; height: 250
                source: m.buyukResim(m.tema); fillMode: Image.PreserveAspectCrop
                verticalAlignment: Image.AlignTop; asynchronous: true; sourceSize.width: 740
            }
            Rectangle {
                width: parent.width; height: 250
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#330b1014" }
                    GradientStop { position: 1.0; color: "#ff11171c" }
                }
            }
            Column {
                x: 40; y: 270; width: parent.width - 80; spacing: 12
                Text {
                    text: win.ad !== "" ? "Merhaba, " + win.ad + "!" : "Merhaba!"
                    color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 34; font.bold: true
                }
                Text {
                    width: parent.width; wrapMode: Text.WordWrap
                    text: "alpbahOS'a hoş geldin. Birkaç adımda bilgisayarını hazırlayalım: görünümü seç, sistemi güncelle, "
                          + "sık kullanılan uygulamaları tek tıkla kur ve Windows'taki alışkanlıklarının burada nerede "
                          + "olduğunu gör. Toplam birkaç dakika sürer; istediğin adımı atlayabilirsin."
                    color: "#d4e0e8"; font.family: win.yazi; font.pixelSize: 15; lineHeight: 1.25
                }
                Item { width: 1; height: 8 }
                Repeater {
                    model: ["Görünüm: duvar kâğıdı, açık/koyu tema, Windows tarzı görev çubuğu",
                            "Güncelleme: en son düzeltmeler (internet gerekir)",
                            "Uygulamalar: Discord, Spotify, Chrome, Steam ve daha fazlası",
                            "Windows'tan geçiş ve sistem turu: neyin nerede olduğu"]
                    Text { required property string modelData; text: "•  " + modelData; color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 14 }
                }
            }
        }

        // 1. Görünüm
        Item {
            anchors.fill: parent; anchors.margins: 36; visible: win.sayfa === 1
            Text { id: g1; text: "Görünüm"; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 24; font.bold: true }
            Text { id: g2; anchors.top: g1.bottom; anchors.topMargin: 6; text: "Seçimlerin İleri'ye basınca uygulanır; sonra Ayarlar'dan değiştirebilirsin."
                   color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 13 }
            Image {
                id: onizle
                anchors.top: g2.bottom; anchors.topMargin: 16
                width: parent.width; height: 170
                source: m.buyukResim(m.tema); fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 700
                Rectangle { anchors.fill: parent; color: "transparent"; border.color: "#29404f"; radius: 4 }
            }
            Grid {
                anchors.top: onizle.bottom; anchors.topMargin: 18
                width: parent.width; columns: 2; columnSpacing: 22; rowSpacing: 14
                Repeater {
                    model: 4
                    Column {
                        id: sec
                        required property int index
                        width: (parent.width - 22) / 2; spacing: 6
                        Text { text: ["Duvar kâğıdı", "Renk", "Görev çubuğu", "Pencere görünümü"][sec.index]; color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 13 }
                        Segment {
                            width: parent.width
                            onEk: ["tema", "renk", "cubuk", "gorunum"][sec.index]
                            secilen: [m.tema, m.renk, m.cubuk, m.gorunum][sec.index]
                            secenekler: [
                                [{ deger: "alpbahos", baslik: "alpbahOS" }, { deger: "ataturk", baslik: "Atatürk" }],
                                [{ deger: "koyu", baslik: "Koyu" }, { deger: "acik", baslik: "Açık" }],
                                [{ deger: "orta", baslik: "Windows tarzı (ortada)" }, { deger: "sol", baslik: "Klasik (solda)" }],
                                [{ deger: "solid", baslik: "Solid" }, { deger: "glass", baslik: "Glass", etkin: m.glassOk }]
                            ][sec.index]
                            onSecildi: (d) => {
                                if (sec.index === 0) m.tema = d;
                                else if (sec.index === 1) m.renk = d;
                                else if (sec.index === 2) m.cubuk = d;
                                else m.gorunumSec(d);
                            }
                        }
                    }
                }
            }
        }

        // 2. Güncelleme
        Item {
            anchors.fill: parent; anchors.margins: 36; visible: win.sayfa === 2
            Column {
                width: parent.width; spacing: 14
                Text { text: "Sistem güncellemesi"; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 24; font.bold: true }
                Text {
                    width: parent.width; wrapMode: Text.WordWrap
                    text: "alpbahOS düzeltmeleri ve yeni özellikleri imzalı güncellemelerle gelir. İlk iş güncellemek iyi olur. "
                          + "Bundan sonra yeni bir güncelleme çıkınca oturum açtığında bildirim gelir."
                    color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 14; lineHeight: 1.2
                }
                Rectangle {
                    width: parent.width; height: 230; radius: 12
                    color: "#16232d"; border.color: "#29404f"
                    Column {
                        anchors.fill: parent; anchors.margins: 20; spacing: 10
                        Text {
                            text: ({ bekliyor: "…", denetleniyor: "Denetleniyor…", guncel: "✓ Sistem güncel",
                                     var: "Yeni güncelleme var", kuruluyor: "Kuruluyor…", kuruldu: "✓ Güncellendi",
                                     hata: "Denetlenemedi" })[win.gDurum]
                            color: win.gDurum === "guncel" || win.gDurum === "kuruldu" ? "#5fd38d" : (win.gDurum === "hata" ? "#ffc45d" : "#f4f8fb")
                            font.family: win.yazi; font.pixelSize: 18; font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width; height: 140; clip: true; wrapMode: Text.WordWrap
                            text: win.gMetin; color: "#d4e0e8"; font.family: win.yazi; font.pixelSize: 13
                        }
                    }
                }
                Row {
                    spacing: 12
                    Dugme { label: "Şimdi güncelle"; filled: true; visible: win.gDurum === "var"
                            onActivated: { win.gDurum = "kuruluyor"; win.gMetin = "Yönetici parolası istenecek…"; win.backend.baslat("guncelleme-kur", []); } }
                    Dugme { label: "Tekrar denetle"; visible: win.gDurum === "hata" || win.gDurum === "guncel"
                            onActivated: { win.gDurum = "denetleniyor"; win.gMetin = ""; win.backend.baslat("guncelleme-denetle", []); } }
                }
            }
        }

        // 3. Uygulamalar
        Item {
            anchors.fill: parent; anchors.margins: 30; visible: win.sayfa === 3
            Text { id: u1; text: "Popüler uygulamalar"; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 24; font.bold: true }
            Text { id: u2; anchors.top: u1.bottom; anchors.topMargin: 4; width: parent.width; wrapMode: Text.WordWrap
                   text: "İstediklerini seç ve kur; Flathub'dan gelir, internet gerekir. Firefox, LibreOffice ve VLC zaten kurulu."
                   color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 13 }
            Grid {
                id: ugrid
                anchors.top: u2.bottom; anchors.topMargin: 14
                width: parent.width; columns: 3; spacing: 10
                Repeater {
                    model: [
                        { id: "com.discordapp.Discord", ad: "Discord", tur: "Sohbet ve sesli görüşme" },
                        { id: "org.telegram.desktop", ad: "Telegram", tur: "Mesajlaşma" },
                        { id: "com.rtosta.zapzap", ad: "WhatsApp (ZapZap)", tur: "WhatsApp masaüstü" },
                        { id: "com.spotify.Client", ad: "Spotify", tur: "Müzik" },
                        { id: "com.obsproject.Studio", ad: "OBS Studio", tur: "Ekran kaydı ve yayın" },
                        { id: "com.google.Chrome", ad: "Google Chrome", tur: "Tarayıcı" },
                        { id: "com.opera.Opera", ad: "Opera", tur: "Tarayıcı" },
                        { id: "com.brave.Browser", ad: "Brave", tur: "Tarayıcı" },
                        { id: "com.valvesoftware.Steam", ad: "Steam", tur: "Oyunlar (Proton ile Windows oyunları)" },
                        { id: "com.heroicgameslauncher.hgl", ad: "Heroic", tur: "Epic ve GOG oyunları" },
                        { id: "net.lutris.Lutris", ad: "Lutris", tur: "Battle.net, EA, Ubisoft" },
                        { id: "org.prismlauncher.PrismLauncher", ad: "Prism Launcher", tur: "Minecraft" },
                        { id: "org.videolan.VLC", ad: "VLC (Flathub)", tur: "Video oynatıcı; sistemde de var" }
                    ]
                    Rectangle {
                        id: kart
                        required property var modelData
                        required property int index
                        readonly property bool kur: win.kurulu.indexOf(modelData.id) >= 0
                        readonly property bool sec: win.secili[modelData.id] === true
                        readonly property string dur: win.uDurum[modelData.id] || ""
                        width: (ugrid.width - 20) / 3; height: 58; radius: 10
                        color: sec ? "#16313f" : (km.containsMouse ? "#1d2c38" : "#16232d")
                        border.width: sec ? 2 : 1; border.color: sec ? "#00aeef" : "#29404f"
                        opacity: kur ? 0.6 : 1
                        Rectangle {   // letter badge: the apps' own icons exist only after they are installed
                            id: ki; x: 12; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 32; radius: 8
                            color: ["#5865f2", "#2aabee", "#25d366", "#1db954", "#7b3fbf", "#4285f4", "#ff1b2d",
                                    "#fb542b", "#1b2838", "#3a7bd5", "#ff9800", "#6dbd45", "#ff8800"][kart.index % 13]
                            Text { anchors.centerIn: parent; text: kart.modelData.ad.charAt(0); color: "white"
                                   font.family: win.yazi; font.pixelSize: 16; font.bold: true }
                        }
                        Column {
                            anchors.left: ki.right; anchors.leftMargin: 10; anchors.right: parent.right; anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter; spacing: 2
                            Text { width: parent.width; text: kart.modelData.ad; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
                            Text { width: parent.width; elide: Text.ElideRight; font.family: win.yazi; font.pixelSize: 11
                                   text: kart.kur || kart.dur === "tamam" ? "✓ Kurulu" : (kart.dur === "kuruluyor" ? "Kuruluyor…" : (kart.dur === "hata" ? "Kurulamadı" : kart.modelData.tur))
                                   color: kart.kur || kart.dur === "tamam" ? "#5fd38d" : (kart.dur === "hata" ? "#ffc45d" : "#a9bac6") }
                        }
                        MouseArea {
                            id: km; anchors.fill: parent; hoverEnabled: true
                            enabled: !kart.kur && !win.uMesgul
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: { var s = Object.assign({}, win.secili); s[kart.modelData.id] = !kart.sec; win.secili = s; }
                        }
                    }
                }
            }
            Row {
                anchors.top: ugrid.bottom; anchors.topMargin: 14; spacing: 14
                readonly property var liste: Object.keys(win.secili).filter(function (k) { return win.secili[k]; })
                Dugme {
                    id: kurBtn
                    filled: true; enabled: parent.liste.length > 0 && !win.uMesgul
                    label: win.uMesgul ? "Kuruluyor…" : "Seçilenleri kur (" + parent.liste.length + ")"
                    onActivated: { win.uMesgul = true; win.backend.baslat("uygulama-kur", parent.liste); }
                }
                Text { anchors.verticalCenter: kurBtn.verticalCenter; width: 420; wrapMode: Text.WordWrap
                       text: win.uMesgul ? "Uygulamalar sırayla iniyor; bir uygulama birkaç dakika sürebilir. Bu sırada sonraki adımlara geçebilirsin."
                                        : "Yönetici parolası bir kez sorulur."
                       color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 12 }
            }
        }

        // 4. Windows'tan geçiş
        Item {
            anchors.fill: parent; anchors.margins: 30; visible: win.sayfa === 4
            Text { id: w1; text: "Windows'tan geliyorsan"; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 24; font.bold: true }
            Text { id: w2; anchors.top: w1.bottom; anchors.topMargin: 4; text: "Alıştığın şeylerin alpbahOS'taki karşılığı:"
                   color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 13 }
            Grid {
                anchors.top: w2.bottom; anchors.topMargin: 14
                width: parent.width; columns: 2; spacing: 10
                Repeater {
                    model: [
                        ["Program kurmak (.exe)", "Uygulamalar adımı ya da terminalde: alp install <ad>. Bir .exe'ye çift tıklarsan Linux sürümü önerilir, yoksa Wine ile açılır."],
                        ["Dosya Gezgini (Win+E)", "Dolphin. Win+E aynı çalışır; Windows diskin de solda görünür."],
                        ["Görev Yöneticisi", "Ctrl+Shift+Esc → Sistem Monitörü. Donan bir pencereyi oradan kapatabilirsin."],
                        ["Ekran alıntısı (Win+Shift+S)", "Aynı kısayol. Görüntü panoya kopyalanır (Ctrl+V) ve Resimler'e kaydedilir."],
                        ["Pano geçmişi (Win+V)", "Aynı kısayol: son kopyaladıkların listelenir."],
                        ["Office (Word, Excel)", "LibreOffice kurulu; .docx, .xlsx, .pptx dosyalarını açar ve kaydeder."],
                        ["Oyunlar", "Steam (Proton ile çoğu Windows oyunu çalışır), Epic/GOG için Heroic. Görev çubuğundaki Oyun Modu performansı artırır."],
                        ["Ayarlar (Win+I)", "Sistem Ayarları; bir sorun olursa menüde Sistem Kontrolü."],
                        ["Windows Update", "alpbahOS Güncelleme: yeni güncelleme olunca bildirim gelir."],
                        ["Komut İstemi", "Konsole (terminal). Komutları bilmen gerekmez; her şey menüden de yapılır."]
                    ]
                    Rectangle {
                        id: wk
                        required property var modelData
                        width: (parent.width - 10) / 2; height: 84; radius: 10
                        color: "#16232d"; border.color: "#29404f"
                        Column {
                            anchors.fill: parent; anchors.margins: 12; spacing: 3
                            Text { text: wk.modelData[0]; color: "#54d6ff"; font.family: win.yazi; font.pixelSize: 13; font.weight: Font.DemiBold }
                            Text { width: parent.width; wrapMode: Text.WordWrap; maximumLineCount: 3; elide: Text.ElideRight
                                   text: wk.modelData[1]; color: "#d4e0e8"; font.family: win.yazi; font.pixelSize: 12 }
                        }
                    }
                }
            }
        }

        // 5. Sistem turu
        Item {
            id: tur
            anchors.fill: parent; anchors.margins: 30; visible: win.sayfa === 5
            property int i: 0
            readonly property var slaytlar: [
                { r: "masaustu", b: "Masaüstü ve görev çubuğu", t: "Alttaki çubukta solda başlat menüsü, ortada sabitlenmiş ve açık uygulamalar, sağda ses, ağ, pil ve saat var. Bir uygulamayı çubuğa sabitlemek için simgesine sağ tıkla.", a: "" },
                { r: "menu", b: "Başlat menüsü", t: "Sol alttaki alpbahOS simgesi ya da Win tuşu. Yazmaya başlarsan arar: uygulama, ayar, dosya. Kapat, yeniden başlat ve oturum kapat da burada.", a: "" },
                { r: "dolphin", b: "Dosyalar (Dolphin)", t: "Belgeler, İndirilenler, Resimler solda. USB bellek ve Windows diski takınca burada görünür. Telefonunu USB ile bağlayıp 'Dosya aktarımı' seçersen o da açılır.", a: "dolphin" },
                { r: "ayarlar", b: "Sistem Ayarları", t: "Ekran, ses, Wi-Fi, Bluetooth, duvar kâğıdı, kısayollar... Win+I ile açılır. Aradığını üstteki arama kutusuna yaz.", a: "ayarlar" },
                { r: "terminal", b: "alp ve terminal", t: "İstersen terminalden de program kurabilirsin: alp ara spotify, alp kur spotify. Sorun olursa 'alp kontrol' sistemi denetler ve çözümü söyler.", a: "terminal" },
                { r: "guncelleme", b: "Güncellemeler ve Sistem Kontrolü", t: "Yeni güncelleme çıkınca oturum açtığında bildirim gelir; tek tıkla kurulur. Menüdeki Sistem Kontrolü sürücü, ses, internet ve diski denetler.", a: "kontrol" }
            ]
            Text { id: t1; text: "Sistem turu"; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 24; font.bold: true }
            Text { anchors.right: parent.right; anchors.verticalCenter: t1.verticalCenter
                   text: (tur.i + 1) + " / " + tur.slaytlar.length; color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 13 }
            Rectangle {
                id: resimKutu
                anchors.top: t1.bottom; anchors.topMargin: 14; anchors.horizontalCenter: parent.horizontalCenter
                width: 560; height: 300; radius: 8; color: "#0b1014"; border.color: "#29404f"; clip: true
                Image { anchors.fill: parent; anchors.margins: 1; source: "tur/" + tur.slaytlar[tur.i].r + ".jpg"; fillMode: Image.PreserveAspectFit; smooth: true }
            }
            Text { id: tb; anchors.top: resimKutu.bottom; anchors.topMargin: 14; width: parent.width
                   text: tur.slaytlar[tur.i].b; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 17; font.weight: Font.DemiBold }
            Text { id: tt; anchors.top: tb.bottom; anchors.topMargin: 6; width: parent.width; wrapMode: Text.WordWrap
                   text: tur.slaytlar[tur.i].t; color: "#d4e0e8"; font.family: win.yazi; font.pixelSize: 13; lineHeight: 1.2 }
            Row {
                anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; spacing: 12
                Dugme { label: "‹ Önceki"; enabled: tur.i > 0; onActivated: tur.i-- }
                Dugme { label: "Aç ve dene"; visible: tur.slaytlar[tur.i].a !== ""; onActivated: m.ac(tur.slaytlar[tur.i].a) }
                Dugme { label: "Sonraki ›"; enabled: tur.i < tur.slaytlar.length - 1; onActivated: tur.i++ }
            }
        }

        // 6. Hazır
        Item {
            anchors.fill: parent; anchors.margins: 30; visible: win.sayfa === 6
            Text { id: h1; text: "Hazırsın!"; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 26; font.bold: true }
            Text { id: h2; anchors.top: h1.bottom; anchors.topMargin: 6; width: parent.width; wrapMode: Text.WordWrap
                   text: "Bu pencereyi istediğin zaman menüden 'Hoş Geldin' ile tekrar açabilirsin. Sık gereken ayarlar:"
                   color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 13 }
            Grid {
                anchors.top: h2.bottom; anchors.topMargin: 16
                width: parent.width; columns: 2; spacing: 12
                Repeater {
                    model: [
                        { id: "ag", baslik: "İnternet ve Wi‑Fi", metin: "Ağa bağlan", ikon: "preferences/32/preferences-system-network.svg" },
                        { id: "ekran", baslik: "Ekran", metin: "Çözünürlük ve ölçek", ikon: "preferences/32/preferences-desktop-display.svg" },
                        { id: "ses", baslik: "Ses", metin: "Hoparlör ve mikrofon", ikon: "preferences/32/preferences-desktop-sound.svg" },
                        { id: "yazici", baslik: "Yazıcı", metin: "Yazıcı ekle veya ağda bul", ikon: "preferences/32/preferences-devices-printer.svg" },
                        { id: "kisayol", baslik: "Kısayollar", metin: "Win+E, Win+Shift+S ve diğerleri", ikon: "devices/64/input-keyboard.svg" },
                        { id: "kontrol", baslik: "Sistem Kontrolü", metin: "Sürücü, ses, internet, disk", ikon: "apps/48/utilities-system-monitor.svg" },
                        { id: "oyunmodu", baslik: "Oyun Modu", metin: "Aç/kapat (Meta+Alt+G)", ikon: "devices/64/input-gaming.svg" },
                        { id: "bilgi", baslik: "Bu bilgisayar", metin: "Donanım ve sistem bilgisi", ikon: "actions/32/help-about.svg" }
                    ]
                    Rectangle {
                        id: hk
                        required property var modelData
                        width: (parent.width - 12) / 2; height: 60; radius: 11
                        color: hm.containsMouse ? "#1d2c38" : "#16232d"; border.color: "#29404f"
                        Image { id: hi; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 30; height: 30
                                source: win.ikonlar + hk.modelData.ikon; sourceSize.width: 60; sourceSize.height: 60 }
                        Column {
                            anchors.left: hi.right; anchors.leftMargin: 12; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                            Text { text: hk.modelData.baslik; color: "#f4f8fb"; font.family: win.yazi; font.pixelSize: 14; font.weight: Font.DemiBold }
                            Text { text: hk.modelData.metin; color: "#a9bac6"; font.family: win.yazi; font.pixelSize: 12 }
                        }
                        Text { anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
                               text: "›"; color: "#54d6ff"; font.pixelSize: 22 }
                        MouseArea { id: hm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: m.ac(hk.modelData.id) }
                    }
                }
            }
        }
    }

    // ---- bottom bar ----
    Rectangle {
        id: alt
        anchors.left: yan.right; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: 76; color: "#11171c"
        Rectangle { width: parent.width; height: 1; color: "#29404f" }
        Dugme {
            objectName: "gec"
            anchors.left: parent.left; anchors.leftMargin: 30; anchors.verticalCenter: parent.verticalCenter
            label: "Şimdilik geç"; visible: win.sayfa < win.adimlar.length - 1
            enabled: !m.mesgul
            onActivated: m.gec()
        }
        Text {
            objectName: "mesaj"
            anchors.centerIn: parent; width: 240
            horizontalAlignment: Text.AlignHCenter
            text: m.mesaj; color: "#ffc45d"
            font.family: win.yazi; font.pixelSize: 12
            wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 30; anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            Dugme { label: "Geri"; visible: win.sayfa > 0; enabled: !m.mesgul; onActivated: win.sayfa-- }
            Dugme {
                objectName: "uygula"
                filled: true; enabled: !m.mesgul
                label: win.sayfa === 0 ? "Başlayalım" : (win.sayfa === win.adimlar.length - 1 ? "Bitir" : "İleri")
                onActivated: win.ileri()
            }
        }
    }
}
