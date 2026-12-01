import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root

    property var editorPane: null
    property bool replaceMode: false
    property bool opened: false

    readonly property alias findText: findField.text
    readonly property alias replaceText: replaceField.text

    visible: opened
    width: Math.min(parent ? Math.max(0, parent.width - Kirigami.Units.largeSpacing * 2) : 420,
                    Kirigami.Units.gridUnit * 28)
    implicitHeight: panel.implicitHeight
    height: Math.max(panel.implicitHeight, opened ? Kirigami.Units.gridUnit * 2.5 : 0)
    z: 100

    function open(withReplace) {
        replaceMode = !!withReplace
        opened = true
        if (editorPane && editorPane.editor && editorPane.editor.selectedText.length > 0) {
            findField.text = editorPane.editor.selectedText
        }
        syncQuery(true)
        findField.selectAll()
        findField.forceActiveFocus()
    }

    function close() {
        opened = false
        replaceMode = false
        if (editorPane) {
            editorPane.searchWrapped = false
            editorPane.editor.forceActiveFocus()
        }
    }

    function focusFind() {
        if (!opened) {
            open(replaceMode)
            return
        }
        findField.forceActiveFocus()
        findField.selectAll()
    }

    function showReplace() {
        if (!opened) {
            open(true)
            return
        }
        replaceMode = true
        replaceField.forceActiveFocus()
        replaceField.selectAll()
    }

    function syncQuery(selectMatch) {
        if (!editorPane) {
            return
        }
        const term = findField.text
        editorPane.refreshSearchCounts(term)
        if (!selectMatch || term.length === 0) {
            return
        }

        const ed = editorPane.editor
        const hay = ed.text
        const start = Math.min(ed.selectionStart, ed.selectionEnd)
        let idx = hay.indexOf(term, start)
        let wrapped = false
        if (idx < 0) {
            idx = hay.indexOf(term, 0)
            wrapped = idx >= 0
        }
        editorPane.searchWrapped = wrapped
        if (idx < 0) {
            editorPane.searchMatchIndex = 0
            return
        }
        ed.select(idx, idx + term.length)
        editorPane.searchMatchIndex = editorPane.searchMatchOrdinal(term, idx)
        Qt.callLater(() => ed.ensureRangeVisible(idx, idx + term.length))
    }

    function goNext() {
        if (!editorPane || findField.text.length === 0) {
            return
        }
        editorPane.findNext(findField.text, false)
        findField.forceActiveFocus()
    }

    function goPrevious() {
        if (!editorPane || findField.text.length === 0) {
            return
        }
        editorPane.findNext(findField.text, true)
        findField.forceActiveFocus()
    }

    function doReplace() {
        if (!editorPane || findField.text.length === 0) {
            return
        }
        editorPane.replaceNext(findField.text, replaceField.text, false)
        replaceField.forceActiveFocus()
    }

    function doReplaceAll() {
        if (!editorPane || findField.text.length === 0) {
            return
        }
        editorPane.replaceAll(findField.text, replaceField.text)
        findField.forceActiveFocus()
    }

    Rectangle {
        id: panel

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        implicitHeight: content.implicitHeight + Kirigami.Units.smallSpacing * 2

        radius: Kirigami.Units.cornerRadius
        color: Qt.tint(Kirigami.Theme.backgroundColor,
                       Qt.rgba(Kirigami.Theme.focusColor.r,
                               Kirigami.Theme.focusColor.g,
                               Kirigami.Theme.focusColor.b,
                               0.04))
        border.width: 1
        border.color: Qt.rgba(Kirigami.Theme.textColor.r,
                              Kirigami.Theme.textColor.g,
                              Kirigami.Theme.textColor.b,
                              0.16)

        ColumnLayout {
            id: content

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Kirigami.Units.smallSpacing
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing

                Controls.TextField {
                    id: findField

                    Layout.fillWidth: true
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                    placeholderText: i18nc("@info:placeholder", "Search")
                    selectByMouse: true

                    onTextChanged: {
                        if (!root.opened) {
                            return
                        }
                        root.syncQuery(true)
                    }

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Escape) {
                            root.close()
                            event.accepted = true
                        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            if (event.modifiers & Qt.ShiftModifier) {
                                root.goPrevious()
                            } else {
                                root.goNext()
                            }
                            event.accepted = true
                        } else if (event.key === Qt.Key_F3) {
                            if (event.modifiers & Qt.ShiftModifier) {
                                root.goPrevious()
                            } else {
                                root.goNext()
                            }
                            event.accepted = true
                        }
                    }
                }

                Controls.Label {
                    id: matchLabel

                    Layout.alignment: Qt.AlignVCenter
                    visible: findField.text.length > 0
                    opacity: matchCount === 0 ? 1 : 0.78
                    color: matchCount === 0
                           ? Kirigami.Theme.negativeTextColor
                           : Kirigami.Theme.textColor
                    text: {
                        if (!root.editorPane) {
                            return ""
                        }
                        if (matchCount === 0) {
                            return i18nc("@info", "0 matches")
                        }
                        const idx = root.editorPane.searchMatchIndex
                        const base = idx > 0
                            ? i18nc("@info", "%1 / %2", idx, matchCount)
                            : i18nc("@info", "%1 matches", matchCount)
                        if (root.editorPane.searchWrapped) {
                            return base + " · " + i18nc("@info", "Wrapped")
                        }
                        return base
                    }

                    readonly property int matchCount: root.editorPane
                            ? root.editorPane.searchMatchCount
                            : 0
                }

                Controls.ToolButton {
                    text: "↑"
                    flat: true
                    focusPolicy: Qt.NoFocus
                    enabled: findField.text.length > 0
                    Accessible.name: i18nc("@action", "Previous match")
                    onClicked: root.goPrevious()
                }

                Controls.ToolButton {
                    text: "↓"
                    flat: true
                    focusPolicy: Qt.NoFocus
                    enabled: findField.text.length > 0
                    Accessible.name: i18nc("@action", "Next match")
                    onClicked: root.goNext()
                }

                Controls.ToolButton {
                    text: "×"
                    flat: true
                    focusPolicy: Qt.NoFocus
                    Accessible.name: i18nc("@action", "Close search")
                    onClicked: root.close()
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                visible: root.replaceMode

                Controls.TextField {
                    id: replaceField

                    Layout.fillWidth: true
                    placeholderText: i18nc("@info:placeholder", "Replace with")
                    selectByMouse: true

                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Escape) {
                            root.close()
                            event.accepted = true
                        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                            root.doReplace()
                            event.accepted = true
                        }
                    }
                }

                Controls.Button {
                    text: i18nc("@action", "Replace")
                    focusPolicy: Qt.NoFocus
                    enabled: findField.text.length > 0
                    onClicked: root.doReplace()
                }

                Controls.Button {
                    text: i18nc("@action", "All")
                    focusPolicy: Qt.NoFocus
                    enabled: findField.text.length > 0
                    onClicked: root.doReplaceAll()
                }
            }
        }
    }
}
