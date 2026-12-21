import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "strings.js" as Strings

KCM.SimpleKCM {
    id: page

    property string cfg_language
    property alias cfg_waterIntervalMin: waterSpin.value
    property alias cfg_standIntervalMin: standSpin.value
    property alias cfg_showSeconds: showSecondsCheck.checked
    property alias cfg_idleResetMin: idleSpin.value

    // Follows the combo box, not the saved setting, so the page
    // retranslates as soon as a language is picked.
    readonly property string lang: Strings.resolve(cfg_language)

    function tr(key) {
        return Strings.tr(lang, key);
    }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: languageCombo
            Kirigami.FormData.label: page.tr("language")
            model: Strings.languages.map(code =>
                code === "auto" ? page.tr("languageAuto") : Strings.nativeNames[code])
            currentIndex: Math.max(0, Strings.languages.indexOf(page.cfg_language))
            onActivated: index => page.cfg_language = Strings.languages[index]
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.SpinBox {
            id: waterSpin
            Kirigami.FormData.label: page.tr("waterEvery")
            from: 1
            to: 480
        }

        QQC2.SpinBox {
            id: standSpin
            Kirigami.FormData.label: page.tr("standEvery")
            from: 1
            to: 480
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.CheckBox {
            id: showSecondsCheck
            Kirigami.FormData.label: page.tr("panel")
            text: page.tr("alwaysSeconds")
        }

        QQC2.SpinBox {
            id: idleSpin
            Kirigami.FormData.label: page.tr("idleReset")
            from: 1
            to: 120
        }
    }
}
