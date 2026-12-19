import SwiftUI
import Testing
#if !os(macOS)
import UIKit
#endif
import ViewInspector
import WMATA
import XCTest
@testable import WMATAUI

struct LinesUITests {

    @Test(arguments: [
        (Line.red, "R"),
        (Line.orange, "O"),
        (Line.blue, "B"),
        (Line.green, "G"),
        (Line.yellow, "Y"),
        (Line.silver, "S")
    ])
    func newStyle(line: Line, expected: String) {
        #expect(line.newStyle == expected)
    }

    @Test(arguments: [
        (Line.red, Color.metrorailRed),
        (Line.orange, Color.metrorailOrange),
        (Line.blue, Color.metrorailBlue),
        (Line.green, Color.metrorailGreen),
        (Line.yellow, Color.metrorailYellow),
        (Line.silver, Color.metrorailSilver)
    ])
    func color(line: Line, expected: Color) {
        #expect(line.color == expected)
    }

    @Test(arguments: [
        (Line.red, Color.white),
        (Line.orange, Color.black),
        (Line.blue, Color.white),
        (Line.green, Color.white),
        (Line.yellow, Color.black),
        (Line.silver, Color.black)
    ])
    func textColor(line: Line, expected: Color) {
        #expect(line.textColor == expected)
    }

    @MainActor
    @Test func dot() throws {
        let dot = Line.red.dot(style: .headline, factor: 1.0)
        #expect(try dot.inspect().image(0).foregroundColor() == .metrorailRed)
        #expect(try dot.inspect().image(0).actualImage().name() == "circle.fill")
    }

    @MainActor
    @Test func dotDefaultFactor() throws {
        let dot = Line.blue.dot(style: .body)
        #expect(try dot.inspect().image().foregroundColor() == .metrorailBlue)
        #expect(try dot.inspect().image().font() == .metroFont(.body, factor: 0.9))
    }

    @MainActor
    @Test func roundel() throws {
        let roundel = Line.red.roundel(style: .headline)
        let text = try roundel.inspect().find(text: Line.red.newStyle)
        #expect(try text.attributes().foregroundColor() == Line.red.textColor)
    }

    @MainActor
    @Test func roundelFactor() throws {
        let roundel = Line.yellow.roundel(style: .body, factor: 2.0)
        let zStack = try roundel.inspect().zStack()
        #expect(try zStack.image(0).foregroundColor() == .metrorailYellow)
        #expect(try zStack.image(0).font() == .metroFont(.body, factor: 2.0))
        let text = try zStack.text(1)
        #expect(try text.string() == "Y")
        #expect(try text.attributes().foregroundColor() == .black)
        #expect(try text.attributes().font() == .metroFont(.body, factor: 0.7 * 2.0).bold())
    }

    @Test func comparable() {
        let unsorted: [Line] = [.yellow, .silver, .red]
        #expect(unsorted != unsorted.sorted())
        #expect([.red, .yellow, .silver] == unsorted.sorted())
        #expect([.silver, .yellow, .red] == unsorted.sorted(by: >))
    }

    @Test func comparableIsIrreflexive() {
        for line in Line.allCases {
            #expect(!(line < line))
        }
    }

    @Test func comparableSortsAllCasesInMapOrder() {
        #expect(Line.allCases.reversed().sorted() == Line.allCases)
        #expect(Line.allCases.shuffled().sorted() == Line.allCases)
    }
}

final class LinesUIDotSizeTests: XCTestCase {

    func testDotSize() throws {
        let dot = Line.red.dot(style: .headline, factor: 1.0)
#if targetEnvironment(macCatalyst) // macCatalyst builds as if iOS without this target environment
        let baseFontSize = 19.0
        let largeFontSize = 19.0
        try XCTSkipIf(true, "showView has empty implementaton in macCatalyst")
#elseif os(macOS)
        let baseFontSize = 15.0
        let largeFontSize = 15.0
#elseif os(iOS) // not sure if these are iPhone only sizes, or iPhone + iPad sizes
        let baseFontSize = 19.0
        let largeFontSize = 55.0
#elseif os(tvOS)
        let baseFontSize = 44.0
        let largeFontSize = 44.0
#elseif os(visionOS)
        let baseFontSize = 19.0
        let largeFontSize = 39.0
#else // watchOS
        let baseFontSize = 40.0
        let largeFontSize = 40.0
        try XCTSkipIf(true, "showView has empty implementation on WatchKit")
#endif

        let baseSizeExpectation = expectation(description: #function)
        showView(
            dot
                .readSize { size in
                    XCTAssertEqual(size.height, baseFontSize)
                    baseSizeExpectation.fulfill()
                }
        )

        let largeSizeExpectation = expectation(description: "large\(#function)")
        showView(
            dot
                .environment(\.sizeCategory, .accessibilityExtraExtraExtraLarge)
                .readSize { size in
                    // rounding up expanded sizes instead of dealing with 1/3 pt differences
                    // between target size and rendered size
                    XCTAssertEqual(size.height.rounded(.up), largeFontSize)
                    largeSizeExpectation.fulfill()
                }
        )

        waitForExpectations(timeout: 1)
    }
}

struct SizePreferenceKey: PreferenceKey {
    static var defaultValue = CGSize.zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {}
}

extension View {
    func readSize(onChange: @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometryProxy in
                Color.clear
                    .preference(key: SizePreferenceKey.self, value: geometryProxy.size)
            }
        )
        .onPreferenceChange(SizePreferenceKey.self, perform: onChange)
    }
}

func showView<T: View>(_ view: T) {
#if targetEnvironment(macCatalyst)
    // do nothing
#elseif os(macOS)
    let window = NSWindow()
    window.contentViewController = NSHostingController(rootView: view)
    window.makeKeyAndOrderFront(nil)
#elseif os(watchOS)
    // do nothing
#else // iOS and visionOS
    let window = UIWindow()
    window.rootViewController = UIHostingController(rootView: view)
    window.makeKeyAndVisible()
#endif
}
