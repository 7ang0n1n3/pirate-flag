import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Item {
  id: root

  property string omarchyPath: ""
  property var shell: null
  property var manifest: null
  property bool opened: false
  property bool motionEnabled: true
  property real speed: 1.0
  property real phase: 0
  readonly property string midiPath: decodeURIComponent(
    String(Qt.resolvedUrl("Hoist The Colours.mid")).replace(/^file:\/\//, ""))

  function startAudio() {
    audioRestart.stop()
    if (audioProcess.running)
      return

    audioProcess.exec([
      "ffplay",
      "-nodisp",
      "-autoexit",
      "-loglevel", "warning",
      "-f", "libmodplug",
      "-af", "acrusher=bits=6:mix=0.8,volume=0.65",
      root.midiPath
    ])
  }

  function stopAudio() {
    audioRestart.stop()
    if (audioProcess.running)
      audioProcess.running = false
  }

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
    root.startAudio()
  }

  function close() {
    root.opened = false
    root.stopAudio()
  }

  Process {
    id: audioProcess

    onExited: function(exitCode) {
      // A clean exit means the song ended. Failures stay stopped so a missing
      // or incompatible ffplay cannot create a rapid restart loop.
      if (root.opened && exitCode === 0)
        audioRestart.restart()
    }
  }

  Timer {
    id: audioRestart
    interval: 100
    repeat: false
    onTriggered: root.startAudio()
  }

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
      color: "transparent"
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

          function skeletonPixel(gx, gy) {
            var dx = gx - 31
            var dy = gy - 11
            var skull = (dx * dx) / 19 + (dy * dy) / 22 <= 1
              || (gy >= 12 && gy <= 16 && Math.abs(gx - 31) <= 3)
            var eye = gy >= 10 && gy <= 12 && (gx === 29 || gx === 33)
            var nose = gy === 13 && gx === 31
            var jawGap = gy === 15 && gx >= 29 && gx <= 33 && gx % 2 === 1
            var skullFace = skull && !eye && !nose && !jawGap

            var neck = gy >= 16 && gy <= 18 && Math.abs(gx - 31) <= 1
            var spine = gy >= 18 && gy <= 34 && Math.abs(gx - 31) <= 1
            var shoulder = segmentDistance(gx, gy, 23, 20, 39, 20) <= 1.25
            var ribs = false
            for (var row = 21; row <= 29; row += 3) {
              var spread = 7 - Math.floor((row - 21) / 3)
              var leftRib = segmentDistance(gx, gy, 31, row + 1, 31 - spread, row) <= 0.85
              var rightRib = segmentDistance(gx, gy, 31, row + 1, 31 + spread, row) <= 0.85
              ribs = ribs || leftRib || rightRib
            }

            var leftArm = segmentDistance(gx, gy, 24, 20, 18, 25) <= 1.25
              || segmentDistance(gx, gy, 18, 25, 13, 18) <= 1.15
            var rightArm = segmentDistance(gx, gy, 38, 20, 44, 25) <= 1.25
              || segmentDistance(gx, gy, 44, 25, 52, 18) <= 1.15
            var hands = Math.hypot(gx - 13, gy - 17) <= 2
              || Math.hypot(gx - 52, gy - 17) <= 2

            var pelvis = gy >= 32 && gy <= 36
              && Math.abs(gx - 31) <= 5 - Math.abs(gy - 34)
            var pelvisGap = gy === 34 && Math.abs(gx - 31) <= 1
            var leftLeg = segmentDistance(gx, gy, 28, 36, 25, 49) <= 1.45
            var rightLeg = segmentDistance(gx, gy, 34, 36, 37, 49) <= 1.45
            var feet = segmentDistance(gx, gy, 22, 50, 27, 49) <= 1.2
              || segmentDistance(gx, gy, 36, 49, 41, 50) <= 1.2

            // A crooked flintlock silhouette in the raised left hand.
            var pistol = segmentDistance(gx, gy, 12, 17, 10, 12) <= 1.1
              || segmentDistance(gx, gy, 10, 12, 14, 9) <= 1.05
              || (gy === 9 && gx >= 13 && gx <= 17)

            return skullFace || neck || spine || shoulder || ribs || leftArm
              || rightArm || hands || (pelvis && !pelvisGap) || leftLeg
              || rightLeg || feet || pistol
          }

          function cutlassPixel(gx, gy) {
            var grip = segmentDistance(gx, gy, 50, 20, 54, 16) <= 1.4
            var guard = segmentDistance(gx, gy, 50, 16, 56, 20) <= 0.9
            var blade = segmentDistance(gx, gy, 54, 16, 66, 5) <= 1.05
            var tip = segmentDistance(gx, gy, 66, 5, 70, 4) <= 0.8
            return grip || guard || blade || tip
          }

          function redMarkPixel(gx, gy) {
            var arrowShaft = segmentDistance(gx, gy, 67, 12, 73, 25) <= 1
            var arrowHead = segmentDistance(gx, gy, 73, 25, 68, 22) <= 1.1
              || segmentDistance(gx, gy, 73, 25, 75, 19) <= 1.1

            var hx = gx - 82
            var hy = gy - 33
            var heartLobe = Math.hypot(hx + 3, hy + 2) <= 3.5
              || Math.hypot(hx - 3, hy + 2) <= 3.5
            var heartPoint = hy >= 0 && hy <= 8 && Math.abs(hx) <= 7 - hy
            var drops = Math.hypot(gx - 77, gy - 46) <= 2.3
              || Math.hypot(gx - 94, gy - 43) <= 1.9
              || (gx >= 90 && gx <= 94 && gy >= 50 && gy <= 53)

            return arrowShaft || arrowHead || heartLobe || heartPoint || drops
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
            var originX = 18
            var originY = 35
            var cellW = 2.72
            var cellH = 1.92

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

            for (gy = 3; gy < 53; gy++) {
              end = tornEnd(gy)
              for (gx = 6; gx <= Math.min(end, 56); gx++) {
                if (skeletonPixel(gx, gy))
                  flagPixel(ctx, gx, gy, "#e8e4d5", cellW, cellH, originX, originY)
              }
            }

            for (gy = 2; gy < 24; gy++) {
              for (gx = 48; gx < 72; gx++) {
                if (cutlassPixel(gx, gy))
                  flagPixel(ctx, gx, gy, "#f3efe0", cellW, cellH, originX, originY)
              }
            }

            for (gy = 8; gy < 55; gy++) {
              end = tornEnd(gy)
              for (gx = 63; gx <= Math.min(end, 98); gx++) {
                if (redMarkPixel(gx, gy))
                  flagPixel(ctx, gx, gy, "#c92732", cellW, cellH, originX, originY)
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

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: root.close()
        }
      }
    }
  }

  Component.onDestruction: root.stopAudio()
}
