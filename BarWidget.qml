import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "TaskModel.js" as TaskModel

BarWidget {
  id: root
  moduleName: "d4c.daily-tasks"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool popupOpen: false
  property bool settingsOpen: false
  readonly property bool opened: popupOpen
  property string currentDateKey: TaskModel.todayKey(new Date())
  property var tasks: []
  property var headerLines: []
  property string pendingSaveContent: ""

  readonly property string homeDir: Quickshell.env("HOME") || "/home/d4c"
  readonly property bool hasConfiguredDir: String(setting("tasksDir", "")).trim().length > 0
  readonly property string configuredDir: String(setting("tasksDir", "~/Documents/djawad-s-vault/01 Daily Notes"))
  readonly property string tasksDir: TaskModel.expandHome(configuredDir, homeDir)
  readonly property string tasksFilePath: tasksDir + "/" + currentDateKey + ".md"

  readonly property int totalCount: tasks.length
  readonly property int doneCount: {
    var count = 0
    for (var i = 0; i < tasks.length; i++) {
      if (tasks[i].done) count++
    }
    return count
  }
  readonly property int remainingCount: Math.max(0, totalCount - doneCount)
  readonly property var formatLocale: Qt.locale(Commons.I18n.formatLocale)

  function open() {
    checkDayRollover()
    popupOpen = true
  }

  function close() {
    popupOpen = false
  }

  function checkDayRollover() {
    var today = TaskModel.todayKey(new Date())
    if (today !== currentDateKey) {
      currentDateKey = today
      tasks = []
      headerLines = []
      pendingSaveContent = ""
      tasksFile.reload()
    }
    midnightTimer.interval = TaskModel.msUntilNextMidnight(new Date())
    midnightTimer.restart()
  }

  function saveTasks() {
    var content = TaskModel.serializeMarkdown(root.tasks, root.currentDateKey, root.headerLines)
    root.pendingSaveContent = content
    if (!mkdirProc.running) {
      mkdirProc.running = true
    }
  }

  function addTask(rawText) {
    var clean = String(rawText || "").replace(/[\r\n]+/g, " ").trim()
    if (clean.length === 0) return
    checkDayRollover()
    var next = root.tasks.slice()
    next.push({ text: clean, done: false })
    root.tasks = next
    saveTasks()
  }

  function toggleTask(index) {
    if (index < 0 || index >= root.tasks.length) return
    var next = root.tasks.slice()
    next[index] = {
      text: next[index].text,
      done: !next[index].done
    }
    root.tasks = next
    saveTasks()
  }

  function deleteTask(index) {
    if (index < 0 || index >= root.tasks.length) return
    var next = root.tasks.slice()
    next.splice(index, 1)
    root.tasks = next
    saveTasks()
  }

  function clearCompleted() {
    var next = []
    for (var i = 0; i < root.tasks.length; i++) {
      if (!root.tasks[i].done) next.push(root.tasks[i])
    }
    if (next.length === root.tasks.length) return
    root.tasks = next
    saveTasks()
  }

  function saveTasksDir(newDir) {
    var clean = String(newDir || "").trim()
    if (clean.length === 0) return

    var entry = { id: root.moduleName }
    for (var key in root.settings) if (key !== "id") entry[key] = root.settings[key]
    entry.tasksDir = clean

    root.settings = entry
    if (root.bar && root.bar.shell && typeof root.bar.shell.updateEntryInline === "function")
      root.bar.shell.updateEntryInline(root.moduleName, entry)

    root.settingsOpen = false
    tasksFile.reload()
    focusTimer.restart()
  }

  onPopupOpenChanged: {
    if (popupOpen) {
      checkDayRollover()
      if (!hasConfiguredDir) {
        settingsOpen = true
        tasksDirInput.text = root.configuredDir
      }
      focusTimer.restart()
    }
  }

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  FileView {
    id: tasksFile
    path: root.tasksFilePath
    watchChanges: true
    printErrors: false

    onLoaded: {
      var parsed = TaskModel.parseMarkdown(tasksFile.text())
      root.tasks = parsed.tasks
      root.headerLines = parsed.headerLines
    }

    onLoadFailed: {
      root.tasks = []
      root.headerLines = []
    }

    onFileChanged: tasksFile.reload()
  }

  Process {
    id: mkdirProc
    command: ["mkdir", "-p", root.tasksDir]
    onExited: function(exitCode) {
      if (exitCode === 0 && root.pendingSaveContent.length > 0) {
        tasksFile.setText(root.pendingSaveContent)
        root.pendingSaveContent = ""
      }
    }
  }

  Timer {
    id: midnightTimer
    interval: TaskModel.msUntilNextMidnight(new Date())
    running: true
    repeat: false
    onTriggered: root.checkDayRollover()
  }

  Timer {
    id: focusTimer
    interval: 30
    repeat: false
    onTriggered: {
      if (!root.popupOpen) return
      if (!root.hasConfiguredDir || root.settingsOpen) tasksDirInput.forceActiveFocus()
      else taskInput.forceActiveFocus()
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    active: root.popupOpen
    text: {
      if (root.totalCount === 0) return "\u{F0132}"
      var doneStr = Commons.I18n.formatNumber(root.doneCount)
      var totalStr = Commons.I18n.formatNumber(root.totalCount)
      if (root.vertical) return "\u{F0132}\n" + doneStr + "/" + totalStr
      return "\u{F0132} " + doneStr + "/" + totalStr
    }
    tooltipText: {
      if (root.totalCount === 0) return TaskModel.sanitizeForTooltip(strings.t("tooltip.empty"))
      if (root.remainingCount === 0) {
        return TaskModel.sanitizeForTooltip(
          strings.t("tooltip.allDone").arg(Commons.I18n.formatNumber(root.totalCount))
        )
      }
      return TaskModel.sanitizeForTooltip(
        strings.tn("tooltip.remaining", root.remainingCount).arg(Commons.I18n.formatNumber(root.remainingCount))
      )
    }
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton) {
        if (root.popupOpen) root.close()
        else root.open()
      }
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: root
    bar: root.bar
    owner: root
    open: root.popupOpen
    contentWidth: panel.fittedContentWidth(Style.space(320))
    contentHeight: panel.fittedContentHeight(contentCol.implicitHeight, Style.space(460))

    ColumnLayout {
      id: contentCol
      width: parent.width
      spacing: Style.space(8)

      Keys.onEscapePressed: root.close()

      RowLayout {
        visible: root.hasConfiguredDir
        Layout.fillWidth: true
        spacing: Style.space(8)

        Text {
          textFormat: Text.PlainText
          text: strings.t("title")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
          Layout.fillWidth: true
        }

        Text {
          textFormat: Text.PlainText
          text: new Date().toLocaleDateString(root.formatLocale, Locale.ShortFormat)
          color: Qt.darker(Commons.Color.popups.text, 1.45)
          font.family: Style.font.family
          font.pixelSize: Style.font.bodySmall
        }

        Button {
          implicitWidth: Style.space(24)
          implicitHeight: Style.space(24)
          text: "\u{F0493}"
          onClicked: {
            root.settingsOpen = !root.settingsOpen
            if (root.settingsOpen) tasksDirInput.text = root.configuredDir
          }
        }
      }

      ColumnLayout {
        visible: root.settingsOpen
        Layout.fillWidth: true
        spacing: Style.space(6)

        Text {
          visible: !root.hasConfiguredDir
          Layout.fillWidth: true
          textFormat: Text.PlainText
          text: strings.t("welcome.title")
          color: Commons.Color.accent
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }

        Text {
          visible: !root.hasConfiguredDir
          Layout.fillWidth: true
          wrapMode: Text.Wrap
          textFormat: Text.PlainText
          text: strings.t("welcome.message")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.bodySmall
        }

        Text {
          visible: root.hasConfiguredDir
          textFormat: Text.PlainText
          text: strings.t("settings.tasksDir")
          color: Commons.Color.popups.text
          font.family: Style.font.family
          font.pixelSize: Style.font.bodySmall
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(6)

          TextField {
            id: tasksDirInput
            Layout.fillWidth: true
            text: root.configuredDir
            placeholderText: strings.t("settings.placeholder")
            onAccepted: root.saveTasksDir(text)
          }

          Button {
            text: root.hasConfiguredDir ? strings.t("settings.save") : strings.t("welcome.save")
            enabled: tasksDirInput.text.trim().length > 0
            onClicked: root.saveTasksDir(tasksDirInput.text)
          }
        }

        PanelSeparator {
          visible: root.hasConfiguredDir
          Layout.fillWidth: true
        }
      }

      RowLayout {
        visible: root.hasConfiguredDir
        Layout.fillWidth: true
        spacing: Style.space(6)

        TextField {
          id: taskInput
          Layout.fillWidth: true
          placeholderText: strings.t("placeholder")
          onAccepted: {
            root.addTask(text)
            text = ""
          }
        }

        Button {
          text: strings.t("add")
          enabled: taskInput.text.trim().length > 0
          onClicked: {
            root.addTask(taskInput.text)
            taskInput.text = ""
            taskInput.forceActiveFocus()
          }
        }
      }

      PanelSeparator {
        visible: root.hasConfiguredDir
        Layout.fillWidth: true
      }

      Text {
        visible: root.hasConfiguredDir && root.tasks.length === 0
        Layout.fillWidth: true
        Layout.topMargin: Style.space(6)
        Layout.bottomMargin: Style.space(6)
        textFormat: Text.PlainText
        text: strings.t("empty")
        color: Qt.darker(Commons.Color.popups.text, 1.45)
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        horizontalAlignment: Text.AlignHCenter
      }

      Flickable {
        id: listFlick
        visible: root.hasConfiguredDir && root.tasks.length > 0
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(taskListCol.implicitHeight, Style.space(260))
        contentHeight: taskListCol.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
          id: taskListCol
          width: listFlick.width
          spacing: Style.space(4)

          Repeater {
            model: root.tasks

            delegate: Rectangle {
              required property int index
              required property var modelData

              width: taskListCol.width
              height: Math.max(Style.space(34), taskLabel.implicitHeight + Style.space(10))
              radius: Style.cornerRadius
              color: rowMouse.containsMouse ? Style.hoverFillFor(Commons.Color.popups.text, Commons.Color.accent) : "transparent"

              MouseArea {
                id: rowMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggleTask(index)
              }

              RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Style.space(6)
                anchors.rightMargin: Style.space(4)
                spacing: Style.space(10)

                Text {
                  textFormat: Text.PlainText
                  text: modelData.done ? "\u{F0132}" : "\u{F0131}"
                  color: modelData.done ? Commons.Color.accent : Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Math.round(Style.font.iconLarge * 1.2)
                }

                Text {
                  id: taskLabel
                  Layout.fillWidth: true
                  textFormat: Text.PlainText
                  text: modelData.text
                  wrapMode: Text.Wrap
                  color: modelData.done ? Qt.darker(Commons.Color.popups.text, 1.65) : Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Style.font.body
                  font.strikeout: modelData.done
                }

                Button {
                  implicitWidth: Style.space(22)
                  implicitHeight: Style.space(22)
                  text: "\u{F0156}"
                  onClicked: root.deleteTask(index)
                }
              }
            }
          }
        }
      }

      RowLayout {
        visible: root.hasConfiguredDir
        Layout.fillWidth: true
        spacing: Style.space(8)

        Text {
          Layout.fillWidth: true
          textFormat: Text.PlainText
          elide: Text.ElideMiddle
          text: root.currentDateKey + ".md"
          color: Qt.darker(Commons.Color.popups.text, 1.65)
          font.family: Style.font.family
          font.pixelSize: Style.font.bodySmall
        }

        Button {
          visible: root.doneCount > 0
          text: strings.t("clearCompleted")
          onClicked: root.clearCompleted()
        }
      }
    }
  }
}
