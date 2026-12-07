import XCTest
import SwiftUI
import WMATA
import ViewInspector
@testable import WMATAUI

@available(iOS 14.0, *)
@available(macCatalyst 14.0, *)
final class WMATAUITests: XCTestCase {

    func testFont() {
        XCTAssertEqual(Font.metroFont(.headline),
                       Font.custom("Helvetica Neue",
                                   size: WMATAUIFont.preferredFont(forTextStyle: .headline).pointSize,
                                   relativeTo: .headline))
    }

    func testFontFactor() {
        XCTAssertEqual(Font.metroFont(.headline, factor: 2.0),
                       Font.custom("Helvetica Neue",
                                   size: WMATAUIFont.preferredFont(forTextStyle: .headline).pointSize * 2.0,
                                   relativeTo: .headline))
    }

    func testFontSizeDefaultsRelativeToBody() {
        XCTAssertEqual(Font.metroFont(size: 12), Font.custom("Helvetica Neue", size: 12, relativeTo: .body))
    }

    func testDotDefaultFactor() throws {
        let dot = WMATAUI.dot(color: .purple, style: .body)
        let image = try dot.inspect().image()
        XCTAssertEqual(try image.actualImage().name(), "circle.fill")
        XCTAssertEqual(try image.foregroundColor(), .purple)
        XCTAssertEqual(try image.font(), .metroFont(.body, factor: 0.9))
    }

    func testRoundelText() throws {
        let roundel = WMATAUI.roundel(text: "M", color: .purple, textColor: .white, style: .body, factor: 2.0)
        let zStack = try roundel.inspect().zStack()
        let dot = try zStack.image(0)
        XCTAssertEqual(try dot.foregroundColor(), .purple)
        XCTAssertEqual(try dot.font(), .metroFont(.body, factor: 2.0))
        let text = try zStack.text(1)
        XCTAssertEqual(try text.string(), "M")
        XCTAssertEqual(try text.attributes().foregroundColor(), .white)
        // text content is scaled by 0.7 relative to the roundel
        XCTAssertEqual(try text.attributes().font(), .metroFont(.body, factor: 0.7 * 2.0).bold())
    }

    func testRoundelImage() throws {
        let roundel = WMATAUI.roundel(image: Image(systemName: "tram.fill"),
                                      color: .green,
                                      textColor: .pink,
                                      style: .body,
                                      factor: 0.5)
        let zStack = try roundel.inspect().zStack()
        let dot = try zStack.image(0)
        XCTAssertEqual(try dot.actualImage().name(), "circle.fill")
        XCTAssertEqual(try dot.foregroundColor(), .green)
        XCTAssertEqual(try dot.font(), .metroFont(.body, factor: 0.5))
        let image = try zStack.image(1)
        XCTAssertEqual(try image.actualImage().name(), "tram.fill")
        XCTAssertEqual(try image.foregroundColor(), .pink)
        // image content is scaled by 0.5 relative to the roundel
        XCTAssertEqual(try image.font(), .metroFont(.body, factor: 0.5 * 0.5).bold())
    }
}
