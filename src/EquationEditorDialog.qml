import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import QtWebEngine
import QtWebChannel
import org.kde.kirigami as Kirigami

Controls.Dialog {
    id: root

    property string initialLatex: ""
    property bool displayMode: false
    property bool editMode: false
    property var editRange: null
    property real preferredWidth: Kirigami.Units.gridUnit * 40
    // Larger formula pane + keyboard (formula flex-grows and scrolls inside the page).
    readonly property real editorPaneHeight: Kirigami.Units.gridUnit * 28

    readonly property string pageUrl: "qrc:/equation/equation-editor.html"

    signal applied(string latex, bool display, var range)

    title: editMode
           ? i18nc("@title:dialog", "Edit Equation")
           : i18nc("@title:dialog", "Equation Editor")
    anchors.centerIn: parent
    modal: true
    focus: true
    width: Math.min(preferredWidth, parent ? parent.width - Kirigami.Units.gridUnit * 2 : preferredWidth)
    height: {
        const contentH = body.implicitHeight
        const chromeH = (header ? header.implicitHeight : 0)
            + (footer ? footer.implicitHeight : 0)
            + topPadding + bottomPadding
        const wanted = contentH + chromeH
        const maxH = parent ? parent.height - Kirigami.Units.gridUnit * 2 : wanted
        return Math.min(wanted, maxH)
    }
    standardButtons: Controls.Dialog.NoButton
    padding: Kirigami.Units.largeSpacing

    background: Rectangle {
        color: Kirigami.Theme.backgroundColor
        border.color: Qt.rgba(Kirigami.Theme.textColor.r,
                              Kirigami.Theme.textColor.g,
                              Kirigami.Theme.textColor.b,
                              0.12)
        border.width: 1
        radius: Kirigami.Units.cornerRadius
    }

    property bool pageReady: false
    property bool syncingFromField: false
    property bool syncingFromSource: false

    function colorCss(c) {
        const r = Math.round(c.r * 255)
        const g = Math.round(c.g * 255)
        const b = Math.round(c.b * 255)
        const a = c.a
        if (a >= 0.999) {
            return "rgb(" + r + "," + g + "," + b + ")"
        }
        return "rgba(" + r + "," + g + "," + b + "," + a + ")"
    }

    function focusEditor() {
        mathWeb.forceActiveFocus()
        if (!root.pageReady) {
            return
        }
        mathWeb.runJavaScript(
            "typeof focusMathField === 'function' && focusMathField();"
            + "typeof showMathKeyboard === 'function' && showMathKeyboard();"
        )
    }

    function mathUndo() {
        mathWeb.forceActiveFocus()
        mathWeb.runJavaScript("typeof mathUndo === 'function' && mathUndo()")
    }

    function mathRedo() {
        mathWeb.forceActiveFocus()
        mathWeb.runJavaScript("typeof mathRedo === 'function' && mathRedo()")
    }

    function mathCommand(name) {
        if (!name) {
            return
        }
        mathWeb.forceActiveFocus()
        mathWeb.runJavaScript(
            "typeof mathCommand === 'function' && mathCommand(" + JSON.stringify(name) + ")"
        )
    }

    function openWith(options) {
        const opts = options || {}
        root.editMode = !!opts.editMode
        root.displayMode = !!opts.display
        root.editRange = opts.range || null
        root.initialLatex = opts.latex || ""
        latexField.text = root.initialLatex
        root.pageReady = false
        root.open()
        if (mathWeb.url.toString() !== root.pageUrl) {
            mathWeb.url = root.pageUrl
        } else if (!mathWeb.loading) {
            root.pageReady = true
            applyInitialState()
        }
    }

    function applyInitialState() {
        applyTheme()
        pushLatexToField(latexField.text)
        Qt.callLater(function () {
            root.focusEditor()
        })
    }

    function applyTheme() {
        const bg = colorCss(Kirigami.Theme.backgroundColor)
        const text = colorCss(Kirigami.Theme.textColor)
        // Slightly lifted field so the formula reads as one surface, not a nested card.
        const fieldBg = colorCss(Qt.rgba(Kirigami.Theme.textColor.r,
                                         Kirigami.Theme.textColor.g,
                                         Kirigami.Theme.textColor.b,
                                         0.04))
        const border = colorCss(Qt.rgba(Kirigami.Theme.textColor.r,
                                        Kirigami.Theme.textColor.g,
                                        Kirigami.Theme.textColor.b,
                                        0.14))
        const keycapBg = colorCss(Qt.rgba(Kirigami.Theme.textColor.r,
                                          Kirigami.Theme.textColor.g,
                                          Kirigami.Theme.textColor.b,
                                          0.10))
        const keycapMuted = colorCss(Qt.rgba(Kirigami.Theme.textColor.r,
                                             Kirigami.Theme.textColor.g,
                                             Kirigami.Theme.textColor.b,
                                             0.16))
        mathWeb.runJavaScript(
            "typeof setTheme === 'function' && setTheme("
            + JSON.stringify(bg) + ","
            + JSON.stringify(text) + ","
            + JSON.stringify(fieldBg) + ","
            + JSON.stringify(border) + ","
            + JSON.stringify(keycapBg) + ","
            + JSON.stringify(keycapMuted) + ")"
        )
    }

    function pushLatexToField(tex) {
        if (!root.pageReady) {
            return
        }
        root.syncingFromSource = true
        mathWeb.runJavaScript(
            "typeof setLatex === 'function' && setLatex(" + JSON.stringify(tex || "") + ")",
            function () {
                root.syncingFromSource = false
            }
        )
    }

    function commitCurrent() {
        function finish(tex) {
            const latex = (tex || latexField.text || "").trim()
            root.applied(latex, root.displayMode, root.editRange)
            root.close()
        }

        if (!root.pageReady) {
            finish(latexField.text)
            return
        }
        mathWeb.runJavaScript(
            "typeof getLatex === 'function' ? getLatex() : ''",
            function (result) {
                finish(result)
            }
        )
    }

    onOpened: {
        applyTheme()
        Qt.callLater(function () {
            root.focusEditor()
        })
    }

    onClosed: {
        root.pageReady = false
        root.editRange = null
    }

    Shortcut {
        sequences: [StandardKey.Undo]
        context: Qt.ApplicationShortcut
        enabled: root.opened && !latexField.activeFocus
        onActivated: root.mathUndo()
    }
    Shortcut {
        sequences: [StandardKey.Redo, "Ctrl+Shift+Z"]
        context: Qt.ApplicationShortcut
        enabled: root.opened && !latexField.activeFocus
        onActivated: root.mathRedo()
    }
    // MathLive: Alt+Return adds a matrix row after the current cell.
    Shortcut {
        sequences: ["Alt+Return", "Alt+Enter"]
        context: Qt.ApplicationShortcut
        enabled: root.opened && !latexField.activeFocus
        onActivated: root.mathCommand("addRowAfter")
    }

    QtObject {
        id: equationBridge
        WebChannel.id: "equationBridge"

        function pageReady() {
            root.pageReady = true
            root.applyInitialState()
        }

        function onLatexChanged(tex) {
            if (root.syncingFromSource) {
                return
            }
            root.syncingFromField = true
            if (latexField.text !== tex) {
                latexField.text = tex
            }
            root.syncingFromField = false
        }
    }

    WebChannel {
        id: equationChannel
        registeredObjects: [equationBridge]
    }

    footer: Controls.DialogButtonBox {
        alignment: Qt.AlignRight
        background: null

        Controls.Button {
            text: i18nc("@action", "Cancel")
            onClicked: root.reject()
        }
        Controls.Button {
            text: root.editMode
                  ? i18nc("@action", "Apply")
                  : i18nc("@action", "Insert")
            highlighted: true
            onClicked: root.commitCurrent()
        }
    }

    contentItem: ColumnLayout {
        id: body
        spacing: Kirigami.Units.largeSpacing
        width: root.availableWidth

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Controls.Label {
                text: i18nc("@label", "Formula")
                opacity: 0.65
            }

            Item { Layout.fillWidth: true }

            Controls.ButtonGroup { id: placementGroup }

            Controls.RadioButton {
                Controls.ButtonGroup.group: placementGroup
                text: i18nc("@option", "Inline $…$")
                checked: !root.displayMode
                onToggled: {
                    if (checked) {
                        root.displayMode = false
                        root.focusEditor()
                    }
                }
                Controls.ToolTip.visible: hovered
                Controls.ToolTip.text: i18nc("@info:tooltip", "Formula inside a paragraph.")
            }
            Controls.RadioButton {
                Controls.ButtonGroup.group: placementGroup
                text: i18nc("@option", "Display $$…$$")
                checked: root.displayMode
                onToggled: {
                    if (checked) {
                        root.displayMode = true
                        root.focusEditor()
                    }
                }
                Controls.ToolTip.visible: hovered
                Controls.ToolTip.text: i18nc("@info:tooltip", "Formula on its own centered line.")
            }
        }

        WebEngineView {
            id: mathWeb

            Layout.fillWidth: true
            Layout.preferredHeight: root.editorPaneHeight
            Layout.minimumHeight: root.editorPaneHeight
            Layout.maximumHeight: root.editorPaneHeight
            implicitHeight: root.editorPaneHeight
            implicitWidth: Kirigami.Units.gridUnit * 20

            url: root.pageUrl
            webChannel: equationChannel
            backgroundColor: Kirigami.Theme.backgroundColor
            settings.localContentCanAccessRemoteUrls: false
            settings.localContentCanAccessFileUrls: true
            settings.javascriptEnabled: true
            focus: true

            onLoadingChanged: loadRequest => {
                if (loadRequest.status === WebEngineView.LoadSucceededStatus) {
                    Qt.callLater(function () {
                        if (!root.pageReady) {
                            mathWeb.runJavaScript(
                                "!!window.equationEditorReady",
                                function (ready) {
                                    if (ready) {
                                        root.pageReady = true
                                        root.applyInitialState()
                                    }
                                }
                            )
                        } else {
                            root.focusEditor()
                        }
                    })
                }
            }

            onJavaScriptConsoleMessage: (level, line, message) => {
                if (level === WebEngineView.ErrorMessageLevel) {
                    console.warn("Equation editor:", line, message)
                }
            }
        }

        Controls.ScrollView {
            id: latexScroll

            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 6
            Layout.minimumHeight: Kirigami.Units.gridUnit * 5
            Layout.maximumHeight: Kirigami.Units.gridUnit * 10
            clip: true
            contentWidth: availableWidth

            Controls.ScrollBar.horizontal.policy: Controls.ScrollBar.AlwaysOff
            Controls.ScrollBar.vertical.policy: Controls.ScrollBar.AsNeeded

            Controls.TextArea {
                id: latexField

                width: latexScroll.availableWidth
                font.family: "monospace"
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                persistentSelection: true
                placeholderText: i18nc("@info:placeholder", "LaTeX source…")

                onTextChanged: {
                    if (root.syncingFromField || !root.pageReady) {
                        return
                    }
                    root.pushLatexToField(text)
                }

                onActiveFocusChanged: {
                    if (!activeFocus) {
                        root.focusEditor()
                    }
                }
            }
        }
    }
}
