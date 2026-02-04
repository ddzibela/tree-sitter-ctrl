import XCTest
import SwiftTreeSitter
import TreeSitterCtrl

final class TreeSitterCtrlTests: XCTestCase {
    func testCanLoadGrammar() throws {
        let parser = Parser()
        let language = Language(language: tree_sitter_ctrl())
        XCTAssertNoThrow(try parser.setLanguage(language),
                         "Error loading Control grammar")
    }
}
