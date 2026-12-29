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
    property alias cfg_snoozeMin: snoozeSpin.value
    property alias cfg_groupWindowMin: groupSpin.value
    property alias cfg_glassGoalEnabled: goalCheck.checked
    property alias cfg_glassGoal: goalSpin.value
    property alias cfg_showSeconds: showSecondsCheck.checked
    property alias cfg_repeatMin: repeatSpin.value
    property string cfg_alertSound
    property alias cfg_quietFullscreen: fullscreenCheck.checked
    property alias cfg_fullscreenHoldMin: holdSpin.value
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

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: page.tr("sectionReminders")
        }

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

        QQC2.SpinBox {
            id: snoozeSpin
            Kirigami.FormData.label: page.tr("snoozeFor")
            from: 1
            to: 120
        }

        QQC2.SpinBox {
            id: groupSpin
            Kirigami.FormData.label: page.tr("groupWindow")
            from: 0
            to: 60
            QQC2.ToolTip.text: page.tr("groupWindowHint")
            QQC2.ToolTip.visible: hovered
        }

        QQC2.SpinBox {
            id: idleSpin
            Kirigami.FormData.label: page.tr("idleReset")
            from: 1
            to: 120
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: page.tr("sectionAlerts")
        }

        QQC2.SpinBox {
            id: repeatSpin
            Kirigami.FormData.label: page.tr("repeatEvery")
            from: 0
            to: 60
            QQC2.ToolTip.text: page.tr("repeatHint")
            QQC2.ToolTip.visible: hovered
        }

        QQC2.ComboBox {
            readonly property var values: ["never", "repeats", "always"]

            Kirigami.FormData.label: page.tr("alertSound")
            model: [page.tr("soundNever"), page.tr("soundRepeats"), page.tr("soundAlways")]
            currentIndex: Math.max(0, values.indexOf(page.cfg_alertSound))
            onActivated: index => page.cfg_alertSound = values[index]
        }

        QQC2.CheckBox {
            id: fullscreenCheck
            text: page.tr("quietFullscreen")
        }

        QQC2.SpinBox {
            id: holdSpin
            Kirigami.FormData.label: page.tr("fullscreenHold")
            enabled: fullscreenCheck.checked
            from: 0
            to: 240
            QQC2.ToolTip.text: page.tr("fullscreenHoldHint")
            QQC2.ToolTip.visible: hovered
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: page.tr("sectionGlasses")
        }

        QQC2.CheckBox {
            id: goalCheck
            text: page.tr("glassGoalEnabled")
        }

        QQC2.SpinBox {
            id: goalSpin
            Kirigami.FormData.label: page.tr("glassGoal")
            enabled: goalCheck.checked
            from: 1
            to: 50
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: page.tr("sectionPanel")
        }

        QQC2.CheckBox {
            id: showSecondsCheck
            text: page.tr("alwaysSeconds")
        }
    }
}
