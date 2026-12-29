// What StrixButler does, and that it does nothing when there is nothing to do.
//   qmltestrunner -input tools/tests -import design-system/qml
// It needs a display with OpenGL (one that only the processor draws will do), or its pictures stay empty.
import QtQuick
import QtTest
import Strix

Item {
    id: page
    width: 480
    height: 320

    property int frames: 0
    Connections { target: page.Window.window; function onAfterAnimating() { page.frames++ } }
    Component { id: butler; StrixButler { x: 80; y: 60; width: 200 } }

    TestCase {
        name: "StrixButler"
        when: windowShown

        /// What he said was over, in its order
        property var said: []
        function stands(some) {
            said = []
            const b = createTemporaryObject(butler, page, some || {})
            verify(b)
            b.over.connect(what => said.push(what))
            wait(50)
            return b
        }
        /// He goes through so many seconds at once
        function through(b, seconds) { for (let i = 0; i < seconds * 50; i++) b.tick(0.02) }
        function cleanup() { Theme.reducedMotion = false }

        function test_at_rest_nothing_runs() {
            const b = stands({ breathes: true })
            page.frames = 0
            wait(500)
            verify(page.frames > 5)
            b.breathes = false
            tryVerify(() => !b.moves, 1000)
            wait(200)
            page.frames = 0
            wait(1000)
            compare(page.frames, 0)
        }
        function test_breathing_is_asked_for() {
            const b = stands({ breathes: true })
            verify(b.moves)
            b.breathes = false
            tryVerify(() => !b.moves, 1000)
        }

        function test_moods_that_happen_once_data() { return [{ tag: "greeting" }, { tag: "done" }, { tag: "fault" }] }
        function test_moods_that_happen_once(mood) {
            const b = stands()
            b.mood = mood.tag
            verify(b.moves)
            tryVerify(() => said.length === 1, 7000)
            compare(said[0], mood.tag)
            tryVerify(() => !b.moves, 1000)
            b.again()
            verify(b.moves)
        }
        function test_moods_that_last_data() { return [{ tag: "listening" }, { tag: "thinking" }, { tag: "talking" }] }
        function test_moods_that_last(mood) {
            const b = stands({ mood: mood.tag })
            wait(500)
            verify(b.moves)
            b.mood = "rest"
            tryVerify(() => !b.moves, 1000)
            compare(said.length, 0)
        }
        function test_he_falls_asleep_and_then_nothing_runs() {
            const b = stands()
            b.mood = "asleep"
            verify(b.moves)
            tryVerify(() => !b.moves, 2500)
            compare(b.pose.lid, 1)
        }
        function test_a_mood_nobody_knows_is_rest() {
            const b = stands({ mood: "dancing" })
            verify(!b.moves)
            compare(b.doing, "rest")
        }

        function test_hidden_he_does_not_move() {
            const b = stands({ mood: "thinking" })
            verify(b.moves)
            b.visible = false
            verify(!b.moves)
            b.visible = true
            verify(b.moves)
            // Out of the window is as good as hidden
            b.x = 2000
            verify(!b.moves)
        }
        function test_hidden_what_he_began_is_over() {
            const b = stands()
            b.mood = "greeting"
            b.visible = false
            compare(said, ["greeting"])
            b.owl = true
            compare(said, ["greeting", "owl"])
            compare(b.turned, 1)
        }

        function test_every_way_comes_once_before_one_comes_again() {
            const b = stands({ running: false }), ways = []
            for (let i = 0; i < 60; i++) {
                b.owl = !b.owl
                b.tick(0)
                ways.push(b.turning)
                through(b, 3)
                compare(b.turned, b.owl ? 1 : 0)
            }
            for (let i = 0; i < 60; i += 3) compare(ways.slice(i, i + 3).sort(), ["swing", "trick", "turn"])
            for (let i = 1; i < 60; i++) verify(ways[i] !== ways[i - 1])
            compare(said.length, 60)
        }
        function test_on_the_way_he_goes_back_as_he_came() {
            const b = stands({ running: false, way: "turn" })
            b.owl = true
            through(b, 1)
            const far = b.turned
            verify(far > 0.3 && far < 0.7)
            b.owl = false
            b.tick(0.02)
            compare(b.turning, "turn")
            verify(b.turned < far && b.turned > far - 0.02)
            through(b, 2)
            compare(b.turned, 0)
            compare(said, ["butler"])
        }
        function test_he_stands_straight_before_he_turns() {
            const b = stands({ running: false, mood: "thinking" })
            through(b, 1)
            b.owl = true
            b.tick(0.1)
            compare(b.turned, 0)
            through(b, 4)
            compare(b.turned, 1)
            compare(b.doing, "rest")
        }
        function test_a_mood_waits_until_the_owl_is_he_again() {
            const b = stands({ running: false, owl: true })
            compare(b.turned, 1)
            b.mood = "greeting"
            through(b, 3)
            compare(said, [])
            b.owl = false
            through(b, 3)
            compare(b.doing, "greeting")
            through(b, 3)
            compare(said, ["butler", "greeting"])
        }

        function test_he_appears_when_he_is_first_seen() {
            const b = stands({ arrive: true, visible: false })
            verify(b.waits)
            verify(!b.moves)
            b.visible = true
            verify(b.moves)
            verify(b.shown >= 0)
            tryVerify(() => said.length === 1, 5000)
            compare(said, ["arrived"])
            tryVerify(() => !b.moves, 1000)
        }
        function test_who_sits_down_is_who_stands_there() {
            const b = stands({ running: false }), still = grabImage(page)
            b.appear()
            b.tick(2.34)
            verify(!grabImage(page).equals(still))
            verify(alike(still, grabImage(page)))
        }
        function test_the_change_ends_where_the_owl_stands_data() { return [{ tag: "swing" }, { tag: "turn" }, { tag: "trick" }] }
        function test_the_change_ends_where_the_owl_stands(way) {
            const b = stands({ running: false, way: way.tag }), butler = grabImage(page)
            b.owl = true
            b.tick(0)
            b.turned = 0.0001
            b.show()
            verify(alike(butler, grabImage(page)))
            b.turned = 0.9999
            b.show()
            const last = grabImage(page)
            through(b, 1)
            verify(alike(last, grabImage(page)))
            verify(!alike(butler, last))
        }
        // On his own clock, frame by frame: his points must go along whatever he did before
        function test_never_half_of_each_data() { return [{ tag: "rest" }, { tag: "greeting" }, { tag: "asleep" }, { tag: "arrives", arrive: true }] }
        function test_never_half_of_each(did) {
            const still = stands({ running: false, owl: true }), owl = grabImage(page)
            still.owl = false
            through(still, 3)
            const butler = grabImage(page)
            still.destroy()
            wait(50)
            const b = stands({ way: "swing", arrive: did.arrive === true })
            if (!did.arrive) b.mood = did.tag
            tryVerify(() => !b.moves, 5000)
            b.mood = "rest"
            tryVerify(() => !b.moves, 1000)
            b.owl = true
            tryVerify(() => !b.moves, 4000)
            verify(alike(owl, grabImage(page)))
            b.owl = false
            tryVerify(() => !b.moves, 4000)
            verify(alike(butler, grabImage(page)))
        }
        function test_another_size_is_another_drawing() {
            const pictures = {}
            for (const size of [20, 64, 200]) {
                const still = stands({ running: false, width: size })
                pictures[size] = grabImage(page)
                still.destroy()
                wait(50)
            }
            const b = stands()
            b.mood = "done"
            tryVerify(() => !b.moves, 4000)
            for (const size of [20, 200, 64, 20, 64, 200]) {
                b.width = size
                wait(60)
                verify(alike(pictures[size], grabImage(page)), size + " pixels")
            }
        }
        function test_hidden_on_the_way_he_is_whole_when_he_comes_back() {
            const still = stands({ running: false, owl: true }), owl = grabImage(page)
            still.destroy()
            wait(50)
            const b = stands({ way: "trick" })
            b.owl = true
            wait(900)
            verify(b.turned > 0 && b.turned < 1)
            b.visible = false
            compare(b.turned, 1)
            wait(100)
            b.visible = true
            wait(100)
            verify(alike(owl, grabImage(page)))
        }
        /// Two pictures of the page, but for the edges of what is on them
        function alike(a, b) {
            let off = 0
            for (let x = 1; x < page.width; x += 2) for (let y = 1; y < page.height; y += 2) if (Math.abs(a.red(x, y) - b.red(x, y)) + Math.abs(a.blue(x, y) - b.blue(x, y)) > 160) off++
            return off < 10
        }

        function test_he_is_as_loud_as_he_is_told() {
            const b = stands({ running: false, mood: "talking" })
            through(b, 1)
            compare(b.loud, 0)
            b.loudness = 1
            through(b, 0.2)
            fuzzyCompare(b.loud, 1, 0.001)
            // The word reaches the rows one after the other, and what is louder than loud is loud
            b.loudness = 7
            through(b, 0.2)
            fuzzyCompare(b.loud, 1, 0.001)
            b.loudness = 0
            through(b, 0.2)
            compare(b.loud, 0)
        }

        function test_less_motion_is_a_plain_change() {
            Theme.reducedMotion = true
            const b = stands({ arrive: true })
            verify(!b.waits)
            b.owl = true
            compare(b.turned, 1)
            b.owl = false
            compare(b.turned, 0)
            b.mood = "greeting"
            compare(said, ["owl", "butler", "greeting"])
            for (const mood of ["listening", "thinking", "talking", "fault", "asleep"]) {
                b.mood = mood
                verify(!b.moves)
            }
            compare(b.pose.lid, 1)
            wait(100)
            page.frames = 0
            wait(500)
            compare(page.frames, 0)
        }
        function test_any_size_data() { return [{ tag: "20" }, { tag: "30" }, { tag: "64" }, { tag: "200" }] }
        function test_any_size(size) {
            const b = stands({ width: Number(size.tag), running: false })
            compare(b.height, b.width)
            compare(b.small, size.tag === "20")
            for (const mood of ["greeting", "listening", "thinking", "talking", "done", "fault", "asleep"]) { b.mood = mood; through(b, 0.4) }
            b.mood = "rest"
            b.owl = true
            through(b, 3)
            compare(b.turned, 1)
        }
    }
}
