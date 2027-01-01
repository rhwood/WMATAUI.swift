import SwiftUI
import Testing
@testable import WMATAUI

struct FontExtensionTests {

    @Test func withTextStyle() {
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.body) == WMATAUIFont.TextStyle.body)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.callout) == WMATAUIFont.TextStyle.callout)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.caption) == WMATAUIFont.TextStyle.caption1)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.caption2) == WMATAUIFont.TextStyle.caption2)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.footnote) == WMATAUIFont.TextStyle.footnote)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.headline) == WMATAUIFont.TextStyle.headline)
        #if os(tvOS)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.largeTitle) == WMATAUIFont.TextStyle.title1)
        #else
        #expect(
            WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.largeTitle) == WMATAUIFont.TextStyle.largeTitle
        )
        #endif
        #expect(
            WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.subheadline) == WMATAUIFont.TextStyle.subheadline
        )
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.title) == WMATAUIFont.TextStyle.title1)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.title2) == WMATAUIFont.TextStyle.title2)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.title3) == WMATAUIFont.TextStyle.title3)
    }

    #if os(visionOS)
    // extraLargeTitle and extraLargeTitle2 exist only on visionOS and fall back to body
    @Test func withFallsBackToBody() {
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.extraLargeTitle) == WMATAUIFont.TextStyle.body)
        #expect(WMATAUIFont.TextStyle.with(textStyle: Font.TextStyle.extraLargeTitle2) == WMATAUIFont.TextStyle.body)
    }
    #endif
}
