// DoomApp.qml - Native QtQuick 2.0 DOOM frontend for PSA NAC Wave 3/4.
// Loaded by INTERNET_0006SkinLogic.qml under Applications > Vehicle Apps > DOOM.
// Unloaded cleanly on closeRequested() or after 60s hidden behind another screen.
import QtQuick 2.0
import UiKit 1.0

Item {
    id: root
    signal closeRequested()
    property bool shown: true

    // Bitmask constants matching src/doomgeneric_nac.c
    readonly property int btnUp:         1 << 0
    readonly property int btnDown:       1 << 1
    readonly property int btnLeft:       1 << 2
    readonly property int btnRight:      1 << 3
    readonly property int btnStrafeL:    1 << 4
    readonly property int btnStrafeR:    1 << 5
    readonly property int btnFire:       1 << 6
    readonly property int btnUse:        1 << 7
    readonly property int btnEnter:      1 << 8
    readonly property int btnEsc:        1 << 9
    readonly property int btnMap:        1 << 10
    readonly property int btnRun:        1 << 11
    readonly property int btnWeaponNext: 1 << 12
    readonly property int btnYes:        1 << 13

    property int keyMask: 0
    property int lastSentMask: -1
    property int lastFrame: -1
    property bool engineRunning: false
    property bool vehicleMoving: false
    property bool runLocked: false

    readonly property string runDir: "file:///tmp/nac-doom"

    function writeFile(path, content) {
        var req = new XMLHttpRequest()
        req.open("PUT", path)
        req.send(content)
    }

    function sendDaemonReq(action) {
        writeFile(runDir + "/req", action + "\n")
    }

    function sendEngineCmd(cmd) {
        writeFile(runDir + "/cmd", cmd + "\n")
    }

    function flushKeys() {
        var effective = keyMask | (runLocked ? btnRun : 0)
        if (effective === lastSentMask) return
        lastSentMask = effective
        writeFile(runDir + "/keys", "0x" + effective.toString(16) + "\n")
    }

    function setKeyBit(bit, down) {
        if (down) keyMask = keyMask | bit
        else keyMask = keyMask & ~bit
        flushKeys()
    }

    function pollState() {
        var req = new XMLHttpRequest()
        req.onreadystatechange = function() {
            if (req.readyState !== XMLHttpRequest.DONE) return
            if (!req.responseText) return
            try {
                var st = JSON.parse(req.responseText)
                engineRunning = !!st.running
                vehicleMoving = !!st.moving
                if (st.frame !== undefined && st.frame !== lastFrame && !st.paused) {
                    lastFrame = st.frame
                    // Bust QtQuick image cache via query string while reading ping-pong BMP
                    viewport.source = runDir + "/frame_" + st.buf + ".bmp?f=" + st.frame
                }
            } catch (e) {
                // Ignore partial/transient read
            }
        }
        req.open("GET", runDir + "/state.json")
        req.send()
    }

    Component.onCompleted: {
        sendDaemonReq("START")
        sendEngineCmd("RESUME")
    }

    Component.onDestruction: {
        keyMask = 0
        flushKeys()
        sendEngineCmd("STOP")
        sendDaemonReq("STOP")
    }

    onShownChanged: {
        if (shown) {
            sendEngineCmd("RESUME")
        } else {
            // Immediately pause & release keys on reverse camera or screen switch
            keyMask = 0
            flushKeys()
            sendEngineCmd("PAUSE")
        }
    }

    // Auto-close if hidden behind another NAC screen for 60 seconds
    Timer {
        interval: 60000
        running: !root.shown
        onTriggered: root.closeRequested()
    }

    // ~30 Hz frame poller (only active while visible and parked)
    Timer {
        interval: 33
        repeat: true
        running: root.shown
        onTriggered: root.pollState()
    }

    // Black background letterbox
    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    // DOOM framebuffer viewport (4:3 / 16:10 aspect preserved, crisp nearest-neighbor)
    Image {
        id: viewport
        anchors.centerIn: parent
        width: parent.width
        height: parent.height
        fillMode: Image.PreserveAspectFit
        smooth: false
        cache: false
        asynchronous: false
    }

    // ==================== LEFT MULTI-TOUCH D-PAD ====================
    Item {
        id: dpadArea
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 20
        width: 220
        height: 220
        opacity: 0.72

        Rectangle {
            anchors.centerIn: parent
            width: 210; height: 210; radius: 105
            color: "#33000000"
            border.color: "#88FFFFFF"; border.width: 2
        }

        // Visual direction indicators
        Text { anchors.top: parent.top; anchors.topMargin: 14; anchors.horizontalCenter: parent.horizontalCenter; text: "▲"; color: (root.keyMask & root.btnUp) ? "#FF4444" : "#CCCCCC"; font.pixelSize: 28 }
        Text { anchors.bottom: parent.bottom; anchors.bottomMargin: 14; anchors.horizontalCenter: parent.horizontalCenter; text: "▼"; color: (root.keyMask & root.btnDown) ? "#FF4444" : "#CCCCCC"; font.pixelSize: 28 }
        Text { anchors.left: parent.left; anchors.leftMargin: 18; anchors.verticalCenter: parent.verticalCenter; text: "◀"; color: (root.keyMask & root.btnLeft) ? "#FF4444" : "#CCCCCC"; font.pixelSize: 28 }
        Text { anchors.right: parent.right; anchors.rightMargin: 18; anchors.verticalCenter: parent.verticalCenter; text: "▶"; color: (root.keyMask & root.btnRight) ? "#FF4444" : "#CCCCCC"; font.pixelSize: 28 }

        MultiPointTouchArea {
            anchors.fill: parent
            maximumTouchPoints: 2
            function updateDpad(points) {
                var mask = root.keyMask & ~(root.btnUp | root.btnDown | root.btnLeft | root.btnRight)
                var cx = width / 2
                var cy = height / 2
                for (var i = 0; i < points.length; i++) {
                    var dx = points[i].x - cx
                    var dy = points[i].y - cy
                    if (dy < -24) mask |= root.btnUp
                    if (dy > 24)  mask |= root.btnDown
                    if (dx < -24) mask |= root.btnLeft
                    if (dx > 24)  mask |= root.btnRight
                }
                root.keyMask = mask
                root.flushKeys()
            }
            onPressed: updateDpad(touchPoints)
            onUpdated: updateDpad(touchPoints)
            onReleased: updateDpad(touchPoints)
            onCanceled: {
                root.keyMask = root.keyMask & ~(root.btnUp | root.btnDown | root.btnLeft | root.btnRight)
                root.flushKeys()
            }
        }
    }

    // ==================== RIGHT MULTI-TOUCH ACTION PAD ====================
    Item {
        id: actionArea
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 20
        width: 220
        height: 220
        opacity: 0.78

        // Big FIRE button
        Rectangle {
            id: fireBtn
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: 112; height: 112; radius: 56
            color: (root.keyMask & root.btnFire) ? "#DD2222" : "#88AA1111"
            border.color: "#FF6666"; border.width: 2
            Text { anchors.centerIn: parent; text: "FIRE"; color: "#FFFFFF"; font.pixelSize: 22; font.bold: true }
        }

        // USE / OPEN / ENTER button
        Rectangle {
            id: useBtn
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            width: 88; height: 88; radius: 44
            color: (root.keyMask & root.btnUse) ? "#22AA44" : "#88116622"
            border.color: "#66DD88"; border.width: 2
            Text { anchors.centerIn: parent; text: "USE"; color: "#FFFFFF"; font.pixelSize: 18; font.bold: true }
        }

        // WEAPON cycle button
        Rectangle {
            id: wepBtn
            anchors.right: parent.right
            anchors.top: parent.top
            width: 88; height: 68; radius: 14
            color: (root.keyMask & root.btnWeaponNext) ? "#DD8800" : "#88553300"
            border.color: "#FFBB44"; border.width: 2
            Text { anchors.centerIn: parent; text: "WEP"; color: "#FFFFFF"; font.pixelSize: 18; font.bold: true }
        }

        // ENTER / OK button (for DOOM menus)
        Rectangle {
            id: okBtn
            anchors.left: parent.left
            anchors.top: parent.top
            width: 88; height: 68; radius: 14
            color: (root.keyMask & root.btnEnter) ? "#2266DD" : "#88113366"
            border.color: "#66AAFF"; border.width: 2
            Text { anchors.centerIn: parent; text: "OK"; color: "#FFFFFF"; font.pixelSize: 18; font.bold: true }
        }

        MultiPointTouchArea {
            anchors.fill: parent
            maximumTouchPoints: 3
            function hit(pt, item) {
                return pt.x >= item.x && pt.x <= (item.x + item.width) &&
                       pt.y >= item.y && pt.y <= (item.y + item.height)
            }
            function updateActions(points) {
                var mask = root.keyMask & ~(root.btnFire | root.btnUse | root.btnWeaponNext | root.btnEnter)
                for (var i = 0; i < points.length; i++) {
                    if (hit(points[i], fireBtn)) mask |= root.btnFire
                    if (hit(points[i], useBtn))  mask |= root.btnUse
                    if (hit(points[i], wepBtn))  mask |= root.btnWeaponNext
                    if (hit(points[i], okBtn))   mask |= root.btnEnter
                }
                root.keyMask = mask
                root.flushKeys()
            }
            onPressed: updateActions(touchPoints)
            onUpdated: updateActions(touchPoints)
            onReleased: updateActions(touchPoints)
            onCanceled: {
                root.keyMask = root.keyMask & ~(root.btnFire | root.btnUse | root.btnWeaponNext | root.btnEnter)
                root.flushKeys()
            }
        }
    }

    // ==================== TOP UTILITY BAR ====================
    Row {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 14
        spacing: 10
        opacity: 0.82

        Rectangle {
            width: 74; height: 42; radius: 8
            color: root.runLocked ? "#CC6600" : "#88222222"
            border.color: "#AAAAAA"; border.width: 1
            Text { anchors.centerIn: parent; text: "RUN"; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true }
            MouseArea { anchors.fill: parent; onClicked: { root.runLocked = !root.runLocked; root.flushKeys() } }
        }

        Rectangle {
            width: 74; height: 42; radius: 8
            color: "#88222222"
            border.color: "#AAAAAA"; border.width: 1
            Text { anchors.centerIn: parent; text: "MAP"; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true }
            MouseArea {
                anchors.fill: parent
                onPressed: root.setKeyBit(root.btnMap, true)
                onReleased: root.setKeyBit(root.btnMap, false)
            }
        }

        Rectangle {
            width: 78; height: 42; radius: 8
            color: "#88222222"
            border.color: "#AAAAAA"; border.width: 1
            Text { anchors.centerIn: parent; text: "MENU"; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true }
            MouseArea {
                anchors.fill: parent
                onPressed: root.setKeyBit(root.btnEsc, true)
                onReleased: root.setKeyBit(root.btnEsc, false)
            }
        }

        Rectangle {
            width: 78; height: 42; radius: 8
            color: "#BB991111"
            border.color: "#FF6666"; border.width: 1
            Text { anchors.centerIn: parent; text: "EXIT"; color: "#FFFFFF"; font.pixelSize: 15; font.bold: true }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.sendEngineCmd("STOP")
                    root.sendDaemonReq("STOP")
                    root.closeRequested()
                }
            }
        }
    }

    // ==================== PARKED-ONLY SAFETY INTERLOCK OVERLAY ====================
    Rectangle {
        anchors.fill: parent
        color: "#DD000000"
        visible: root.vehicleMoving
        z: 100

        Column {
            anchors.centerIn: parent
            spacing: 16
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "DOOM PAUSED"
                color: "#FF4444"
                font.pixelSize: 36
                font.bold: true
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Park the vehicle (0 km/h) to resume playing."
                color: "#FFFFFF"
                font.pixelSize: 22
            }
        }
    }
}
