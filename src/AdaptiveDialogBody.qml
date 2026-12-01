import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Flickable {
    id: root

    property real maxContentHeight: Kirigami.Units.gridUnit * 24
    property alias spacing: contentColumn.spacing

    default property alias contentData: contentColumn.data

    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.VerticalFlick
    contentWidth: width
    contentHeight: contentColumn.implicitHeight
    implicitWidth: Math.max(Kirigami.Units.gridUnit * 16, contentColumn.implicitWidth)
    implicitHeight: Math.min(contentColumn.implicitHeight, maxContentHeight)

    ColumnLayout {
        id: contentColumn

        width: root.width
        spacing: Kirigami.Units.mediumSpacing
    }

    Controls.ScrollBar.vertical: StyledScrollBar {}
}
