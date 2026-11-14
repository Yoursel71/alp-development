/* alpbahOS installer: information page before "Disk Bölümleme" (ENCRYPT-INFO-01, round 51). On the first real-PC install (2026-11-14) the user
   never noticed the small "Sistemi şifrele" checkbox at the bottom of the partition page. This page says that it exists, where, and what it costs.
   Plain QtQuick (shown by the notesqml module, nothing to type). Colours follow the installer's dark theme (branding.desc). */
import QtQuick 2.15
import QtQuick.Layouts 1.15

Rectangle {
    id: page
    color: "#0f1519"
    anchors.fill: parent

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 10

        Text {
            Layout.fillWidth: true
            text: "Diskini şifrelemek ister misin?"
            color: "#f4f8fb"; font.pixelSize: 23; font.bold: true; wrapMode: Text.WordWrap
        }
        Text {
            Layout.fillWidth: true
            text: "Bu bir bilgi sayfası, burada bir şey seçmen gerekmiyor. Seçim bir sonraki sayfada, <b>Disk Bölümleme</b>'nin en altında, <b>“Sistemi şifrele”</b> kutusunda. Kutu yalnızca <b>“Diski sil”</b> seçiliyken görünür."
            textFormat: Text.StyledText
            color: "#d4e0e8"; font.pixelSize: 14; wrapMode: Text.WordWrap; lineHeight: 1.15
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: yesCol.implicitHeight + 24
            color: "#11171c"; border.color: "#1d2c38"; radius: 8
            ColumnLayout {
                id: yesCol
                anchors.fill: parent; anchors.margins: 12; spacing: 5
                Text { text: "Şifrelersen"; color: "#00aeef"; font.pixelSize: 17; font.bold: true }
                Text {
                    Layout.fillWidth: true
                    text: "• Bilgisayarın çalınsa ya da diskin sökülse bile dosyaların parolasız okunamaz.<br>• Bilgisayarı her açışında bir kez parola yazarsın (GRUB menüsünden önce). Masaüstünde ayrıca sorulmaz.<br>• Hız farkını gündelik kullanımda hissetmezsin."
                    textFormat: Text.StyledText
                    color: "#d4e0e8"; font.pixelSize: 14; wrapMode: Text.WordWrap; lineHeight: 1.1
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: warnCol.implicitHeight + 24
            color: "#11171c"; border.color: "#f5a623"; radius: 8
            ColumnLayout {
                id: warnCol
                anchors.fill: parent; anchors.margins: 12; spacing: 5
                Text { text: "Dikkat"; color: "#f5a623"; font.pixelSize: 17; font.bold: true }
                Text {
                    Layout.fillWidth: true
                    text: "• <b>Parolayı unutursan verilerini kimse geri getiremez</b>, ben de getiremem. Yedeğini al ya da parolayı güvenli bir yere yaz.<br>• Parola ekranında klavye düzeni İngilizce (Q) olabilir; harfsiz, rakamla başlayan bir parola en güvenlisi."
                    textFormat: Text.StyledText
                    color: "#d4e0e8"; font.pixelSize: 14; wrapMode: Text.WordWrap; lineHeight: 1.1
                }
            }
        }
        Text {
            Layout.fillWidth: true
            text: "Şifrelemek istemiyorsan kutuyu boş bırak ve devam et. Sonradan şifreleme eklemek için sistemi yeniden kurmak gerekir."
            color: "#8ea2af"; font.pixelSize: 13; wrapMode: Text.WordWrap
        }
        Item { Layout.fillHeight: true }
    }
}
