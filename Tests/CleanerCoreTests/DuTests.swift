import XCTest
@testable import CleanerCore

final class DuTests: XCTestCase {
    func testParseTabSeparated() {
        let entries = Du.parse("1234\t/tmp/foo\n56\t/tmp/bar\n")
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(entries[0].path, "/tmp/foo")
        XCTAssertEqual(entries[0].bytes, 1234 * 1024)
        XCTAssertEqual(entries[1].bytes, 56 * 1024)
    }

    func testByteFormatNonNegative() {
        XCTAssertFalse(ByteFormat.string(0).isEmpty)
        XCTAssertFalse(ByteFormat.string(5_000_000_000).isEmpty)
    }
}
