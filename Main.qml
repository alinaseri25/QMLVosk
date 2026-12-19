import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "components"
import "theme"

ApplicationWindow {
    width: 640
    height: 480
    visible: true
    title: qsTr("Vosk Test")

    signal qmlLoaded()
    signal startStop()

    Theme { id: appTheme }

    background: Rectangle {
        color: appTheme.background
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ===================== TOP PANEL =====================
        Rectangle {
            id: topPanel
            Layout.fillWidth: true
            Layout.preferredHeight: 70
            color: appTheme.surface
            border.color: appTheme.border
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Rectangle {
                    width: 120
                    Layout.fillHeight: true
                    radius: 8
                    color: appTheme.surface
                    Layout.alignment: Qt.AlignVCenter

                    Image {
                        id: imgLogo
                        anchors.centerIn: parent
                        //source: "qrc:/Images/120x120.png"
                        //fillMode: Image.PreserveAspectFit
                        width: parent.width
                        height: parent.height
                    }
                }

                Text {
                    text: qsTr("Vosk Control Panel")
                    color: appTheme.textPrimary ? appTheme.textPrimary : "white"
                    font.pixelSize: 22
                    font.bold: true
                    Layout.alignment: Qt.AlignVCenter
                }

                Item {
                    Layout.fillWidth: true
                }

                CButton {
                    id: menuButton
                    theme: appTheme
                    text: "\u2630"
                    implicitWidth: 48
                    Layout.alignment: Qt.AlignVCenter
                    backgroundColor: appTheme.surface

                    onClicked: {
                        if (rightPanel.width > 10) {
                            rightPanelAnim.to = 0
                            rightPanelAnim.start()
                        } else {
                            rightPanel.visible = true
                            rightPanelAnim.to = rightPanel.openWidth
                            rightPanelAnim.start()
                        }
                    }
                }
            }
        }

        // ===================== MAIN AREA =====================
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // -------- IMAGE PANEL --------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "black"
                border.color: appTheme.border
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    ScrollView {
                        id: scrollArea
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        TextArea {
                            id: commandText
                            width: scrollArea.availableWidth
                            color: appTheme.textPrimary
                            readOnly: true
                            wrapMode: TextEdit.Wrap
                            selectByMouse: true
                        }
                    }

                    Rectangle {
                        visible: partialText.text.length > 0
                        Layout.fillWidth: true
                        implicitHeight: partialText.implicitHeight + 16
                        color: appTheme.surface
                        border.color: appTheme.border
                        border.width: 1

                        Text {
                            id: partialText
                            anchors.fill: parent
                            anchors.margins: 8
                            color: appTheme.textSecondary
                            font.italic: true
                            wrapMode: Text.Wrap
                            elide: Text.ElideRight
                            maximumLineCount: 2
                        }
                    }
                }
            }

            // -------- RIGHT PANEL --------
            Rectangle {
                id: rightPanel
                property int openWidth: 320
                width: openWidth
                Layout.preferredWidth: width
                Layout.fillHeight: true
                color: appTheme.surface
                border.color: appTheme.border
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: appTheme.spacing.md
                    spacing: appTheme.spacing.md

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: appTheme.spacing.sm

                        Text {
                            text: qsTr("Dictionary")
                            font.pixelSize: 20
                            font.bold: true
                            color: appTheme.textPrimary
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            visible: grammerModel.count > 0
                            radius: height / 2
                            color: appTheme.accent
                            implicitWidth: countLabel.implicitWidth + 16
                            implicitHeight: 22

                            Text {
                                id: countLabel
                                anchors.centerIn: parent
                                text: grammerModel.count
                                color: appTheme.textOnAccent
                                font.pixelSize: 12
                                font.bold: true
                            }
                        }
                    }

                    CButton {
                        id: startStopEngine
                        theme: appTheme
                        Layout.fillWidth: true
                        text: qsTr("Start")
                        visible: false
                        onClicked: {
                            startStop()
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Text {
                            text: qsTr("Input Microphone")
                            color: appTheme.textSecondary
                            font.pixelSize: 11
                        }

                        ComboBox {
                            id: inputDeviceCombo
                            Layout.fillWidth: true
                            implicitHeight: appTheme.control.heightMedium
                            model: myBackend.inputDevices
                            enabled: myBackend.inputDevices.length > 0

                            Component.onCompleted: currentIndex = myBackend.selectedInputDevice

                            Connections {
                                target: myBackend

                                function onSelectedInputDeviceChanged() {
                                    if (inputDeviceCombo.currentIndex !== myBackend.selectedInputDevice)
                                        inputDeviceCombo.currentIndex = myBackend.selectedInputDevice
                                }
                            }

                            background: Rectangle {
                                radius: appTheme.radius.sm
                                color: appTheme.surfaceAlt
                                border.width: 1
                                border.color: inputDeviceCombo.activeFocus || inputDeviceCombo.popup.visible
                                              ? appTheme.accent
                                              : appTheme.border
                            }

                            contentItem: Text {
                                leftPadding: appTheme.spacing.sm
                                rightPadding: inputDeviceCombo.indicator.width + appTheme.spacing.sm
                                text: inputDeviceCombo.displayText.length > 0
                                      ? inputDeviceCombo.displayText
                                      : qsTr("No input device")
                                color: inputDeviceCombo.enabled ? appTheme.textPrimary : appTheme.textSecondary
                                font.pixelSize: 12
                                verticalAlignment: Text.AlignVCenter
                                elide: Text.ElideRight
                            }

                            indicator: Text {
                                x: inputDeviceCombo.width - width - appTheme.spacing.sm
                                y: (inputDeviceCombo.height - height) / 2
                                text: "\u25BC"
                                color: appTheme.textSecondary
                                font.pixelSize: 10
                            }

                            delegate: ItemDelegate {
                                width: inputDeviceCombo.width
                                height: appTheme.control.heightMedium
                                highlighted: inputDeviceCombo.highlightedIndex === index

                                contentItem: Text {
                                    leftPadding: appTheme.spacing.sm
                                    rightPadding: appTheme.spacing.sm
                                    text: modelData
                                    color: highlighted ? appTheme.textOnAccent : appTheme.textPrimary
                                    font.pixelSize: 12
                                    verticalAlignment: Text.AlignVCenter
                                    elide: Text.ElideRight
                                }

                                background: Rectangle {
                                    color: highlighted ? appTheme.accent : appTheme.surfaceAlt
                                }
                            }

                            popup: Popup {
                                y: inputDeviceCombo.height
                                width: inputDeviceCombo.width
                                padding: 1

                                contentItem: ListView {
                                    clip: true
                                    implicitHeight: Math.min(contentHeight, 200)
                                    model: inputDeviceCombo.popup.visible ? inputDeviceCombo.delegateModel : null
                                    currentIndex: inputDeviceCombo.highlightedIndex
                                    ScrollIndicator.vertical: ScrollIndicator { }
                                }

                                background: Rectangle {
                                    radius: appTheme.radius.sm
                                    color: appTheme.surfaceAlt
                                    border.width: 1
                                    border.color: appTheme.border
                                }
                            }

                            onActivated: function(index) {
                                myBackend.selectedInputDevice = index
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: grammerModel.count > 0
                              ? qsTr("Grammar mode: only these words/phrases will be recognized.")
                              : qsTr("Add words or phrases below to restrict recognition to them.")
                        color: appTheme.textSecondary
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                    }

                    ListView {
                        id: grammerView
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: appTheme.spacing.sm
                        clip: true
                        visible: grammerModel.count > 0

                        model: grammerModel

                        delegate: Rectangle {
                            width: grammerView.width
                            height: wordColumn.implicitHeight + 16
                            radius: appTheme.radius.sm
                            color: appTheme.surfaceAlt
                            border.color: appTheme.border
                            border.width: 1

                            ColumnLayout {
                                id: wordColumn
                                anchors.left: parent.left
                                anchors.right: deleteButton.left
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.leftMargin: appTheme.spacing.sm
                                anchors.rightMargin: appTheme.spacing.sm
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    text: stringValue
                                    color: appTheme.textPrimary
                                    font.pixelSize: 14
                                    font.bold: true
                                    wrapMode: Text.Wrap
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: dateTime
                                    color: appTheme.textSecondary
                                    font.pixelSize: 10
                                }
                            }

                            Rectangle {
                                id: deleteButton
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.rightMargin: appTheme.spacing.sm
                                width: 26
                                height: 26
                                radius: width / 2
                                color: deleteMouse.pressed ? appTheme.error : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "\u2715"
                                    color: deleteMouse.containsMouse ? appTheme.error : appTheme.textSecondary
                                    font.pixelSize: 13
                                }

                                MouseArea {
                                    id: deleteMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: grammerModel.removeItem(index)
                                }
                            }
                        }

                        onCountChanged: if (count > 0) positionViewAtEnd()
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        visible: grammerModel.count === 0

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 32
                            horizontalAlignment: Text.AlignHCenter
                            text: qsTr("Dictionary is empty\nAdd a word or phrase below")
                            color: appTheme.textSecondary
                            font.pixelSize: 13
                            wrapMode: Text.Wrap
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: appTheme.spacing.sm

                        CTextField {
                            id: newGrammer
                            theme: appTheme
                            Layout.fillWidth: true
                            placeholderText: qsTr("Add word or phrase...")
                            onAccepted: addGrammer.addWord()
                        }

                        CButton {
                            id: addGrammer
                            theme: appTheme
                            implicitWidth: 72
                            text: qsTr("Add")

                            function addWord() {
                                if (newGrammer.text.trim().length === 0)
                                    return
                                grammerModel.addItem(Qt.formatDateTime(new Date(), "yyyy/MM/dd hh:mm:ss"), newGrammer.text)
                                newGrammer.text = ""
                            }

                            onClicked: addWord()
                        }
                    }

                    CButton {
                        id: clearGrammer
                        theme: appTheme
                        Layout.fillWidth: true
                        text: qsTr("Clear Dictionary")
                        backgroundColor: appTheme.accentRed
                        enabled: grammerModel.count > 0
                        onClicked: {
                            grammerModel.clear()
                        }
                    }
                }

                NumberAnimation on width {
                    id: rightPanelAnim
                    duration: 220
                    easing.type: Easing.InOutQuad

                    onFinished: {
                        if (rightPanel.width <= 1)
                            rightPanel.visible = false
                    }
                }
            }
        }
    }

    Toast{
        id: mainToast
        themeManager: appTheme
    }


    Connections{
        target: myBackend

        function onVoiceEngineChangeState(isInit,isStarted){
            startStopEngine.visible = isInit
            if(isStarted)
            {
                startStopEngine.text = qsTr("Stop")
            }
            else
            {
                startStopEngine.text = qsTr("Start")
            }
        }

        function onNewResult(cmd){
            commandText.append(cmd + "\n")
        }

        function onPartialResultChanged(cmd){
            partialText.text = cmd
        }

        function onShowMessage(success,msg){
            mainToast.showMessage(success,msg)
        }
    }
    Component.onCompleted: {
        qmlLoaded.connect(myBackend.onQmlLoaded)
        startStop.connect(myBackend.onStartStop)

        qmlLoaded()
    }
}
