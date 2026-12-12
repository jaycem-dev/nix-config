pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

Label {
    id: dateTime

    required property color accent
    leftPadding: 4
    rightPadding: 4

    readonly property Component hoverContent: Component {
        ColumnLayout {
            spacing: 4

            Label {
                Layout.alignment: Qt.AlignHCenter
                text: monthGrid.title
                font.bold: true
            }

            DayOfWeekRow {
                Layout.fillWidth: true
                locale: monthGrid.locale
            }

            MonthGrid {
                id: monthGrid

                Layout.fillWidth: true
                Layout.preferredWidth: 252
                Layout.preferredHeight: 144
                month: clock.date.getMonth()
                year: clock.date.getFullYear()

                delegate: Text {
                    required property var model

                    text: model.day
                    font: monthGrid.font
                    color: model.today ? dateTime.accent : monthGrid.palette.text
                    opacity: model.month === monthGrid.month ? 1 : 0
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    text: Qt.formatDateTime(clock.date, "dddd HH:mm")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
