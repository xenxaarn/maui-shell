import QtQuick
import QtQuick.Controls

import org.maui.cask as Cask

Cask.PanelItem
{
    id: control

    property bool labelsVisible: true
    property date now: new Date()

    display: ToolButton.TextBesideIcon
    text: Qt.formatDateTime(now, labelsVisible ? "hh:mm dd/MM" : "hh:mm")

    Timer
    {
        interval: 60000
        running: true
        repeat: true
        onTriggered: control.now = new Date()
    }
}
