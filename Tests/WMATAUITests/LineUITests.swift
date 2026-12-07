import XCTest
import SwiftUI
#if !os(macOS)
import UIKit
#endif
import WMATA
import ViewInspector
@testable import WMATAUI

@available(macOS 11.0, iOS 14.0, *)
final class LinesUITests: XCTestCase {

    func testNewStyle() {
        XCTAssertEqual(Line.red.newStyle, "R")
        XCTAssertEqual(Line.orange.newStyle, "O")
        XCTAssertEqual(Line.blue.newStyle, "B")
        XCTAssertEqual(Line.green.newStyle, "G")
        XCTAssertEqual(Line.yellow.newStyle, "Y")
        XCTAssertEqual(Line.silver.newStyle, "S")
    }

    func testColor() {
        XCTAssertEqual(Line.red.color, .metrorailRed)
        XCTAssertEqual(Line.orange.color, .metrorailOrange)
        XCTAssertEqual(Line.blue.color, .metrorailBlue)
        XCTAssertEqual(Line.green.color, .metrorailGreen)
        XCTAssertEqual(Line.yellow.color, .metrorailYellow)
        XCTAssertEqual(Line.silver.color, .metrorailSilver)
    }

    func testTextColor() {
        XCTAssertEqual(Line.red.textColor, .white)
        XCTAssertEqual(Line.orange.textColor, .black)
        XCTAssertEqual(Line.blue.textColor, .white)
        XCTAssertEqual(Line.green.textColor, .white)
        XCTAssertEqual(Line.yellow.textColor, .black)
        XCTAssertEqual(Line.silver.textColor, .black)
    }

    func testDot() {
        let dot = Line.red.dot(style: .headline, factor: 1.0)
        XCTAssertEqual(try dot.inspect().image(0).foregroundColor(), .metrorailRed)
        XCTAssertEqual(try dot.inspect().image(0).actualImage().name(), "circle.fill")
    }

    func testDotDefaultFactor() throws {
        let dot = Line.blue.dot(style: .body)
        XCTAssertEqual(try dot.inspect().image().foregroundColor(), .metrorailBlue)
        XCTAssertEqual(try dot.inspect().image().font(), .metroFont(.body, factor: 0.9))
    }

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

    @available(iOS 14.0, *)
    @available(macCatalyst 14.0, *)
    func testRoundel() throws {
        let roundel = Line.red.roundel(style: .headline)
        let text = try roundel.inspect().find(text: Line.red.newStyle)
        XCTAssertEqual(try text.attributes().foregroundColor(), Line.red.textColor)
    }

    func testRoundelFactor() throws {
        let roundel = Line.yellow.roundel(style: .body, factor: 2.0)
        let zStack = try roundel.inspect().zStack()
        XCTAssertEqual(try zStack.image(0).foregroundColor(), .metrorailYellow)
        XCTAssertEqual(try zStack.image(0).font(), .metroFont(.body, factor: 2.0))
        let text = try zStack.text(1)
        XCTAssertEqual(try text.string(), "Y")
        XCTAssertEqual(try text.attributes().foregroundColor(), .black)
        XCTAssertEqual(try text.attributes().font(), .metroFont(.body, factor: 0.7 * 2.0).bold())
    }

    func testComparable() {
        let unsorted: [Line] = [.yellow, .silver, .red]
        XCTAssertNotEqual(unsorted, unsorted.sorted())
        XCTAssertEqual([.red, .yellow, .silver], unsorted.sorted())
        XCTAssertEqual([.silver, .yellow, .red], unsorted.sorted(by: >))
    }

    func testComparableIsIrreflexive() {
        for line in Line.allCases {
            XCTAssertFalse(line < line)
        }
    }

    func testComparableSortsAllCasesInMapOrder() {
        XCTAssertEqual(Line.allCases.reversed().sorted(), Line.allCases)
        XCTAssertEqual(Line.allCases.shuffled().sorted(), Line.allCases)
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
