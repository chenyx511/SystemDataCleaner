import XCTest
@testable import CleanerCore

final class AppInventoryTests: XCTestCase {
    func testGroupContainerMatchIsExactOrTeamPrefixed() {
        XCTAssertTrue(AppInventory.groupContainerMatches("com.tencent.xinWeChat", bundleID: "com.tencent.xinWeChat"))
        XCTAssertTrue(AppInventory.groupContainerMatches("group.com.tencent.xinWeChat", bundleID: "com.tencent.xinWeChat"))
        XCTAssertTrue(AppInventory.groupContainerMatches("ABCDE12345.com.tencent.xinWeChat", bundleID: "com.tencent.xinWeChat"))
        XCTAssertFalse(AppInventory.groupContainerMatches("com.tencent.xinWeChat.extra", bundleID: "com.tencent.xinWeChat"))
        XCTAssertFalse(AppInventory.groupContainerMatches("group.com.other.app", bundleID: "com.tencent.xinWeChat"))
        XCTAssertFalse(AppInventory.groupContainerMatches("prefix-com.foo", bundleID: "com.foo"))
    }
}
