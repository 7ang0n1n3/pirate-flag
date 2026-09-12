import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Commons

Item {
  id: root

  property string omarchyPath: ""
  property var shell: null
  property var manifest: null
  property bool opened: false
  property bool motionEnabled: true
  property real speed: 1.0
  property real phase: 0

  function open(payloadJson) {
    var payload = ({})
    var encoded = String(payloadJson || "{}")

    if (encoded.length <= 4096) {
      try { payload = JSON.parse(encoded) || ({}) }
      catch (error) { payload = ({}) }
    }

    root.motionEnabled = payload.motion !== false
    var requestedSpeed = Number(payload.speed)
    root.speed = isFinite(requestedSpeed)
      ? Math.max(0.2, Math.min(2.5, requestedSpeed))
      : 1.0
    root.opened = true
  }

  function close() { root.opened = false }

  Timer {
    interval: 50
    repeat: true
    running: root.opened && root.motionEnabled
    onTriggered: root.phase = (root.phase + 0.16 * root.speed) % (Math.PI * 200)
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      id: window
      required property var modelData

      screen: modelData
      visible: root.opened
      anchors { top: true; bottom: true; left: true; right: true }
      color: "#05070b"
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.namespace: "io-github-7ang0n1n3-pirate-flag"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: root.opened
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None

      Item {
        id: surface
        anchors.fill: parent
        focus: root.opened

        Connections {
          target: root
          function onOpenedChanged() {
            if (root.opened)
              Qt.callLater(function() { surface.forceActiveFocus() })
          }
        }

        Keys.onEscapePressed: function(event) {
          root.close()
          event.accepted = true
        }

        Rectangle { anchors.fill: parent; color: "#05070b" }

        Repeater {
          model: 46
          Rectangle {
            required property int index
            readonly property int seed: (index * 47 + 19) % 101
            x: (seed / 101) * surface.width
            y: (((index * 71 + 11) % 97) / 97) * surface.height
            width: index % 9 === 0 ? 2 : 1
            height: width
            color: index % 7 === 0 ? "#354052" : "#18202e"
            opacity: 0.35 + (index % 4) * 0.12
          }
        }

        Canvas {
          id: flag
          width: 320
          height: 180
          anchors.centerIn: parent
          scale: Math.min(surface.width / width, surface.height / height)
          antialiasing: false
          renderStrategy: Canvas.Threaded

          function waveY(gx, gy) {
            var reach = gx / 104
            var vertical = 0.45 + gy / 90
            return Math.sin(gx * 0.19 - root.phase) * (0.7 + reach * 2.2) * vertical
              + Math.sin(gx * 0.075 - root.phase * 0.58 + gy * 0.05) * reach * 1.1
          }

          function tornEnd(gy) {
            var edge = 103 - Math.floor(Math.abs(gy - 27.5) * 0.08)
            if (gy < 3) return 87 + gy * 5
            if (gy > 52) return 88 + (55 - gy) * 4
            if (gy >= 8 && gy <= 11) edge -= (gy === 9 || gy === 10) ? 10 : 5
            if (gy >= 18 && gy <= 22) edge -= gy === 20 ? 15 : 7
            if (gy >= 31 && gy <= 35) edge -= gy === 33 ? 12 : 6
            if (gy >= 43 && gy <= 48) edge -= (gy === 45 || gy === 46) ? 18 : 8
            return edge - ((gy * 13) % 4)
          }

          function segmentDistance(px, py, ax, ay, bx, by) {
            var vx = bx - ax
            var vy = by - ay
            var lengthSquared = vx * vx + vy * vy
            var t = ((px - ax) * vx + (py - ay) * vy) / lengthSquared
            t = Math.max(0, Math.min(1, t))
            var dx = px - (ax + t * vx)
            var dy = py - (ay + t * vy)
            return Math.sqrt(dx * dx + dy * dy)
          }

          function bonePixel(gx, gy) {
            var shaftA = segmentDistance(gx, gy, 28, 39, 76, 49) <= 1.45
            var shaftB = segmentDistance(gx, gy, 31, 49, 73, 35) <= 1.45
            var knobs = Math.hypot(gx - 27, gy - 37.5) < 2.7
              || Math.hypot(gx - 27, gy - 40.5) < 2.7
              || Math.hypot(gx - 77, gy - 47.5) < 2.7
              || Math.hypot(gx - 77, gy - 50.5) < 2.7
              || Math.hypot(gx - 29.5, gy - 47.5) < 2.7
              || Math.hypot(gx - 32.5, gy - 51) < 2.7
              || Math.hypot(gx - 71.5, gy - 33.5) < 2.7
              || Math.hypot(gx - 74.5, gy - 36.5) < 2.7
            return shaftA || shaftB || knobs
          }

          function skullPixel(gx, gy) {
            var dx = gx - 52
            var dy = gy - 20
            var cranium = (dx * dx) / 175 + (dy * dy) / 116 <= 1
            var cheek = gy >= 19 && gy <= 29
              && Math.abs(gx - 52) <= 10 - Math.max(0, gy - 24) * 0.8
            var jaw = gy >= 27 && gy <= 35 && Math.abs(gx - 52) <= 6
            var silhouette = cranium || cheek || jaw
            var leftEye = ((gx - 46) * (gx - 46)) / 17
              + ((gy - 20.5) * (gy - 20.5)) / 12 < 1
            var rightEye = ((gx - 58) * (gx - 58)) / 17
              + ((gy - 20.5) * (gy - 20.5)) / 12 < 1
            var nose = gy >= 24 && gy <= 28 && Math.abs(gx - 52) <= (gy - 23) * 0.55
            var mouthGap = gy === 31 && gx >= 47 && gx <= 57
            var toothGap = gy >= 32 && gy <= 35 && gx % 3 === 0
            return silhouette && !leftEye && !rightEye && !nose && !mouthGap && !toothGap
          }

          function flagPixel(ctx, gx, gy, color, cellW, cellH, originX, originY) {
            var x = originX + gx * cellW
            var y = originY + gy * cellH + waveY(gx, gy)
            ctx.fillStyle = color
            ctx.fillRect(Math.floor(x), Math.floor(y), Math.ceil(cellW + 0.45), Math.ceil(cellH + 0.8))
          }

          onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.imageSmoothingEnabled = false
            var originX = 41
            var originY = 35
            var cellW = 2.38
            var cellH = 1.92

            ctx.fillStyle = "#020305"
            ctx.fillRect(23, 18, 10, 150)
            ctx.fillStyle = "#536174"
            ctx.fillRect(25, 18, 6, 150)
            ctx.fillStyle = "#9aa6b5"
            ctx.fillRect(26, 18, 2, 150)
            ctx.fillStyle = "#c7d0d8"
            ctx.fillRect(22, 13, 12, 6)
            ctx.fillRect(25, 8, 6, 6)
            ctx.fillStyle = "#1c2430"
            for (var wrap = 25; wrap < 164; wrap += 11) {
              ctx.fillRect(22, wrap, 12, 3)
              ctx.fillRect(25, wrap + 3, 7, 2)
            }

            for (var gy = 0; gy < 56; gy++) {
              var end = tornEnd(gy)
              for (var gx = 0; gx <= end; gx++) {
                var fold = Math.sin(gx * 0.21 - root.phase) * 0.5 + 0.5
                var cloth = fold > 0.82 ? "#202a38"
                  : (fold < 0.18 ? "#080b11" : "#111722")
                if ((gy + gx * 3) % 31 === 0) cloth = "#2c3747"
                flagPixel(ctx, gx, gy, cloth, cellW, cellH, originX, originY)
              }
            }

            for (gy = 0; gy < 56; gy++) {
              end = tornEnd(gy)
              for (gx = 0; gx <= end; gx++) {
                if (bonePixel(gx, gy))
                  flagPixel(ctx, gx, gy, "#d9e0df", cellW, cellH, originX, originY)
              }
            }

            for (gy = 5; gy < 38; gy++) {
              for (gx = 37; gx < 67; gx++) {
                if (skullPixel(gx, gy))
                  flagPixel(ctx, gx, gy, "#edf1e9", cellW, cellH, originX, originY)
              }
            }

            ctx.fillStyle = "#707e8f"
            for (gy = 1; gy < 55; gy += 4) {
              var seamY = originY + gy * cellH + waveY(1, gy)
              ctx.fillRect(originX + 2, Math.floor(seamY), 2, 3)
            }
          }

          Connections {
            target: root
            function onPhaseChanged() { flag.requestPaint() }
            function onOpenedChanged() { if (root.opened) flag.requestPaint() }
          }

          Component.onCompleted: requestPaint()
        }

        Rectangle {
          anchors.horizontalCenter: parent.horizontalCenter
          anchors.bottom: parent.bottom
          anchors.bottomMargin: Math.max(18, parent.height * 0.035)
          width: dismissText.implicitWidth + 28
          height: dismissText.implicitHeight + 16
          color: "#bf1e2e"
          border.width: Math.max(2, Math.round(surface.height / 540))
          border.color: "#f4e9d2"

          Text {
            id: dismissText
            anchors.centerIn: parent
            text: "CLICK / ESC TO LOWER FLAG"
            color: "#fff8e7"
            font.family: "monospace"
            font.bold: true
            font.pixelSize: Math.max(12, Math.round(surface.height * 0.018))
          }
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: root.close()
        }
      }
    }
  }
}
