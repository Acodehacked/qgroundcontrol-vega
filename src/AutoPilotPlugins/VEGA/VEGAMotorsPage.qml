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
        title: qsTr("PWM output is available behind a safety gate")
        message: qsTr("MOTOR_ENABLE defaults to 0. Arming and motor tests are rejected until the output path is enabled and pre-arm checks pass. Do not enable motor output until the ESC wiring, motor order, frame, and disarm behaviour have been bench-verified.")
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
            detail: qsTr("MAV_CMD_DO_MOTOR_TEST is accepted only while disarmed and MOTOR_ENABLE is set; no motor test is started from this status page")
            showStatus: true
            statusState: root._hasCaps ? root.capabilities.motorOutputState : VEGACapabilityModel.Unknown
            showDivider: false
        }
    }
}
