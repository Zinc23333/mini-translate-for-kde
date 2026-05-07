import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15 as QQC2
import org.kde.kirigami 2.20 as Kirigami

Kirigami.FormLayout {
    id: configRoot

    property bool ready: false
    property bool saving: false

    QQC2.TextField {
        id: hiddenField
        visible: false
        onTextChanged: {
            if (ready && !saving) {
                syncModelFromConfig()
            }
        }
    }

    property alias cfg_sourcesJson: hiddenField.text

    onCfg_sourcesJsonChanged: {
        if (ready && !saving) {
            syncModelFromConfig()
        }
    }

    Component.onCompleted: {
        syncModelFromConfig()
        ready = true
    }

    function syncModelFromConfig() {
        var arr = []
        try { arr = JSON.parse(cfg_sourcesJson || "[]") } catch(e) {}
        sourcesModel.clear()
        for (var i = 0; i < arr.length; i++) {
            var s = arr[i]
            sourcesModel.append({
                name: s.name || "",
                enabled: s.enabled !== undefined ? s.enabled : true,
                url: s.url || "",
                method: s.method || "GET",
                body: s.body || "",
                contentType: s.contentType || "",
                headers: s.headers || "",
                resultPath: s.resultPath || ""
            })
        }
        var idx = Math.min(cfg_currentIndex(), Math.max(0, sourcesModel.count - 1))
        currentSourceCombo.currentIndex = idx
        if (sourcesModel.count > 0) {
            loadCurrentSource()
        }
    }

    function cfg_currentIndex() {
        try {
            var arr = JSON.parse(cfg_sourcesJson || "[]")
            return arr.length > 0 ? 0 : 0
        } catch(e) { return 0 }
    }

    function saveCurrentSource() {
        if (sourcesModel.count === 0) return
        var idx = currentSourceCombo.currentIndex
        if (idx < 0 || idx >= sourcesModel.count) return
        saving = true
        sourcesModel.setProperty(idx, "name", nameField.text)
        sourcesModel.setProperty(idx, "enabled", enabledSwitch.checked)
        sourcesModel.setProperty(idx, "url", urlField.text)
        sourcesModel.setProperty(idx, "method", methodPostCheck.checked ? "POST" : "GET")
        sourcesModel.setProperty(idx, "contentType", contentTypeField.text)
        sourcesModel.setProperty(idx, "body", bodyArea.text)
        sourcesModel.setProperty(idx, "headers", headersField.text)
        sourcesModel.setProperty(idx, "resultPath", resultPathField.text)
        saving = false
        syncConfigFromModel()
    }

    function loadCurrentSource() {
        if (sourcesModel.count === 0) return
        var idx = currentSourceCombo.currentIndex
        if (idx < 0 || idx >= sourcesModel.count) return
        var item = sourcesModel.get(idx)
        saving = true
        nameField.text = item.name
        enabledSwitch.checked = item.enabled
        urlField.text = item.url
        methodPostCheck.checked = item.method === "POST"
        contentTypeField.text = item.contentType
        bodyArea.text = item.body
        headersField.text = item.headers
        resultPathField.text = item.resultPath
        saving = false
    }

    function syncConfigFromModel() {
        if (saving) return
        var arr = []
        for (var i = 0; i < sourcesModel.count; i++) {
            var item = sourcesModel.get(i)
            arr.push({
                name: item.name,
                enabled: item.enabled,
                url: item.url,
                method: item.method,
                body: item.body,
                contentType: item.contentType,
                headers: item.headers,
                resultPath: item.resultPath
            })
        }
        saving = true
        cfg_sourcesJson = JSON.stringify(arr)
        saving = false
    }

    function addSource() {
        sourcesModel.append({
            name: i18n("新翻译源"),
            enabled: true,
            url: "",
            method: "POST",
            body: "",
            contentType: "",
            headers: "",
            resultPath: ""
        })
        currentSourceCombo.currentIndex = sourcesModel.count - 1
        syncConfigFromModel()
    }

    function deleteCurrentSource() {
        if (sourcesModel.count === 0) return
        var idx = currentSourceCombo.currentIndex
        sourcesModel.remove(idx)
        if (sourcesModel.count === 0) {
            saving = true
            nameField.text = ""
            enabledSwitch.checked = true
            urlField.text = ""
            methodPostCheck.checked = false
            contentTypeField.text = ""
            bodyArea.text = ""
            headersField.text = ""
            resultPathField.text = ""
            saving = false
        } else {
            currentSourceCombo.currentIndex = Math.min(idx, sourcesModel.count - 1)
        }
        syncConfigFromModel()
    }

    ListModel { id: sourcesModel }

    Kirigami.Heading {
        text: i18n("翻译源设置")
        level: 2
    }

    QQC2.CheckBox {
        id: autoEnterCheck
        text: i18n("按回车自动翻译")
        checked: cfg_autoTranslateOnEnter
        onCheckedChanged: cfg_autoTranslateOnEnter = checked
    }
    property bool cfg_autoTranslateOnEnter: true

    QQC2.CheckBox {
        id: autoPasteCheck
        text: i18n("粘贴文本自动翻译")
        checked: cfg_autoTranslateOnPaste
        onCheckedChanged: cfg_autoTranslateOnPaste = checked
    }
    property bool cfg_autoTranslateOnPaste: true

    ColumnLayout {
        visible: sourcesModel.count === 0
        Layout.fillWidth: true
        spacing: Kirigami.Units.largeSpacing

        Kirigami.PlaceholderMessage {
            Layout.fillWidth: true
            text: i18n("暂无翻译源，请添加")
        }

        QQC2.Button {
            Layout.alignment: Qt.AlignHCenter
            text: i18n("+ 添加翻译源")
            icon.name: "list-add"
            onClicked: addSource()
        }
    }

    RowLayout {
        visible: sourcesModel.count > 0
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        QQC2.Label { text: i18n("当前翻译源:") }

        QQC2.ComboBox {
            id: currentSourceCombo
            Layout.fillWidth: true
            model: sourcesModel
            textRole: "name"
            displayText: sourcesModel.count > 0 ? currentText : i18n("(无)")
            onCurrentIndexChanged: {
                if (!saving) {
                    loadCurrentSource()
                }
            }
        }

        QQC2.Button {
            text: "+"
            implicitWidth: Kirigami.Units.gridUnit * 3
            onClicked: addSource()
        }

        QQC2.Button {
            text: "−"
            implicitWidth: Kirigami.Units.gridUnit * 3
            enabled: sourcesModel.count > 1
            onClicked: deleteCurrentSource()
        }
    }

    ColumnLayout {
        visible: sourcesModel.count > 0
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Separator { Layout.fillWidth: true }

        QQC2.Label { text: i18n("名称:") }
        QQC2.TextField {
            id: nameField
            Layout.fillWidth: true
            placeholderText: i18n("翻译源名称")
            onTextChanged: { if (!saving) saveCurrentSource() }
        }

        RowLayout {
            Layout.fillWidth: true
            QQC2.Label { text: i18n("启用:") }
            QQC2.Switch {
                id: enabledSwitch
                onCheckedChanged: { if (!saving) saveCurrentSource() }
            }
        }

        QQC2.Label { text: i18n("请求URL:") }
        QQC2.TextField {
            id: urlField
            Layout.fillWidth: true
            placeholderText: "https://api.example.com/translate"
            onTextChanged: { if (!saving) saveCurrentSource() }
        }

        RowLayout {
            Layout.fillWidth: true
            QQC2.Label { text: i18n("请求方式:") }
            QQC2.CheckBox {
                id: methodPostCheck
                text: "POST"
                onCheckedChanged: { if (!saving) saveCurrentSource() }
            }
            QQC2.Label {
                text: methodPostCheck.checked ? "POST" : "GET"
                font.bold: true
            }
        }

        QQC2.Label {
            text: i18n("Content-Type:")
            Layout.alignment: Qt.AlignLeft
        }
        QQC2.TextField {
            id: contentTypeField
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignLeft
            placeholderText: methodPostCheck.checked ? "application/json" : ""
            enabled: methodPostCheck.checked
            opacity: methodPostCheck.checked ? 1.0 : 0.3
            onTextChanged: { if (!saving) saveCurrentSource() }
        }

        QQC2.Label {
            text: i18n("请求体:")
            Layout.alignment: Qt.AlignLeft
        }
        QQC2.TextArea {
            id: bodyArea
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignLeft
            Layout.preferredHeight: Kirigami.Units.gridUnit * 6
            placeholderText: methodPostCheck.checked ? '{"q": "{{text}}", "target": "{{target}}"}' : ""
            enabled: methodPostCheck.checked
            opacity: methodPostCheck.checked ? 1.0 : 0.3
            wrapMode: TextEdit.Wrap
            onTextChanged: { if (!saving) saveCurrentSource() }
        }

        QQC2.Label { text: i18n("额外请求头(JSON):") }
        QQC2.TextField {
            id: headersField
            Layout.fillWidth: true
            placeholderText: '{"Authorization": "Bearer xxx"}'
            onTextChanged: { if (!saving) saveCurrentSource() }
        }

        QQC2.Label { text: i18n("结果路径:") }
        QQC2.TextField {
            id: resultPathField
            Layout.fillWidth: true
            placeholderText: "[0][*][0]"
            onTextChanged: { if (!saving) saveCurrentSource() }
        }
    }
}
