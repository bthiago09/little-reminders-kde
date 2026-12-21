import QtQuick
import org.kde.plasma.configuration
import org.kde.plasma.plasmoid
import "../ui/strings.js" as Strings

ConfigModel {
    ConfigCategory {
        name: Strings.tr(Strings.resolve(Plasmoid.configuration.language), "configGeneral")
        icon: "preferences-system-time"
        source: "configGeneral.qml"
    }
}
