import XCTest
@testable import UnplugCue

final class OccupancyParserTests: XCTestCase {
    func testNullSeparatedProcessAndFileRecords() {
        let output = "p123\0cLightroom\0\nf4\0n/Volumes/Photos/catalog.lrcat\0\nf7\0n/Volumes/Photos/image.raw\0\np456\0cFinder\0\nf8\0n/Volumes/Other/file\0\n"
        let records = OccupancyParser.records(output, mountPoint: "/Volumes/Photos")
        XCTAssertEqual(records.count, 2)
        XCTAssertEqual(records[123]?.command, "Lightroom")
        XCTAssertEqual(records[123]?.paths.count, 2)
    }

    func testFilenameCannotInjectProcessRecord() {
        let path = "/Volumes/Photos/image\np999\ncFake.raw"
        let records = OccupancyParser.records("p123\0cFinder\0\nf4\0n\(path)\0\n", mountPoint: "/Volumes/Photos")
        XCTAssertEqual(records.count, 1)
        XCTAssertNil(records[999])
        XCTAssertEqual(records[123]?.paths, [path])
    }

    func testSimilarVolumeNameIsNotIncluded() {
        let records = OccupancyParser.records("p123\0cFinder\0\nf4\0n/Volumes/Photos-old/file\0\n", mountPoint: "/Volumes/Photos")
        XCTAssertEqual(records[123]?.paths, [])
    }

    func testDecodesLsofUTF8HexAndBackslashEscapes() {
        let mount = "/Volumes/我的盘"
        let escapedMount = "/Volumes/\\xe6\\x88\\x91\\xe7\\x9a\\x84\\xe7\\x9b\\x98"
        let escapedPath = "\(escapedMount)/\\xe6\\xb5\\x8b\\xe8\\xaf\\x95\\xf0\\x9f\\x8e\\x89\\xe5\\x90\\x8d/a\\\\x41b\\nline2.mov"
        let records = OccupancyParser.records("p321\0cMovist\\x20Pro\0\nf9\0n\(escapedPath)\0\n", mountPoint: mount)
        XCTAssertEqual(records[321]?.command, "Movist Pro")
        XCTAssertEqual(records[321]?.paths, ["/Volumes/我的盘/测试🎉名/a\\x41b\nline2.mov"])
    }
}
