// The login screen, drawn by its own small Quickshell instance.
//
// The desktop Shell builds every window on one GUI thread, and that thread is
// busy for the whole time the login screen is up. Anything animated from
// inside it stands still exactly when it matters, so the spinner lives here
// instead: this config draws the LOS logo and loading indicator. The background
// is a light or dark gradient, or the picture chosen in Settings → Theme →
// Desktop arrival. Started by kos-shell.service in parallel with the Shell,
// stopped by StartupSplash.qml once the arrival animation begins.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
// Quickshell rejects script imports that traverse outside this shell root.
// The sibling file is a symlink to the canonical shared policy; deployment
// follows it and installs a regular file.
import "SplashBackgroundPolicy.mjs" as SplashBackground

ShellRoot {
    id: root

    // The desktop's dark/light decision is a KOS appearance rule, not just the
    // KDE palette: the glass styles stay dark unless they opt into following
    // the appearance mode. Read the persisted settings so the splash matches
    // the selected appearance and starts dark on a fresh installation.
    SystemPalette {
        id: palette
        colorGroup: SystemPalette.Active
    }
    readonly property bool paletteDark: palette.window.r * 0.2126
        + palette.window.g * 0.7152 + palette.window.b * 0.0722 < 0.5

    readonly property string appearanceFile: {
        const stateHome = String(Quickshell.env("XDG_STATE_HOME") || "")
        const base = stateHome.length > 0 ? stateHome
            : String(Quickshell.env("HOME") || "") + "/.local/state"
        return base + "/quickshell/kos/appearance/config.json"
    }
    property bool dark: true

    // The picture chosen in Settings → Theme → Desktop arrival. This process
    // starts before the desktop's appearance service exists, so it reads the
    // fields straight from the same appearance file. A hand-edited or stale
    // value falls back to the solid surface: the mode must be "image" and the
    // path must be a local absolute path before it reaches Image.source.
    property string splashBackgroundMode: "solid"
    property string splashBackgroundImage: ""
    readonly property string splashImage: SplashBackground.imageSource(
        splashBackgroundMode, splashBackgroundImage)

    FileView {
        path: root.appearanceFile
        preload: true
        printErrors: false
        onLoadedChanged: if (loaded) root.readAppearance(text())
    }

    function readAppearance(raw) {
        try {
            const settings = JSON.parse(raw)
            const resolved = settings.themeMode === "dark" ? true
                : settings.themeMode === "light" ? false : paletteDark
            dark = (settings.shellStyle === "material"
                || settings.glassFollowsAppearanceMode === true)
                ? resolved : true
            const background = SplashBackground.resolveBackground(
                settings.splashBackgroundMode, settings.splashBackgroundImage)
            splashBackgroundMode = background.mode
            splashBackgroundImage = background.image
        } catch (_) {
            // Keep the default dark surface.
        }
    }

    Variants {
        model: Quickshell.screens
        delegate: PanelWindow {
            id: splashSurface
            required property var modelData
            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            exclusiveZone: 0
            // Above the Shell's own surfaces and Plasma's splash so the login
            // screen is the only thing on screen until the arrival starts.
            WlrLayershell.namespace: "kos-splash"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            anchors { top: true; left: true; right: true; bottom: true }
            // Click-through: the session is already usable underneath.
            mask: Region {}

            // A visible picture is always dimmed black, so the spinner and the
            // signature switch to light ink no matter which appearance the
            // solid surface would have used. Without a picture this is just
            // the light/dark appearance decision.
            readonly property bool lightInk: root.dark || pictureLayer.visible

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0; color: root.dark ? "#141727" : "#fffaf6" }
                    GradientStop { position: 1; color: root.dark ? "#1d2137" : "#f4e6dd" }
                }
            }
            // The chosen picture, dimmed so the spinner and the signature keep
            // their contrast on any photo. A 60% black scrim keeps white ink
            // above 4.5:1 even when the photo is pure white. A picture has no
            // guaranteed luminance, so this layer always uses the scrim and
            // light ink rather than following the appearance; the solid
            // surface keeps its light/dark pairing. Both appear at once, so
            // the ink never flips before there is a picture behind it.
            Item {
                id: pictureLayer
                anchors.fill: parent
                visible: picture.status === Image.Ready
                Image {
                    id: picture
                    anchors.fill: parent
                    source: root.splashImage
                    // Bound the decode to the surface's physical pixel box;
                    // Qt keeps the source aspect ratio. PreserveAspectCrop can
                    // make one decoded dimension larger than the box for an
                    // extreme aspect ratio, but this still avoids decoding a
                    // large photo at full resolution while the desktop builds.
                    sourceSize: Qt.size(
                        Math.max(1, Math.ceil(width * Screen.devicePixelRatio)),
                        Math.max(1, Math.ceil(height * Screen.devicePixelRatio)))
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                    smooth: true
                }
                Rectangle {
                    anchors.fill: parent
                    color: "#000000"
                    opacity: 0.60
                }
            }
            Item {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 69
                width: 44
                height: 44
                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 900
                    loops: Animation.Infinite
                    running: true
                }
                Repeater {
                    model: 3
                    delegate: Rectangle {
                        width: 9
                        height: 9
                        radius: 4.5
                        color: splashSurface.lightInk ? "#ff7844" : "#a13c18"
                        opacity: [1, 0.6, 0.25][index]
                        x: 22 - width / 2
                            + Math.cos((index * 120 - 90) * Math.PI / 180) * 14
                        y: 22 - height / 2
                            + Math.sin((index * 120 - 90) * Math.PI / 180) * 14
                    }
                }
            }
            Column {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -20
                spacing: 12

                Image {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 88
                    height: 88
                    source: "los-logo.svg"
                    sourceSize: Qt.size(176, 176)
                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "LOS"
                    color: splashSurface.lightInk ? "#f9f3ef" : "#141727"
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                    font.letterSpacing: 3
                }
            }
        }
    }

    // Fallback if the Shell never reaches its arrival animation (crash, stuck
    // service): do not keep an invisible full-screen surface alive forever.
    Timer {
        interval: 30000
        running: true
        onTriggered: Qt.quit()
    }
}
