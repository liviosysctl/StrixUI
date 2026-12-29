// Every QML component on one board, for a look and for the render test.
//   qml -I design-system/qml design-system/qml/gallery.qml        (Qt's qml tool)
//   cargo strixui render-qml                                       (PNG of every album into build/renders/)
// Another plate: qml -I design-system/qml design-system/qml/gallery.qml -- --plate=nocturne:venice
import QtQuick
import Strix

Rectangle {
    id: board

    width: 1360
    height: picker.y + picker.height + 40
    color: Theme.background

    Component.onCompleted: {
        const plate = Qt.application.arguments.find(a => a.startsWith("--plate="))
        if (plate) Theme.show(...plate.slice(8).split(":"))
    }

    component Caption: Label { textStyle: "caption"; color: Theme.textMuted }

    // The moon of a clear night, up on the left: everything on the board stands in its light
    Binding { target: Theme; property: "sky"; value: ({ sun: { x: 0.8, y: 1.2, alt: -40 }, moon: { x: 0.41, y: 0.18, alt: 50, lit: 0.93 } }) }

    Wallpaper { x: 928; y: 0; width: 432; height: 300; dim: true }
    Column {
        x: 952; y: 20
        spacing: 6
        Wordmark { }
        Plate { width: 360; wrapMode: Text.WordWrap; text: Theme.plateCaption }
    }

    Row {
        id: controls
        x: 32
        y: 28
        spacing: 56

        // ------------------------------------------------------------ column 1
        Column {
            spacing: 18
            width: 360

            Caption { text: "Buttons" }
            Row {
                spacing: 8
                Button { text: "Install"; variant: "primary" }
                Button { text: "Check"; loading: true }
                Button { text: "Cancel"; variant: "quiet" }
            }
            Row {
                spacing: 8
                Button { text: "Erase disk"; variant: "danger"; iconName: "trash-2" }
                Button { text: "Later"; enabled: false }
                IconButton { iconName: "power"; danger: true }
                IconButton { iconName: "settings" }
                IconButton { iconName: "bell"; checkable: true; checked: true }
            }

            Caption { text: "Fields" }
            TextField { label: "Name"; placeholderText: "strix"; help: "Lowercase letters and digits" }
            TextField { label: "Password"; text: "nocte"; echoMode: TextInput.Password; error: "Wrong password" }
            SearchField { width: 300; KeyCaps { keys: "Super Space"; ink: Theme.textFaint } }
            TextField { shape: "line"; width: 200; placeholderText: "Password" }

            Caption { text: "Choices" }
            Row {
                spacing: 16
                Switch { text: "Keep this theme"; checked: true }
                Switch { text: "Off" }
            }
            Row {
                spacing: 16
                CheckBox { text: "Wi-Fi"; checked: true }
                CheckBox { text: "Bluetooth" }
                RadioButton { text: "Dark"; checked: true }
                RadioButton { text: "Light" }
            }
            Segmented { model: ["Dark", { text: "Light", enabled: false }, "Auto"]; currentIndex: 0 }
            Slider { width: 280; iconName: "volume-2"; value: 0.62 }

            Caption { text: "The light of the sky" }
            Row {
                spacing: 14
                Repeater { model: [0, 0.25, 0.5, 0.75, 1]; Phase { required property real modelData; width: 28; height: 28; full: modelData } }
            }
            Ruler { width: 320; low: 0.25; high: 0.7; two: 1 }
            Ticker { textStyle: "clock"; text: "21:40"; layer.enabled: true; layer.effect: Letters { at: Qt.point(0.2, 0.7) } }
        }

        // ------------------------------------------------------------ column 2
        Column {
            spacing: 18
            width: 424

            Caption { text: "Progress" }
            ProgressBar { width: 300; value: 0.62; label: "Downloading"; valueText: "62%" }
            ProgressBar { width: 300; indeterminate: true }
            Row {
                spacing: 24
                Ring { value: 0.08; label: "CPU" }
                Ring { value: 0.24; label: "RAM" }
                Ring { value: 0.71; label: "Disk" }
            }

            Caption { text: "Badges and keys" }
            Row {
                spacing: 8
                Badge { text: "new" }
                Badge { text: "3"; kind: "count" }
                Badge { text: "live"; kind: "accent"; iconName: "video" }
                Badge { text: "failed"; kind: "error" }
                Dot { anchors.verticalCenter: parent.verticalCenter; live: true }
                KeyCaps { keys: "Super Shift Return" }
            }

            Caption { text: "List" }
            Item {
                width: 400
                height: rows.height
                Glide { target: first }
                Column {
                    id: rows
                    width: 400
                    ListRow { id: first; width: 400; text: "Ghostty"; iconName: "terminal"; detail: "Super Return"; selected: true; glide: true }
                    ListRow { width: 400; text: "Files"; iconName: "folder"; detail: "Super E"; glide: true }
                    ListRow { width: 400; text: "Settings"; iconName: "settings"; glide: true; Entrance { delay: Theme.stagger } }
                }
            }

            Caption { text: "Search" }
            Surface {
                width: 424
                height: 96
                elevation: "panel"
                Column {
                    x: 4; y: 6
                    SearchHit { width: 416; text: "Theme picker"; iconName: "palette"; hits: [0, 1, 2, 3, 4]; path: ["Style", "Theme"]; keys: "Super G"; selected: true }
                    SearchHit { width: 416; text: "strix-theme set nocturne"; kind: "command"; iconName: "square-terminal"; path: ["Command"] }
                }
            }
        }

        // ------------------------------------------------------------ column 3
        Column {
            spacing: 18
            width: 400
            topPadding: 300

            Caption { text: "Notification and OSD" }
            Notification { width: 320; title: "Update ready"; body: "Strix 0.2 is downloaded. Restart to finish."; time: "now"; actions: ["Restart", "Later"] }
            Notification { width: 320; title: "Battery low"; body: "8% left. Plug in the charger."; time: "1 min"; urgency: "critical"; iconName: "triangle-alert" }
            Osd { value: 0.62 }

            Caption { text: "Info and settings" }
            InfoBlock { title: "strix"; model: [["OS", "Strix 0.1"], ["Album", Theme.albums[Theme.album].name], ["Shell", "Quickshell"]] }
            SettingRow { width: 400; title: "Change plate"; text: "Another plate of the album every 10 minutes"; Switch { checked: true } }
            SettingRow { width: 400; title: "Wallpaper"; text: "Lock screen"; last: true; Button { text: "Choose" } }
        }
    }

    Row {
        id: larger
        x: 32
        y: controls.y + controls.height + 40
        spacing: 32

        Column {
            spacing: 10
            Caption { text: "Top bar parts" }
            Row {
                spacing: Theme.space1
                ChipGroup {
                    Chip { plate: false; iconName: "search" }
                    Chip { plate: false; text: "Wed 11 Nov  09:41" }
                    Chip {
                        plate: false
                        Icon { name: "cpu"; anchors.verticalCenter: parent.verticalCenter }
                        Label { text: "8%"; textStyle: "value"; anchors.verticalCenter: parent.verticalCenter }
                        Icon { name: "memory-stick"; anchors.verticalCenter: parent.verticalCenter }
                        Label { text: "24%"; textStyle: "value"; anchors.verticalCenter: parent.verticalCenter }
                    }
                }
                Workspaces { count: 5; current: 1; used: [0, 3]; anchors.verticalCenter: parent.verticalCenter }
            }
            Caption { text: "Dock" }
            Item {
                width: 300; height: Theme.control + 2 * Theme.space1
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Theme.border }
                EdgeDock {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    out: true
                    Chip { plate: false; iconName: "layout-grid"; text: "Apps" }
                    Chip { plate: false; iconName: "music"; text: "Music" }
                    Chip { plate: false; iconName: "cpu"; text: "8%" }
                }
            }
            Caption { text: "Calendar" }
            Calendar { month: new Date(2026, 10, 1); today: new Date(2026, 10, 11) }
        }

        Column {
            spacing: 10
            Caption { text: "Window" }
            WindowFrame {
                width: 360; height: 150; title: "Store"; subtitle: "Apps from nixpkgs"
                Label { text: "Zen is installed."; color: Theme.textMuted }
            }
            MediaPlayer { title: "Nocturne in E-flat"; artist: "Chopin, op. 9 no. 2"; position: 74; length: 271; playing: true }
        }

        Column {
            spacing: 10
            Caption { text: "Panel of the top bar" }
            Panel {
                width: 340
                joins: "none"
                reading: "62"
                unit: "%"
                caption: "Volume, speakers"
                aside: Switch { checked: true }
                PanelSection { title: "Output"; summary: "Speakers" }
                PanelSection { title: "Input"; summary: "Built-in microphone"; open: true
                    ListRow { width: parent.width; text: "Built-in microphone"; selected: true }
                    ListRow { width: parent.width; text: "Headset" }
                }
            }
            HotkeyRow { width: 440; action: "Theme picker"; target: "Themes and wallpapers"; keys: "Super G"; tail: "reset" }
        }
    }

    // ------------------------------------------------------------ patterns: one component for each job of an app
    Rectangle { x: 32; y: larger.y + larger.height + 32; width: 1296; height: Theme.lineHair; color: Theme.border }
    Column {
        id: patterns
        x: 32
        y: larger.y + larger.height + 56
        spacing: 32

        Row {
            spacing: 60

            Column {
                spacing: 14
                width: 540

                Caption { text: "Table" }
                Table {
                    width: 520
                    height: 6 * Theme.control
                    columns: [{ title: "Instance", role: "id", mono: true, width: 130 }, { title: "Role", role: "role", fill: true },
                              { title: "Host", role: "host", width: 110 }, { title: "Memory", role: "mem", numeric: true, sort: "gib", width: 90 }]
                    model: [{ id: "git-01", role: "Forgejo", host: "hv-01", mem: "1.4 GiB", gib: 1.4 },
                            { id: "bot-01", role: "GLaDOS", host: "hv-01", mem: "0.6 GiB", gib: 0.6 },
                            { id: "mon-01", role: "Beszel, Gatus", host: "hv-02", mem: "0.3 GiB", gib: 0.3 },
                            { id: "ai-01", role: "Local models", host: "hv-03", mem: "13.1 GiB", gib: 13.1 },
                            { id: "game-01", role: "Minecraft", host: "hv-02", mem: "6.0 GiB", gib: 6 }]
                    sortRole: "gib"
                    descending: true
                    currentIndex: 1
                }
                Caption { text: "Properties" }
                Properties {
                    width: 520
                    model: [{ heading: "Instance" }, { label: "Role", value: "Forgejo, mirrors of GitHub" }, { label: "Address", value: "192.0.2.20", mono: true },
                            { label: "Image", value: "strix-server 0.4", mono: true }, { heading: "Backup" }, { label: "Last", value: "Today 04:12, 3 of 9 volumes" }]
                }
                Caption { text: "Notice and source" }
                Notice { width: 520; kind: "offline"; text: "Forgejo cannot be reached. Showing the state from 11:32."; action: "Retry" }
                Notice { width: 520; kind: "done"; text: "The mirror of strix-plan is up to date." }
                Row {
                    spacing: 24
                    Source { service: "Beszel" }
                    Source { service: "Forgejo"; status: "stale"; time: "11:32" }
                    Source { service: "Incus"; status: "offline"; time: "11:32" }
                }
                Caption { text: "Empty state" }
                EmptyState { width: 520; title: "Nothing is broken."; text: "New tickets from Gatus and from you land here."; action: "New ticket" }
            }

            Column {
                spacing: 14
                width: 300

                Caption { text: "Agenda" }
                Agenda {
                    width: 300
                    now: "10:40"
                    days: [{ title: "Today", note: "Thursday 10 December", events: [
                               { time: "08:00", title: "Pitch rehearsal", note: "School", color: Theme.chart2, past: true, readOnly: true },
                               { time: "13:30", title: "Backup check", note: "Homelab", color: Theme.chart3 },
                               { time: "19:00", title: "Game night", note: "Friends", color: Theme.chart4 }] },
                           { title: "Friday", note: "11 December", events: [
                               { allDay: true, title: "Holiday plans", note: "Family", color: Theme.chart5 }] }]
                }
                Caption { text: "Metric" }
                Metric { width: 300; label: "CPU, hv-01"; value: "8"; unit: "%"; values: [12, 9, 14, 8, 11, 7, 9, 8]; note: "Quiet for the last hour" }
                Metric {
                    width: 300; label: "Memory, ai-01"; value: "13.1"; unit: "GiB"
                    values: [9.8, 10.2, 10.1, 11.0, 11.6, 12.4, 12.9, 13.1]; limit: 12
                    warning: true; note: "Over 12 GiB for 9 minutes"
                }
                Caption { text: "Tags, references, people" }
                Row { spacing: 6; Tag { text: "incident" } Tag { text: "backup"; interactive: true } }
                Row {
                    spacing: 4
                    Label { text: "Fixed in"; color: Theme.textMuted }
                    Reference { iconName: "ticket"; text: "#142" }
                }
                References {
                    width: 300
                    model: [{ iconName: "server", text: "git-01", note: "Incus" }, { iconName: "file-text", text: "Backups", note: "Docs" },
                            { iconName: "ticket", text: "#12", note: "Forgejo", stale: true }]
                }
                Person { name: "Livio"; note: "owner" }
                Person { name: "GLaDOS"; bot: true; note: "agent" }
                People { model: [{ name: "Livio" }, { name: "Alex" }, { name: "Sam" }]; note: "3 playing" }
            }

            Column {
                spacing: 14
                width: 316

                Caption { text: "Timeline" }
                Timeline {
                    width: 316
                    model: [{ kind: "state", iconName: "circle-alert", who: "n8n", text: "opened this from the alert backup-failed", time: "04:12" },
                            { kind: "event", iconName: "tag", who: "n8n", text: "added incident and backup", time: "04:12" },
                            { kind: "comment", who: "GLaDOS", bot: true, text: "found the same fingerprint in #12", time: "04:13", body: "The upload stopped after 3 of 9 volumes. Last time it went through in parts." },
                            { kind: "comment", who: "livio", time: "07:02", body: "Run it in parts again." },
                            { kind: "state", iconName: "circle-check", who: "livio", text: "solved this", time: "Fri 08:14" }]
                }
                Caption { text: "Approval" }
                Approval {
                    width: 316
                    asker: "GLaDOS"; bot: true; seconds: 300; verb: "Deploy"
                    title: "Deploy Forgejo 13.0.2 to git-01"; text: "The instance restarts; pushes wait for about 20 seconds."
                }
                Approval {
                    width: 316
                    asker: "n8n"; bot: true; decision: "approved"
                    title: "Delete 14 old snapshots on hv-02"; text: "Frees 38 GiB."
                    outcomes: ({ approved: "Deleted at 09:12 by livio." })
                }
            }
        }

        Column {
            spacing: 14
            Caption { text: "Log stream" }
            LogStream {
                width: 1296
                height: 220
                title: "git-01, journal"
                lines: ListModel {
                    ListElement { time: "11:41:52"; host: "forgejo"; level: "info"; text: "Mirror of strix-plan updated, 3 commits" }
                    ListElement { time: "11:41:58"; host: "caddy"; level: "info"; text: "GET /liviosysctl/StrixUI 200 in 41 ms" }
                    ListElement { time: "11:42:03"; host: "forgejo"; level: "warning"; text: "Mirror of StrixOS took 14 s, limit is 10 s" }
                    ListElement { time: "11:42:07"; host: "systemd"; level: "info"; text: "Started backup of /var/lib/forgejo" }
                    ListElement { time: "11:42:31"; host: "restic"; level: "error"; text: "Upload to Proton Drive failed: 429 too many requests" }
                    ListElement { time: "11:42:32"; host: "restic"; level: "info"; text: "Next try in 10 minutes" }
                }
            }
        }
    }

    // ------------------------------------------------------------ the owl and its signs
    Rectangle { x: 32; y: patterns.y + patterns.height + 28; width: 1296; height: Theme.lineHair; color: Theme.border }
    Column {
        id: marks
        x: 32
        y: patterns.y + patterns.height + 44
        spacing: 14
        Caption { text: "The owl: as it stands, asleep, wide open, something wrong, a third done, and its signs" }
        Row {
            spacing: 36
            StrixMark { width: 200 }
            StrixMark { width: 96; anchors.verticalCenter: parent.verticalCenter }
            StrixMark { width: 44; anchors.verticalCenter: parent.verticalCenter }
            StrixMark { width: 20; anchors.verticalCenter: parent.verticalCenter }
            StrixMark { width: 96; open: 0; anchors.verticalCenter: parent.verticalCenter }
            StrixMark { width: 96; wide: 1; anchors.verticalCenter: parent.verticalCenter }
            StrixMark { width: 96; bad: true; anchors.verticalCenter: parent.verticalCenter }
            StrixMark { width: 96; progress: 0.33; anchors.verticalCenter: parent.verticalCenter }
            WaitOwl { width: 96; running: false; anchors.verticalCenter: parent.verticalCenter }
        }
        Row {
            spacing: 32
            Repeater {
                model: ["start", "login", "locked", "terminal", "homelab", "git", "backup", "update", "settings", "search", "files", "albums", "network", "music", "notifications", "passwords", "power"]
                StrixMark { required property string modelData; width: 44; height: 44; sign: modelData }
            }
        }
        Caption { text: "The butler: as he stands, in his sizes, and in every mood; the last one is the owl he becomes" }
        Row {
            spacing: 36
            StrixButler { width: 200 }
            StrixButler { width: 96; anchors.verticalCenter: parent.verticalCenter }
            StrixButler { width: 64; anchors.verticalCenter: parent.verticalCenter }
            StrixButler { width: 30; anchors.verticalCenter: parent.verticalCenter }
            StrixButler { width: 20; anchors.verticalCenter: parent.verticalCenter }
        }
        Row {
            spacing: 36
            Repeater {
                // Each held in the middle of what he does
                model: [["greeting", 1.1], ["listening", 1], ["thinking", 1], ["talking", 1.24], ["done", 1.1], ["fault", 2.5], ["asleep", 2]]
                StrixButler {
                    id: held
                    required property var modelData
                    width: 96
                    running: false
                    loudness: 0.8
                    // A mood that happens once begins when he is seen
                    Timer { interval: 200; running: true; onTriggered: { held.mood = held.modelData[0]; held.tick(held.modelData[1]) } }
                }
            }
            StrixButler { width: 96; owl: true }
        }
        Contours { width: 640; height: 260; sign: "search"; title: "Nothing matches"; text: "Another word finds it."; action: "Show all" }
    }

    // ------------------------------------------------------------ the desktop: plate, lens, widgets on their grid
    Rectangle { x: 32; y: marks.y + marks.height + 28; width: 1296; height: Theme.lineHair; color: Theme.border }
    Caption { x: 32; y: marks.y + marks.height + 44; text: "Desktop: the plate, the lens and the widgets on their grid, while they are arranged: a dial, a load, a battery, a signal, a cover" }
    Item {
        id: desk
        x: 32
        y: marks.y + marks.height + 72
        width: 1296
        height: 696
        clip: true
        Wallpaper { id: wall; anchors.fill: parent }
        Lens { area: wall; value: 0.51; title: "Updating"; text: "7 of 14 packages" }
        // Each kind drawn for what it shows, and laid out for its shape
        Component {
            id: todos
            Widget {
                Column {
                    spacing: Theme.space2
                    Label { text: "To-dos"; textStyle: "subtitle" }
                    CheckBox { text: "Renew the certificate" }
                    CheckBox { text: "Push the bar spacing fix"; checked: true }
                    CheckBox { text: "Order thermal paste" }
                }
            }
        }
        Component {
            id: timer
            Widget {
                Dial {
                    anchors.fill: parent
                    seconds: 21 * 60 + 40
                    running: true
                    Label { anchors.centerIn: parent; text: "21:40"; textStyle: "title" }
                }
            }
        }
        Component {
            id: load
            Widget {
                id: w
                Column {
                    width: parent.width
                    Label { text: "Processor"; textStyle: "caption"; color: Theme.textMuted }
                    Label { text: "34 %"; textStyle: "emblem" }
                }
                Trace {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: parent.height - 72
                    values: [0.12, 0.1, 0.14, 0.3, 0.52, 0.41, 0.22, 0.18, 0.2, 0.16, 0.12, 0.13, 0.35, 0.62, 0.71, 0.48, 0.3, 0.28, 0.25, 0.31, 0.34]
                    span: 30
                }
            }
        }
        Component {
            id: battery
            Widget {
                Charge { width: 150; height: 60; value: 0.76; charging: true }
                Column {
                    x: 174
                    Label { text: "76 %"; textStyle: "emblem" }
                    Label { text: "Charging, full in 40 min"; textStyle: "caption"; color: Theme.textMuted }
                }
                Hatch { anchors.bottom: parent.bottom; width: parent.width; height: 22; value: 0.31 }
            }
        }
        Component {
            id: wifi
            Widget {
                Signal { width: 56; height: 42; strength: 0.7 }
                Column {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    Label { width: parent.width; text: "Home"; textStyle: "subtitle"; elide: Text.ElideRight }
                    Label { text: "Wi-Fi, 70 %"; textStyle: "caption"; color: Theme.textMuted }
                }
            }
        }
        Component {
            id: playing
            Widget {
                padding: 0
                Cover { anchors.fill: parent; radius: Theme.radiusLg; source: Theme.wallpapers + "nocturne-venice.jpg" }
            }
        }
        WidgetGrid {
            anchors.fill: parent
            anchors.margins: Theme.space4
            arranging: true
            types: ({ todos: { name: "To-dos", w: 4, h: 3, component: todos }, timer: { name: "Timer", w: 2, h: 2, component: timer },
                      load: { name: "System", w: 4, h: 2, component: load }, battery: { name: "Battery", w: 4, h: 2, component: battery },
                      wifi: { name: "Network", w: 2, h: 2, component: wifi }, playing: { name: "Now playing", w: 2, h: 2, component: playing },
                      notes: { name: "Note", w: 4, h: 2, component: todos } })
            layout: [{ id: "todos", type: "todos", col: 0, row: 0, w: 4, h: 3 }, { id: "timer", type: "timer", col: 9, row: 0, w: 2, h: 2 },
                     { id: "load", type: "load", col: 11, row: 0, w: 2, h: 2 }, { id: "battery", type: "battery", col: 9, row: 2, w: 4, h: 2 },
                     { id: "wifi", type: "wifi", col: 0, row: 4, w: 2, h: 2 }, { id: "playing", type: "playing", col: 2, row: 4, w: 2, h: 2 }]
            onChanged: (l) => layout = l
        }
    }

    // ------------------------------------------------------------ the theme picker over the dimmed desktop
    Item {
        id: picker
        x: 32
        y: desk.y + desk.height + 28
        width: 1296
        height: 660
        clip: true
        Wallpaper { anchors.fill: parent; dim: true }
        AlbumPicker { anchors.fill: parent; nextIn: 462 }
    }
}
