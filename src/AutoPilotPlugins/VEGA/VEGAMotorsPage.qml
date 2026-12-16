pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import QGroundControl
import QGroundControl.Controls

VEGAPageShell {
    id: root
    objectName: "vegaMotors_root"

    property var activeVehicle: null
    property var capabilities: null
    property var parameterController: null

    readonly property bool _hasCaps: capabilities !== null
    readonly property var _controller: root.parameterController
                                         ? root.parameterController
                                         : (root.activeVehicle && root.activeVehicle.autopilotPlugin
                                                ? root.activeVehicle.autopilotPlugin.parameterController
                                                : null)
    readonly property var _enableEntry: root._controller ? root._controller.entryForName("MOTOR_ENABLE") : null
    readonly property var _mapEntry: root._controller ? root._controller.entryForName("MOTOR_MAP") : null
    readonly property bool _outputOn: root._enableEntry !== null && root._enableEntry.presentOnVehicle
                                      && root._enableEntry.confirmedValue === 1
    readonly property bool _canTest: root._outputOn && root.activeVehicle !== null && !root.activeVehicle.armed

    // ARIES v3.0 datasheet p. 10, PWM0..PWM7
    readonly property var _pins: ["J2-5", "J2-3", "J2-1", "J1-10", "J1-9", "J3-3", "J3-2", "J3-1"]
    readonly property int _testPercent: 10
    readonly property int _testSeconds: 2

    function _motorPin(motor) {
        if (!root._mapEntry || !root._mapEntry.presentOnVehicle) {
            return qsTr("Unavailable")
        }
        const channel = (root._mapEntry.confirmedValue >> (4 * motor)) & 7
        return qsTr("PWM%1, pin %2").arg(channel).arg(root._pins[channel])
    }

    VEGAPageHeader {
        Layout.fillWidth: true
        title: qsTr("Motors")
        description: qsTr("ESC signal output, pins and motor test.")
    }

    VEGAPhaseNoticeBanner {
        Layout.fillWidth: true
        title: qsTr("Remove all propellers")
        message: qsTr("A motor test spins the motor. Arming and flight are locked in this firmware.")
    }

    VEGACard {
        Layout.fillWidth: true
        title: qsTr("ESC output")
        subtitle: qsTr("Settings are lost when the board resets")

        VEGAKeyValueRow {
            label: qsTr("ESC signal")
            detail: root._hasCaps ? root.capabilities.motorOutputDetail : ""
            showStatus: true
            statusState: root._hasCaps ? root.capabilities.motorOutputState : VEGACapabilityModel.Unknown
            showDivider: true
        }

        Repeater {
            model: ["MOTOR_ENABLE", "MOTOR_PWM_HZ", "MOTOR_MAP", "MIX_IDLE_US", "MIX_MIN_US", "MIX_MAX_US"]

            VEGAParamRowEditor {
                required property string modelData
                Layout.fillWidth: true
                objectName: "vegaMotors_" + modelData
                parameterController: root._controller
                activeVehicle: root.activeVehicle
                paramName: modelData
            }
        }
    }

    VEGACard {
        Layout.fillWidth: true
        title: qsTr("Motor test")
        subtitle: qsTr("%1% for %2 seconds. Set MOTOR_ENABLE to On first.").arg(root._testPercent).arg(root._testSeconds)

        Repeater {
            model: 4

            RowLayout {
                id: motorRow
                required property int index
                Layout.fillWidth: true
                spacing: VEGATheme.controlGap

                QGCLabel {
                    Layout.fillWidth: true
                    text: qsTr("Motor %1: %2").arg(motorRow.index + 1).arg(root._motorPin(motorRow.index))
                    color: VEGATheme.textPrimary
                }

                QGCButton {
                    objectName: "vegaMotors_test" + (motorRow.index + 1)
                    text: qsTr("Test")
                    enabled: root._canTest
                    onClicked: root.activeVehicle.motorTest(motorRow.index + 1, root._testPercent, root._testSeconds, true)
                }
            }
        }

        QGCButton {
            objectName: "vegaMotors_stop"
            text: qsTr("Stop all")
            enabled: root._canTest
            onClicked: root.activeVehicle.motorTest(0, 0, 0, true)
        }
    }
}
