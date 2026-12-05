import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import RinUI
import Qt5Compat.GraphicalEffects


FluentPage {
    id: root
    horizontalPadding: 0
    wrapperWidth: width - 42*2
    property bool notificationsEnabled: UtilsBackend.getNotificationsEnabled()

    title: qsTr("Notification")

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4
        Text {
            typography: Typography.BodyStrong
            text: qsTr("General")
        }

        SettingCard {
            Layout.fillWidth: true
            enabled: !Configs.isKeyLocked("notifications.enabled")
            icon.name: "ic_fluent_alert_on_20_regular"
            title: qsTr("Enable notifications")
            description: qsTr("Turn on or off all notifications from the application")

            Switch {
                checked: root.notificationsEnabled
                onCheckedChanged: {
                    root.notificationsEnabled = checked
                    UtilsBackend.setNotificationsEnabled(checked)
                }
            }
        }

        SettingExpander {
            Layout.fillWidth: true
            enabled: root.notificationsEnabled
            icon.name: "ic_fluent_resize_20_regular"
            title: qsTr("Ringtone")
            description: qsTr("Configure sounds for different types of notifications")
            
            action: Slider {
                id: notificationVolumeSlider
                enabled: !Configs.isKeyLocked("notifications.volume")
                width: 150
                value: UtilsBackend.getGlobalVolume()
                stepSize: 0.05
                from: 0
                to: 1
                toolTip.text: (value * 100).toString() + "%"
                onValueChanged: UtilsBackend.setGlobalVolume(value)
            }

            SettingItem {
                id: infoSoundItem
                property string customSound: UtilsBackend.getGlobalLevelSound(0)
                title: qsTr("Information")
                description: qsTr("Notification sounds for general information")

                Text {
                    Layout.fillWidth: true
                    text: infoSoundItem.customSound
                        ? infoSoundItem.customSound.split('/').pop().split('\\').pop()
                        : qsTr("Default sound")
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.NoWrap
                    elide: Text.ElideLeft
                    typography: Typography.Caption
                    color: Colors.proxy.textSecondaryColor
                }

                ToolButton {
                    icon.name: "ic_fluent_arrow_reset_20_regular"
                    flat: true
                    enabled: infoSoundItem.customSound !== ""
                    ToolTip {
                        text: qsTr("Restore default")
                        visible: parent.hovered
                    }
                    onClicked: {
                        UtilsBackend.setGlobalLevelSound(0, "")
                        infoSoundItem.customSound = ""
                    }
                }
                ToolButton {
                    icon.name: "ic_fluent_play_20_regular"
                    flat: true
                    ToolTip {
                        text: qsTr("Play sound")
                        visible: parent.hovered
                    }
                    onClicked: UtilsBackend.playNotificationSoundLevel(0) // INFO level
                }
                Button {
                    icon.name: "ic_fluent_folder_open_20_regular"
                    text: qsTr("Select sound")
                    enabled: !Configs.isKeyLocked("notifications.level_sounds.0")
                    onClicked: {
                        if (UtilsBackend.selectNotificationSound(0))
                            infoSoundItem.customSound = UtilsBackend.getGlobalLevelSound(0)
                    }
                }
            }

            SettingItem {
                id: announcementSoundItem
                property string customSound: UtilsBackend.getGlobalLevelSound(1)
                title: qsTr("Announcement")
                description: qsTr("Notification sounds for class and break announcements")

                Text {
                    Layout.fillWidth: true
                    text: announcementSoundItem.customSound
                        ? announcementSoundItem.customSound.split('/').pop().split('\\').pop()
                        : qsTr("Default sound")
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.NoWrap
                    elide: Text.ElideLeft
                    typography: Typography.Caption
                    color: Colors.proxy.textSecondaryColor
                }

                ToolButton {
                    icon.name: "ic_fluent_arrow_reset_20_regular"
                    flat: true
                    enabled: announcementSoundItem.customSound !== ""
                    ToolTip {
                        text: qsTr("Restore default")
                        visible: parent.hovered
                    }
                    onClicked: {
                        UtilsBackend.setGlobalLevelSound(1, "")
                        announcementSoundItem.customSound = ""
                    }
                }
                ToolButton {
                    icon.name: "ic_fluent_play_20_regular"
                    ToolTip {
                        text: qsTr("Play sound")
                        visible: parent.hovered
                    }
                    flat: true
                    onClicked: UtilsBackend.playNotificationSoundLevel(1) // ANNOUNCEMENT level
                }
                Button {
                    icon.name: "ic_fluent_folder_open_20_regular"
                    text: qsTr("Select sound")
                    enabled: !Configs.isKeyLocked("notifications.level_sounds.1")
                    onClicked: {
                        if (UtilsBackend.selectNotificationSound(1))
                            announcementSoundItem.customSound = UtilsBackend.getGlobalLevelSound(1)
                    }
                }
            }

            SettingItem {
                id: warningSoundItem
                property string customSound: UtilsBackend.getGlobalLevelSound(2)
                title: qsTr("Warning")
                description: qsTr("Notification sounds for warnings and important alerts")

                Text {
                    Layout.fillWidth: true
                    text: warningSoundItem.customSound
                        ? warningSoundItem.customSound.split('/').pop().split('\\').pop()
                        : qsTr("Default sound")
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.NoWrap
                    elide: Text.ElideLeft
                    typography: Typography.Caption
                    color: Colors.proxy.textSecondaryColor
                }

                ToolButton {
                    icon.name: "ic_fluent_arrow_reset_20_regular"
                    flat: true
                    enabled: warningSoundItem.customSound !== ""
                    ToolTip {
                        text: qsTr("Restore default")
                        visible: parent.hovered
                    }
                    onClicked: {
                        UtilsBackend.setGlobalLevelSound(2, "")
                        warningSoundItem.customSound = ""
                    }
                }
                ToolButton {
                    icon.name: "ic_fluent_play_20_regular"
                    ToolTip {
                        text: qsTr("Play sound")
                        visible: parent.hovered
                    }
                    flat: true
                    onClicked: UtilsBackend.playNotificationSoundLevel(2) // WARNING level
                }
                Button {
                    icon.name: "ic_fluent_folder_open_20_regular"
                    text: qsTr("Select sound")
                    enabled: !Configs.isKeyLocked("notifications.level_sounds.2")
                    onClicked: {
                        if (UtilsBackend.selectNotificationSound(2))
                            warningSoundItem.customSound = UtilsBackend.getGlobalLevelSound(2)
                    }
                }
            }

            SettingItem {
                id: systemSoundItem
                property string customSound: UtilsBackend.getGlobalLevelSound(3)
                title: qsTr("System")
                description: qsTr("Notification sounds for system messages and updates")

                Text {
                    Layout.fillWidth: true
                    text: systemSoundItem.customSound
                        ? systemSoundItem.customSound.split('/').pop().split('\\').pop()
                        : qsTr("Default sound")
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.NoWrap
                    elide: Text.ElideLeft
                    typography: Typography.Caption
                    color: Colors.proxy.textSecondaryColor
                }

                ToolButton {
                    icon.name: "ic_fluent_arrow_reset_20_regular"
                    flat: true
                    enabled: systemSoundItem.customSound !== ""
                    ToolTip {
                        text: qsTr("Restore default")
                        visible: parent.hovered
                    }
                    onClicked: {
                        UtilsBackend.setGlobalLevelSound(3, "")
                        systemSoundItem.customSound = ""
                    }
                }
                ToolButton {
                    icon.name: "ic_fluent_play_20_regular"
                    ToolTip {
                        text: qsTr("Play sound")
                        visible: parent.hovered
                    }
                    flat: true
                    onClicked: UtilsBackend.playNotificationSoundLevel(3) // SYSTEM level
                }
                Button {
                    icon.name: "ic_fluent_folder_open_20_regular"
                    text: qsTr("Select sound")
                    enabled: !Configs.isKeyLocked("notifications.level_sounds.3")
                    onClicked: {
                        if (UtilsBackend.selectNotificationSound(3))
                            systemSoundItem.customSound = UtilsBackend.getGlobalLevelSound(3)
                    }
                }
            }

            SettingItem {
                id: attendClassBell
                property string customSound: UtilsBackend.getBellSound("attend_class")
                title: qsTr("Class start bell")
                description: qsTr("Sound played when a class starts")

                Text {
                    Layout.fillWidth: true
                    text: attendClassBell.customSound
                        ? attendClassBell.customSound.split('/').pop().split('\\').pop()
                        : qsTr("Default sound")
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.NoWrap
                    elide: Text.ElideLeft
                    typography: Typography.Caption
                    color: Colors.proxy.textSecondaryColor
                }

                ToolButton {
                    icon.name: "ic_fluent_arrow_reset_20_regular"
                    flat: true
                    enabled: attendClassBell.customSound !== ""
                    ToolTip {
                        text: qsTr("Restore default")
                        visible: parent.hovered
                    }
                    onClicked: {
                        UtilsBackend.setBellSound("attend_class", "")
                        attendClassBell.customSound = ""
                    }
                }
                ToolButton {
                    icon.name: "ic_fluent_play_20_regular"
                    flat: true
                    ToolTip {
                        text: qsTr("Play sound")
                        visible: parent.hovered
                    }
                    onClicked: UtilsBackend.playBellSound("attend_class")
                }
                Button {
                    icon.name: "ic_fluent_folder_open_20_regular"
                    text: qsTr("Select sound")
                    enabled: !Configs.isKeyLocked("notifications.bell_sounds.attend_class")
                    onClicked: {
                        if (UtilsBackend.selectBellSound("attend_class"))
                            attendClassBell.customSound = UtilsBackend.getBellSound("attend_class")
                    }
                }
            }

            SettingItem {
                id: finishClassBell
                property string customSound: UtilsBackend.getBellSound("finish_class")
                title: qsTr("Class end bell")
                description: qsTr("Sound played when a class ends")

                Text {
                    Layout.fillWidth: true
                    text: finishClassBell.customSound
                        ? finishClassBell.customSound.split('/').pop().split('\\').pop()
                        : qsTr("Default sound")
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.NoWrap
                    elide: Text.ElideLeft
                    typography: Typography.Caption
                    color: Colors.proxy.textSecondaryColor
                }

                ToolButton {
                    icon.name: "ic_fluent_arrow_reset_20_regular"
                    flat: true
                    enabled: finishClassBell.customSound !== ""
                    ToolTip {
                        text: qsTr("Restore default")
                        visible: parent.hovered
                    }
                    onClicked: {
                        UtilsBackend.setBellSound("finish_class", "")
                        finishClassBell.customSound = ""
                    }
                }
                ToolButton {
                    icon.name: "ic_fluent_play_20_regular"
                    flat: true
                    ToolTip {
                        text: qsTr("Play sound")
                        visible: parent.hovered
                    }
                    onClicked: UtilsBackend.playBellSound("finish_class")
                }
                Button {
                    icon.name: "ic_fluent_folder_open_20_regular"
                    text: qsTr("Select sound")
                    enabled: !Configs.isKeyLocked("notifications.bell_sounds.finish_class")
                    onClicked: {
                        if (UtilsBackend.selectBellSound("finish_class"))
                            finishClassBell.customSound = UtilsBackend.getBellSound("finish_class")
                    }
                }
            }

            SettingItem {
                id: prepareClassBell
                property string customSound: UtilsBackend.getBellSound("prepare_class")
                title: qsTr("Preparation bell")
                description: qsTr("Sound played before a class starts")

                Text {
                    Layout.fillWidth: true
                    text: prepareClassBell.customSound
                        ? prepareClassBell.customSound.split('/').pop().split('\\').pop()
                        : qsTr("Default sound")
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.NoWrap
                    elide: Text.ElideLeft
                    typography: Typography.Caption
                    color: Colors.proxy.textSecondaryColor
                }

                ToolButton {
                    icon.name: "ic_fluent_arrow_reset_20_regular"
                    flat: true
                    enabled: prepareClassBell.customSound !== ""
                    ToolTip {
                        text: qsTr("Restore default")
                        visible: parent.hovered
                    }
                    onClicked: {
                        UtilsBackend.setBellSound("prepare_class", "")
                        prepareClassBell.customSound = ""
                    }
                }
                ToolButton {
                    icon.name: "ic_fluent_play_20_regular"
                    flat: true
                    ToolTip {
                        text: qsTr("Play sound")
                        visible: parent.hovered
                    }
                    onClicked: UtilsBackend.playBellSound("prepare_class")
                }
                Button {
                    icon.name: "ic_fluent_folder_open_20_regular"
                    text: qsTr("Select sound")
                    enabled: !Configs.isKeyLocked("notifications.bell_sounds.prepare_class")
                    onClicked: {
                        if (UtilsBackend.selectBellSound("prepare_class"))
                            prepareClassBell.customSound = UtilsBackend.getBellSound("prepare_class")
                    }
                }
            }
        }

        SettingCard {
            Layout.fillWidth: true
            enabled: root.notificationsEnabled
            title: qsTr("Default duration (ms)")
            description: qsTr("Customize the notification duration (ms)")

            Slider {
                id: durationSlider
                from: 1000
                to: 12000
                stepSize: 500 //ms
                // Component.onCompleted: {
                //     durationSlider.value = Configs.data.notifications.default_duration
                // }
                value: Configs.data.notifications.default_duration
                enabled: !Configs.isKeyLocked("notifications.default_duration")
                onValueChanged: {
                    Configs.set("notifications.default_duration", value)
                }
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        enabled: root.notificationsEnabled
        spacing: 4
        Text {
            typography: Typography.BodyStrong
            text: qsTr("Providers")
        }

        // Helper function 判断图标是否为URL
        function isIconUrl(icon) {
            return icon && (icon.startsWith("file://") || icon.startsWith("http://") || icon.startsWith("https://"))
        }

        Repeater {
            model: UtilsBackend.notificationProviders
            delegate: Card {
                enabled: !Configs.isKeyLocked("notifications.providers")
                Layout.fillWidth: true
                Layout.minimumHeight: 70
                id: frame

                // Helper function 判断图标是否为URL
                function isIconUrl(icon) {
                    return icon && (icon.startsWith("file://") || icon.startsWith("http://") || icon.startsWith("https://"))
                }

                TapHandler {
                    onTapped: {
                        notificationDialog.open()
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Rectangle {
                        color: Colors.proxy.backgroundColor
                        radius: 12
                        width: 48
                        height: 48
                        border.color: Colors.proxy.controlBorderColor
                        border.width: 1

                        Icon {
                            id: providerIcon
                            name: !isIconUrl(modelData.icon) ? modelData.icon : ""
                            source: isIconUrl(modelData.icon) ? modelData.icon : ""
                            anchors.fill: parent
                            size: isIconUrl(modelData.icon) ? 48 : 32
                            opacity: isIconUrl(modelData.icon) ? 1 : 0.85

                            // 如果是图片文件，使用圆角遮罩
                            layer.enabled: isIconUrl(modelData.icon)
                            layer.effect: OpacityMask {
                                anchors.fill: parent
                                maskSource: Rectangle {
                                    width: providerIcon.width
                                    height: providerIcon.height
                                    radius: 12
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Text {
                            Layout.fillWidth: true
                            text: modelData.name ? modelData.name : "Unknown Provider"
                            wrapMode: Text.NoWrap
                            elide: Text.ElideRight
                            typography: Typography.BodyStrong
                        }

                        Text {
                            Layout.fillWidth: true
                            text: modelData.id
                            wrapMode: Text.NoWrap
                            elide: Text.ElideRight
                            typography: Typography.Caption
                            color: Colors.proxy.textSecondaryColor
                        }
                    }

                    // 右侧区域
                    Icon {
                        size: 24
                        name: "ic_fluent_chevron_right_20_regular"
                        color: Colors.proxy.textSecondaryColor
                    }
                }

                Dialog {
                    id: notificationDialog
                    title: modelData.name ? modelData.name : "Unknown Provider"
                    standardButtons: Dialog.Ok | Dialog.Cancel
                    modal: true

                    property bool dialogEnabled: modelData ? modelData.enabled : false
                    property bool dialogSystemNotify: modelData ? modelData.useSystemNotify : false
                    property bool dialogAppNotify: modelData ? modelData.useAppNotify : false

                    Component.onCompleted: {
                        dialogEnabled = modelData.enabled
                        dialogSystemNotify = modelData.useSystemNotify
                        dialogAppNotify = modelData.useAppNotify
                    }

                    onAccepted: {
                        // 应用设置
                        UtilsBackend.setNotificationProviderEnabled(modelData.id, dialogEnabled)
                        UtilsBackend.setNotificationProviderSystemNotify(modelData.id, dialogSystemNotify)
                        UtilsBackend.setNotificationProviderAppNotify(modelData.id, dialogAppNotify)
                    }

                    ColumnLayout {
                        spacing: 4
                        Layout.fillWidth: true

                        SettingCard {
                            Layout.fillWidth: true
                            title: qsTr("Enable notifications")
                            description: qsTr("Turn on or off notifications from this provider")

                            Switch {
                                checked: notificationDialog.dialogEnabled
                                onCheckedChanged: {
                                    notificationDialog.dialogEnabled = checked
                                }
                            }
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignCenter
                            spacing: 16
                            ColumnLayout {
                                Layout.maximumWidth: 250
                                Image {
                                    Layout.alignment: Qt.AlignCenter
                                    Layout.maximumWidth: 250
                                    source: PathManager.images(
                                        "settings/notification/dynamic-" + (Theme.isDark()? "dark" : "light") + ".png"
                                    )
                                    fillMode: Image.PreserveAspectFit
                                }
                                CheckBox {
                                    Layout.fillWidth: true
                                    text: qsTr("Use Dynamic Notification")
                                    checked: notificationDialog.dialogAppNotify
                                    onCheckedChanged: {
                                        notificationDialog.dialogAppNotify = checked
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.maximumWidth: 250
                                Image {
                                    Layout.alignment: Qt.AlignCenter
                                    Layout.maximumWidth: 250
                                    source: PathManager.images(
                                        "settings/notification/system" +
                                        (Qt.platform.os === "windows" ? "_windows" : "") +
                                        "-" + (Theme.isDark() ? "dark" : "light") +
                                        ".png"
                                    )
                                    fillMode: Image.PreserveAspectFit
                                }
                                CheckBox {
                                    Layout.fillWidth: true
                                    text: qsTr("Use System Notification")
                                    checked: notificationDialog.dialogSystemNotify
                                    onCheckedChanged: {
                                        notificationDialog.dialogSystemNotify = checked
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
