import XCTest
@testable import Keygen
import Crypto

final class KeygenTests: XCTestCase {
    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct
        // results.
    }
    
    func testSymmetricKeyBitCount() throws {
        // Test various key sizes to ensure the generated symmetric key
        // has the correct number of bits
        let testCases = [128, 256, 512, 1024]
        
        for bits in testCases {
            let key = SymmetricKey(size: .init(bitCount: bits))
            let keyData = key.dataRepresentation
            let actualBits = keyData.count * 8
            
            XCTAssertEqual(actualBits, bits, 
                          "Generated symmetric key should have \(bits) bits, but has \(actualBits) bits")
        }
    }
}
