import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.LocalStorage 2.15
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components 3.0 as PC3
import org.kde.kirigami 2.20 as Kirigami

PlasmoidItem {
    id: root

    preferredRepresentation: compactRepresentation

    property bool showHistory: false
    property var currentXhr: null

    compactRepresentation: MouseArea {
        id: compactRoot
        hoverEnabled: true

        implicitWidth: PlasmaCore.Units.iconSizes.smallMedium
        implicitHeight: PlasmaCore.Units.iconSizes.smallMedium

        Kirigami.Icon {
            anchors.centerIn: parent
            width: PlasmaCore.Units.iconSizes.smallMedium
            height: PlasmaCore.Units.iconSizes.smallMedium
            source: "translate"
        }

        onClicked: {
            root.expanded = !root.expanded
        }
    }

    fullRepresentation: ColumnLayout {
        id: popupRoot
        Layout.preferredWidth: PlasmaCore.Units.gridUnit * 20
        Layout.preferredHeight: PlasmaCore.Units.gridUnit * 22
        Layout.minimumWidth: PlasmaCore.Units.gridUnit * 18
        Layout.minimumHeight: PlasmaCore.Units.gridUnit * 18
        spacing: PlasmaCore.Units.smallSpacing
        clip: true

        Component.onCompleted: {
            historyDb.loadIntoModel()
            sourceTextArea.forceActiveFocus()
        }

        function translate() {
            var text = sourceTextArea.text.trim()
            if (text === "") return

            if (currentXhr) {
                currentXhr.abort()
                currentXhr = null
                translateBtn.text = i18n("翻译")
                translateBtn.icon.name = "edit-find-replace"
                return
            }

            translateBtn.text = i18n("停止")
            translateBtn.icon.name = "process-stop"

            var sourceLang = sourceCombo.currentValue
            var targetLang = targetCombo.currentValue
            api.translate(text, sourceLang, targetLang, function(result, partial) {
                resultTextArea.text = result
                if (!partial) {
                    currentXhr = null
                    translateBtn.text = i18n("翻译")
                    translateBtn.icon.name = "edit-find-replace"
                    if (result && !result.startsWith("解析失败") && !result.startsWith("网络错误") && !result.startsWith("请求失败")) {
                        historyDb.save(text, result,
                            sourceCombo.model[sourceCombo.currentIndex].text,
                            targetCombo.model[targetCombo.currentIndex].text)
                    }
                }
            })
        }

        function swapLanguages() {
            var srcIdx = sourceCombo.currentIndex
            var tgtIdx = targetCombo.currentIndex
            sourceCombo.currentIndex = tgtIdx
            targetCombo.currentIndex = srcIdx
        }

        function pasteFromClipboard() {
            sourceTextArea.paste()
            if (plasmoid.configuration.autoTranslateOnPaste) {
                autoTranslateTimer.restart()
            }
        }

        function loadHistoryItem(item) {
            sourceTextArea.text = item.sourceText
            resultTextArea.text = item.translatedText
            for (var i = 0; i < sourceCombo.model.length; i++) {
                if (sourceCombo.model[i].text === item.sourceLang) {
                    sourceCombo.currentIndex = i
                    break
                }
            }
            for (var j = 0; j < targetCombo.model.length; j++) {
                if (targetCombo.model[j].text === item.targetLang) {
                    targetCombo.currentIndex = j
                    break
                }
            }
            showHistory = false
            sourceTextArea.forceActiveFocus()
        }

        function clearAllHistory() {
            historyDb.clearAll()
        }

        // ===== Top Bar =====
        RowLayout {
            Layout.fillWidth: true
            spacing: PlasmaCore.Units.smallSpacing

            // --- Translate mode: language selectors ---
            RowLayout {
                visible: !showHistory
                Layout.fillWidth: true
                spacing: PlasmaCore.Units.smallSpacing

                PC3.ComboBox {
                    id: sourceCombo
                    Layout.fillWidth: true
                    model: [
                        { text: i18n("自动检测"), value: "auto" },
                        { text: "中文", value: "zh-CN" },
                        { text: "English", value: "en" },
                        { text: "日本語", value: "ja" },
                        { text: "한국어", value: "ko" },
                        { text: "Français", value: "fr" },
                        { text: "Deutsch", value: "de" },
                        { text: "Español", value: "es" },
                        { text: "Русский", value: "ru" },
                        { text: "Português", value: "pt" },
                        { text: "Italiano", value: "it" },
                        { text: "العربية", value: "ar" },
                        { text: "Tiếng Việt", value: "vi" },
                        { text: "ไทย", value: "th" }
                    ]
                    textRole: "text"
                    valueRole: "value"
                    currentIndex: plasmoid.configuration.sourceIndex || 0
                    onCurrentValueChanged: {
                        plasmoid.configuration.sourceIndex = currentIndex
                    }

                    Component.onCompleted: {
                        currentIndex = plasmoid.configuration.sourceIndex || 0
                    }
                }

                PC3.Button {
                    implicitWidth: PlasmaCore.Units.gridUnit * 3
                    implicitHeight: implicitWidth
                    text: "⇄"
                    hoverEnabled: true
                    onClicked: swapLanguages()
                    QQC2.ToolTip {
                        text: i18n("交换语言")
                        visible: parent.hovered
                    }
                }

                PC3.ComboBox {
                    id: targetCombo
                    Layout.fillWidth: true
                    model: [
                        { text: "中文", value: "zh-CN" },
                        { text: "English", value: "en" },
                        { text: "日本語", value: "ja" },
                        { text: "한국어", value: "ko" },
                        { text: "Français", value: "fr" },
                        { text: "Deutsch", value: "de" },
                        { text: "Español", value: "es" },
                        { text: "Русский", value: "ru" },
                        { text: "Português", value: "pt" },
                        { text: "Italiano", value: "it" },
                        { text: "العربية", value: "ar" },
                        { text: "Tiếng Việt", value: "vi" },
                        { text: "ไทย", value: "th" }
                    ]
                    textRole: "text"
                    valueRole: "value"
                    currentIndex: plasmoid.configuration.targetIndex || 0
                    onCurrentValueChanged: {
                        plasmoid.configuration.targetIndex = currentIndex
                    }

                    Component.onCompleted: {
                        currentIndex = plasmoid.configuration.targetIndex || 0
                    }
                }
            }

            // --- History mode: header ---
            RowLayout {
                visible: showHistory
                Layout.fillWidth: true

                PC3.Button {
                    text: "← " + i18n("返回")
                    onClicked: showHistory = false
                }
                Item { Layout.fillWidth: true }
                PC3.Button {
                    text: i18n("清空记录")
                    icon.name: "edit-delete"
                    onClicked: {
                        clearAllHistory()
                    }
                }
            }
        }

        // ===== Content Area =====
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // --- Translate Mode ---
            ColumnLayout {
                anchors.fill: parent
                visible: !showHistory
                spacing: PlasmaCore.Units.smallSpacing

                QQC2.ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    QQC2.TextArea {
                        id: sourceTextArea
                        width: parent.width
                        placeholderText: i18n("输入要翻译的文本...")
                        wrapMode: TextEdit.Wrap
                        clip: true
                        Keys.onPressed: function(event) {
                            if (event.key === Qt.Key_Return && !(event.modifiers & Qt.ShiftModifier)) {
                                if (plasmoid.configuration.autoTranslateOnEnter) {
                                    event.accepted = true
                                    popupRoot.translate()
                                }
                            }
                            if (event.key === Qt.Key_Escape) {
                                sourceTextArea.text = ""
                                resultTextArea.text = ""
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: PlasmaCore.Units.smallSpacing

                    PC3.Button {
                        id: pasteBtn
                        text: i18n("粘贴")
                        icon.name: "edit-paste"
                        onClicked: pasteFromClipboard()
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    PC3.Button {
                        id: clearBtn
                        text: i18n("清空")
                        icon.name: "edit-clear"
                        onClicked: {
                            sourceTextArea.text = ""
                            resultTextArea.text = ""
                            sourceTextArea.forceActiveFocus()
                        }
                    }

                    PC3.Button {
                        id: translateBtn
                        text: i18n("翻译")
                        icon.name: "edit-find-replace"
                        highlighted: true
                        onClicked: popupRoot.translate()
                    }
                }

                PC3.Label {
                    text: i18n("翻译结果:")
                    font.weight: Font.Bold
                }

                QQC2.ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    QQC2.TextArea {
                        id: resultTextArea
                        width: parent.width
                        readOnly: true
                        wrapMode: TextEdit.Wrap
                        clip: true
                        placeholderText: i18n("翻译结果将显示在这里...")
                        selectByMouse: true

                        QQC2.Menu {
                            id: resultContextMenu
                            QQC2.MenuItem {
                                text: i18n("复制")
                                icon.name: "edit-copy"
                                onTriggered: {
                                    resultTextArea.selectAll()
                                    resultTextArea.copy()
                                    resultTextArea.deselect()
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            onClicked: {
                                resultContextMenu.x = mouse.x
                                resultContextMenu.y = mouse.y
                                resultContextMenu.open()
                            }
                        }
                    }
                }
            }

            // --- History Mode ---
            ColumnLayout {
                anchors.fill: parent
                visible: showHistory
                spacing: PlasmaCore.Units.smallSpacing

                PC3.Label {
                    text: i18n("翻译历史")
                    font.weight: Font.Bold
                }

                ListView {
                    id: historyListView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    model: historyModel
                    clip: true
                    spacing: PlasmaCore.Units.smallSpacing

                    delegate: PC3.ItemDelegate {
                        width: ListView.view.width
                        contentItem: ColumnLayout {
                            spacing: PlasmaCore.Units.smallSpacing / 2

                            PC3.Label {
                                text: model.sourceText
                                elide: Text.ElideRight
                                maximumLineCount: 2
                                wrapMode: Text.Wrap
                                font.weight: Font.Bold
                            }

                            RowLayout {
                                PC3.Label {
                                    text: "→"
                                    color: PlasmaCore.Theme.disabledTextColor
                                }
                                PC3.Label {
                                    Layout.fillWidth: true
                                    text: model.translatedText
                                    elide: Text.ElideRight
                                    maximumLineCount: 2
                                    wrapMode: Text.Wrap
                                    color: PlasmaCore.Theme.highlightColor
                                }
                            }

                            PC3.Label {
                                text: model.sourceLang + " → " + model.targetLang
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize - 2
                                color: PlasmaCore.Theme.disabledTextColor
                            }
                        }

                        onClicked: {
                            popupRoot.loadHistoryItem(model)
                        }
                    }

                    PC3.Label {
                        anchors.centerIn: parent
                        text: i18n("暂无翻译记录")
                        visible: historyModel.count === 0
                        color: PlasmaCore.Theme.disabledTextColor
                    }
                }
            }
        }

        // ===== Bottom Bar =====
        PC3.Button {
            Layout.fillWidth: true
            text: showHistory ? i18n("返回翻译") : i18n("历史记录")
            icon.name: showHistory ? "go-previous" : "view-history"
            flat: true
            onClicked: showHistory = !showHistory
        }
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("翻译剪贴板")
            icon.name: "edit-paste"
            onTriggered: {
                root.expanded = true
                pasteAndTranslateTimer.start()
            }
        }
    ]

    Timer {
        id: pasteAndTranslateTimer
        interval: 300
        onTriggered: {
            sourceTextArea.paste()
            if (plasmoid.configuration.autoTranslateOnPaste) {
                translateTimer.start()
            }
        }
    }

    Timer {
        id: translateTimer
        interval: 100
        onTriggered: {
            popupRoot.translate()
        }
    }

    Timer {
        id: autoTranslateTimer
        interval: 600
        onTriggered: {
            if (sourceTextArea.text.trim().length > 0) {
                popupRoot.translate()
            }
        }
    }

    // ===== Translation API (multi-source) =====
    QtObject {
        id: api

        function jsonEscape(s) {
            return s.replace(/\\/g, "\\\\")
                    .replace(/"/g, '\\"')
                    .replace(/\n/g, "\\n")
                    .replace(/\r/g, "\\r")
                    .replace(/\t/g, "\\t")
        }

        function fillTemplate(template, text, target, source) {
            return template
                .replace(/\{\{text\}\}/g, jsonEscape(text))
                .replace(/\{\{text_url\}\}/g, encodeURIComponent(text))
                .replace(/\{\{target\}\}/g, target)
                .replace(/\{\{source\}\}/g, source)
        }

        function resolvePath(obj, path) {
            if (!path || !obj) return ""
            var current = obj
            var i = 0
            while (i < path.length) {
                if (path[i] === ".") {
                    i++
                    var key = ""
                    while (i < path.length && path[i] !== "." && path[i] !== "[") {
                        key += path[i]; i++
                    }
                    if (current && typeof current === "object" && key in current) {
                        current = current[key]
                    } else { return "" }
                } else if (path[i] === "[") {
                    i++
                    var idxStr = ""
                    while (i < path.length && path[i] !== "]") {
                        idxStr += path[i]; i++
                    }
                    if (i < path.length) i++
                    if (idxStr === "*") {
                        if (Array.isArray(current)) {
                            var remaining = path.substring(i)
                            var result = ""
                            for (var j = 0; j < current.length; j++) {
                                result += resolvePath(current[j], remaining)
                            }
                            return result
                        }
                        return ""
                    } else {
                        var n = parseInt(idxStr)
                        if (Array.isArray(current) && !isNaN(n) && n < current.length) {
                            current = current[n]
                        } else { return "" }
                    }
                } else {
                    var key = ""
                    while (i < path.length && path[i] !== "." && path[i] !== "[") {
                        key += path[i]; i++
                    }
                    if (typeof current === "object" && key in current) {
                        current = current[key]
                    } else { return "" }
                }
            }
            return current !== null && current !== undefined ? String(current) : ""
        }

        function translate(text, sourceLang, targetLang, callback) {
            var sourcesJson = plasmoid.configuration.sourcesJson
            var sources = []
            try { sources = JSON.parse(sourcesJson) } catch(e) {}

            var idx = plasmoid.configuration.currentSourceIndex || 0
            if (idx >= sources.length) idx = 0
            var sourceConfig = sources.length > 0 ? sources[idx] : null
            if (sourceConfig && !sourceConfig.enabled) {
                sourceConfig = null
                for (var i = 0; i < sources.length; i++) {
                    if (sources[i].enabled) {
                        sourceConfig = sources[i]
                        break
                    }
                }
            }

            if (!sourceConfig) {
                callback(i18n("错误: 没有启用的翻译源，请在设置中配置"), false)
                return
            }

            var url = fillTemplate(sourceConfig.url, text, targetLang, sourceLang)
            var method = sourceConfig.method || "GET"
            var body = fillTemplate(sourceConfig.body || "", text, targetLang, sourceLang)
            var contentType = sourceConfig.contentType || ""
            var headers = {}
            try { headers = JSON.parse(sourceConfig.headers || "{}") } catch(e) {}

            try {
                var bodyObj = JSON.parse(body)
                if (bodyObj.stream === true) {
                    bodyObj.stream = false
                    body = JSON.stringify(bodyObj)
                }
            } catch(e) {}

            var xhr = new XMLHttpRequest()
            xhr.open(method, url, true)
            root.currentXhr = xhr

            if (contentType) {
                xhr.setRequestHeader("Content-Type", contentType)
            }
            for (var key in headers) {
                xhr.setRequestHeader(key, headers[key])
            }

            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    root.currentXhr = null
                    if (xhr.status === 200) {
                        try {
                            var json = JSON.parse(xhr.responseText)
                            if (json.error) {
                                callback(i18n("API错误: ") + (json.error.message || JSON.stringify(json.error)), false)
                                return
                            }
                            var result = resolvePath(json, sourceConfig.resultPath || "")
                            if (result) {
                                callback(result, false)
                            } else {
                                var respPreview = xhr.responseText.substring(0, 200)
                                callback(i18n("结果路径 '%1' 无匹配. 响应: %2",
                                    sourceConfig.resultPath || "(空)", respPreview), false)
                            }
                        } catch (e) {
                            callback(i18n("解析失败: ") + e.toString(), false)
                        }
                    } else if (xhr.status === 0) {
                        callback(i18n("网络错误: 请检查网络连接"), false)
                    } else {
                        callback(i18n("请求失败: HTTP ") + xhr.status, false)
                    }
                }
            }
            xhr.send(method === "POST" ? body : null)
        }
    }

    // ===== History Database =====
    QtObject {
        id: historyDb

        function init() {
            var db = LocalStorage.openDatabaseSync("mini-translate", "1.0", "Translation history", 500000)
            db.transaction(function(tx) {
                tx.executeSql("CREATE TABLE IF NOT EXISTS history(" +
                    "id INTEGER PRIMARY KEY AUTOINCREMENT," +
                    "sourceText TEXT," +
                    "translatedText TEXT," +
                    "sourceLang TEXT," +
                    "targetLang TEXT," +
                    "timestamp INTEGER)")
            })
        }

        function save(sourceText, translatedText, sourceLang, targetLang) {
            init()
            var db = LocalStorage.openDatabaseSync("mini-translate", "1.0", "Translation history", 500000)
            var now = Math.floor(Date.now() / 1000)
            db.transaction(function(tx) {
                tx.executeSql("DELETE FROM history WHERE sourceText=? AND translatedText=?",
                    [sourceText, translatedText])
                tx.executeSql("INSERT INTO history(sourceText, translatedText, sourceLang, targetLang, timestamp) VALUES(?,?,?,?,?)",
                    [sourceText, translatedText, sourceLang, targetLang, now])
                tx.executeSql("DELETE FROM history WHERE id NOT IN (SELECT id FROM history ORDER BY timestamp DESC LIMIT 200)")
            })
            loadIntoModel()
        }

        function loadIntoModel() {
            historyModel.clear()
            init()
            var db = LocalStorage.openDatabaseSync("mini-translate", "1.0", "Translation history", 500000)
            db.transaction(function(tx) {
                var rs = tx.executeSql("SELECT * FROM history ORDER BY timestamp DESC LIMIT 200")
                for (var i = 0; i < rs.rows.length; i++) {
                    var item = rs.rows.item(i)
                    historyModel.append({
                        sourceText: item.sourceText,
                        translatedText: item.translatedText,
                        sourceLang: item.sourceLang,
                        targetLang: item.targetLang,
                        timestamp: item.timestamp
                    })
                }
            })
        }

        function clearAll() {
            init()
            var db = LocalStorage.openDatabaseSync("mini-translate", "1.0", "Translation history", 500000)
            db.transaction(function(tx) {
                tx.executeSql("DELETE FROM history")
            })
            historyModel.clear()
        }
    }

    ListModel {
        id: historyModel
    }
}
