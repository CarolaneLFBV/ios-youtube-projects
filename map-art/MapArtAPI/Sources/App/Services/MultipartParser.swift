import Foundation

struct MultipartPart {
    let name: String
    let filename: String?
    let data: Data
}

enum MultipartParser {
    static func parse(data: Data, boundary: String) throws -> [MultipartPart] {
        let boundaryData = "--\(boundary)".data(using: .utf8)!
        let endBoundaryData = "--\(boundary)--".data(using: .utf8)!
        let newline = "\r\n".data(using: .utf8)!
        let doubleNewline = "\r\n\r\n".data(using: .utf8)!

        var parts: [MultipartPart] = []
        var searchRange = data.startIndex..<data.endIndex

        while let boundaryRange = data.range(of: boundaryData, in: searchRange) {
            let afterBoundary = boundaryRange.upperBound
            guard afterBoundary < data.endIndex else { break }

            // Skip the newline after boundary
            let headerStart: Data.Index
            if data[afterBoundary..<min(afterBoundary + 2, data.endIndex)] == newline {
                headerStart = afterBoundary + 2
            } else {
                headerStart = afterBoundary
            }

            // Check if this is the end boundary
            if data.range(of: endBoundaryData, in: boundaryRange.lowerBound..<min(boundaryRange.lowerBound + endBoundaryData.count + 5, data.endIndex)) != nil {
                break
            }

            // Find double newline (end of headers)
            guard let headerEndRange = data.range(of: doubleNewline, in: headerStart..<data.endIndex) else {
                break
            }

            let headerData = data[headerStart..<headerEndRange.lowerBound]
            let headerString = String(data: headerData, encoding: .utf8) ?? ""

            let bodyStart = headerEndRange.upperBound

            // Find next boundary
            let nextSearchRange = bodyStart..<data.endIndex
            let bodyEnd: Data.Index
            if let nextBoundaryRange = data.range(of: boundaryData, in: nextSearchRange) {
                // Body ends 2 bytes before next boundary (the \r\n before it)
                bodyEnd = max(nextBoundaryRange.lowerBound - 2, bodyStart)
            } else {
                bodyEnd = data.endIndex
            }

            let bodyData = data[bodyStart..<bodyEnd]

            // Parse name and filename from Content-Disposition header
            var name = ""
            var filename: String?
            if let dispositionLine = headerString.components(separatedBy: "\r\n").first(where: { $0.lowercased().contains("content-disposition") }) {
                if let nameRange = dispositionLine.range(of: "name=\"") {
                    let afterName = dispositionLine[nameRange.upperBound...]
                    if let endQuote = afterName.firstIndex(of: "\"") {
                        name = String(afterName[..<endQuote])
                    }
                }
                if let filenameRange = dispositionLine.range(of: "filename=\"") {
                    let afterFilename = dispositionLine[filenameRange.upperBound...]
                    if let endQuote = afterFilename.firstIndex(of: "\"") {
                        filename = String(afterFilename[..<endQuote])
                    }
                }
            }

            if !bodyData.isEmpty && filename != nil {
                parts.append(MultipartPart(name: name, filename: filename, data: Data(bodyData)))
            }

            searchRange = bodyEnd..<data.endIndex
        }

        return parts
    }
}
