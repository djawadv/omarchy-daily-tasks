.pragma library

function pad2(n) {
  return n < 10 ? "0" + n : String(n)
}

function todayKey(date) {
  var d = date || new Date()
  return d.getFullYear() + "-" + pad2(d.getMonth() + 1) + "-" + pad2(d.getDate())
}

function msUntilNextMidnight(date) {
  var now = date || new Date()
  var next = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1, 0, 0, 1, 0)
  return Math.max(1000, next.getTime() - now.getTime())
}

function expandHome(path, homeDir) {
  var p = String(path || "~/Documents/djawad-s-vault/01 Daily Notes").trim()
  var home = String(homeDir || "").replace(/\/+$/, "")
  if (p === "~") return home
  if (p.indexOf("~/") === 0) p = home + p.slice(1)
  return p.replace(/\/+$/, "")
}

function parseMarkdown(content) {
  var tasks = []
  var headerLines = []
  var seenTask = false
  var lines = String(content || "").split(/\r?\n/)

  for (var i = 0; i < lines.length; i++) {
    var line = lines[i]
    var match = line.match(/^\s*[-*]\s+\[([ xX])\]\s+(.*)$/)
    if (match) {
      seenTask = true
      var text = String(match[2] || "").trim()
      if (text.length > 0) {
        tasks.push({
          text: text,
          done: match[1].toLowerCase() === "x"
        })
      }
    } else if (!seenTask) {
      headerLines.push(line)
    }
  }

  while (headerLines.length > 0 && headerLines[headerLines.length - 1].trim() === "") {
    headerLines.pop()
  }

  return {
    tasks: tasks,
    headerLines: headerLines
  }
}

function serializeMarkdown(tasks, dateKey, headerLines) {
  var lines = []
  if (headerLines && headerLines.length > 0) {
    for (var i = 0; i < headerLines.length; i++) {
      lines.push(headerLines[i])
    }
  } else {
    lines.push("# Daily Tasks — " + String(dateKey || todayKey(new Date())))
  }
  lines.push("")

  var list = tasks || []
  for (var j = 0; j < list.length; j++) {
    var item = list[j]
    var mark = item.done ? "x" : " "
    var cleanText = String(item.text || "").replace(/[\r\n]+/g, " ").trim()
    if (cleanText.length > 0) {
      lines.push("- [" + mark + "] " + cleanText)
    }
  }

  return lines.join("\n") + "\n"
}

function sanitizeForTooltip(text) {
  return String(text || "")
    .replace(/[\r\n\t]+/g, " ")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .trim()
}
