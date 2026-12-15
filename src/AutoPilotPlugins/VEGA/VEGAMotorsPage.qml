import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls

VEGAPageShell {
    id: root

    property var activeVehicle: null
    property var capabilities: null

    readonly property bool _hasCaps: capabilities !== null

    VEGAPageHeader {
        Layout.fillWidth: true
        title: qsTr("Motors")
        description: qsTr("Reports motor output, ESC, and actuator capability state.")
    }

    VEGAPhaseNoticeBanner {
        Layout.fillWidth: true
        title: qsTr("Motor output is disabled")
        message: qsTr("The bench firmware locks MOTOR_ENABLE at zero. Keep actuators disconnected.")
    }

    VEGACard {
        Layout.fillWidth: true
        title: qsTr("Actuator Subsystem Status")
        subtitle: qsTr("Firmware PWM and mixer state")

        VEGAKeyValueRow {
            label: qsTr("PWM / ESC Output Path")
            detail: root._hasCaps ? root.capabilities.motorOutputDetail : ""
            showStatus: true
            statusState: root._hasCaps ? root.capabilities.motorOutputState : VEGACapabilityModel.Unknown
            showDivider: true
        }

        VEGAKeyValueRow {
            label: qsTr("Motor Test Command")
            detail: qsTr("The bench firmware rejects motor test commands.")
            showStatus: true
            statusState: root._hasCaps ? root.capabilities.motorOutputState : VEGACapabilityModel.Unknown
            showDivider: false
        }
    }
}
