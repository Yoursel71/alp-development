import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    property string cfg_VideoUrl
    property string cfg_VideoUrlDefault
    property int cfg_FillMode
    property int cfg_FillModeDefault

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: choice
            Kirigami.FormData.label: i18n("Video:")
            textRole: "text"
            model: [
                { text: i18n("Alp gölü (pikselsanat)"), url: "file:///usr/share/alpbahos/animated-wallpapers/gol.mp4" },
                { text: i18n("Sakin gece denizi (pikselsanat)"), url: "file:///usr/share/alpbahos/animated-wallpapers/deniz.mp4" }
            ]
            currentIndex: page.cfg_VideoUrl.indexOf("deniz") >= 0 ? 1 : 0
            onActivated: page.cfg_VideoUrl = model[currentIndex].url
        }
    }
}
