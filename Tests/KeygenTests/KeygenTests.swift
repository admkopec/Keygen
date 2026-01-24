import XCTest
@testable import Keygen
import Foundation

#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

final class KeygenTests: XCTestCase {
    private let outputBufferSize = 4096
    
    func testSymmetricKeyBitCount() throws {
        // Test various key sizes to ensure the generated symmetric key
        // from Keygen has the correct number of bits
        let testCases = [128, 256, 512, 1024]
        
        for bits in testCases {
            // Use ArgumentParser's testing API to parse and run the command
            var output = ""
            
            // Capture the output from Keygen
            let originalStdout = dup(STDOUT_FILENO)
            defer { dup2(originalStdout, STDOUT_FILENO); close(originalStdout) }
            
            var pipe = [Int32](repeating: 0, count: 2)
            _ = pipe.withUnsafeMutableBufferPointer { pipePtr in
                Foundation.pipe(pipePtr.baseAddress!)
            }
            dup2(pipe[1], STDOUT_FILENO)
            close(pipe[1])
            
            // Parse and run the Keygen command with the specified bits
            do {
                guard var command = try Keygen.parseAsRoot(["--bits", "\(bits)"]) as? Keygen else {
                    XCTFail("Failed to cast parsed command to Keygen for \(bits) bits")
                    continue
                }
                command.run()
            } catch {
                XCTFail("Failed to parse or run Keygen with \(bits) bits: \(error)")
                continue
            }
            
            // Read the output
            fflush(stdout)
            var buffer = [UInt8](repeating: 0, count: outputBufferSize)
            let bytesRead = read(pipe[0], &buffer, buffer.count)
            close(pipe[0])
            
            if bytesRead > 0 {
                output = String(bytes: buffer[..<bytesRead], encoding: .utf8) ?? ""
            }
            
            // Restore stdout
            dup2(originalStdout, STDOUT_FILENO)
            
            // Decode the base64 output and verify the bit count
            let base64Output = output.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let decodedData = Data(base64Encoded: base64Output) else {
                XCTFail("Failed to decode base64 output for \(bits) bits: '\(output)'")
                continue
            }
            
            let actualBits = decodedData.count * 8
            XCTAssertEqual(actualBits, bits, 
                          "Generated symmetric key should have \(bits) bits, but has \(actualBits) bits")
        }
    }
}
