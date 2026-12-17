import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct LumaProjectsExportDocument: FileDocument {
    static var readableContentTypes: [UTType] {
        [.json, UTType(filenameExtension: "lumapjf") ?? .json]
    }

    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let contents = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        data = contents
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
