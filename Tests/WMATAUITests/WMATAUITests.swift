import SwiftUI
import Testing
import ViewInspector
import WMATA
@testable import WMATAUI

@MainActor
struct WMATAUITests {

    @Test func font() {
        #expect(
            Font.metroFont(.headline) == Font.custom(
                "Helvetica Neue",
                size: WMATAUIFont.preferredFont(forTextStyle: .headline).pointSize,
                relativeTo: .headline
            )
        )
    }

    @Test func fontFactor() {
        #expect(
            Font.metroFont(.headline, factor: 2.0) == Font.custom(
                "Helvetica Neue",
                size: WMATAUIFont.preferredFont(forTextStyle: .headline).pointSize * 2.0,
                relativeTo: .headline
            )
        )
    }

    @Test func fontSizeDefaultsRelativeToBody() {
        #expect(Font.metroFont(size: 12) == Font.custom("Helvetica Neue", size: 12, relativeTo: .body))
    }

    @Test func dotDefaultFactor() throws {
        let dot = WMATAUI.dot(color: .purple, style: .body)
        let image = try dot.inspect().image()
        #expect(try image.actualImage().name() == "circle.fill")
        #expect(try image.foregroundColor() == .purple)
        #expect(try image.font() == .metroFont(.body, factor: 0.9))
    }

    @Test func roundelText() throws {
        let roundel = WMATAUI.roundel(text: "M", color: .purple, textColor: .white, style: .body, factor: 2.0)
        let zStack = try roundel.inspect().zStack()
        let dot = try zStack.image(0)
        #expect(try dot.foregroundColor() == .purple)
        #expect(try dot.font() == .metroFont(.body, factor: 2.0))
        let text = try zStack.text(1)
        #expect(try text.string() == "M")
        #expect(try text.attributes().foregroundColor() == .white)
        // text content is scaled by 0.7 relative to the roundel
        #expect(try text.attributes().font() == .metroFont(.body, factor: 0.7 * 2.0).bold())
    }

    @Test func roundelImage() throws {
        let roundel = WMATAUI.roundel(
            image: Image(systemName: "tram.fill"),
            color: .green,
            textColor: .pink,
            style: .body,
            factor: 0.5
        )
        let zStack = try roundel.inspect().zStack()
        let dot = try zStack.image(0)
        #expect(try dot.actualImage().name() == "circle.fill")
        #expect(try dot.foregroundColor() == .green)
        #expect(try dot.font() == .metroFont(.body, factor: 0.5))
        let image = try zStack.image(1)
        #expect(try image.actualImage().name() == "tram.fill")
        #expect(try image.foregroundColor() == .pink)
        // image content is scaled by 0.5 relative to the roundel
        #expect(try image.font() == .metroFont(.body, factor: 0.5 * 0.5).bold())
    }
}

