import Gzip
import SwiftUI
import UniformTypeIdentifiers

nonisolated struct NBTDocument: FileDocument {
    var object: NBTObject
    var data: Data? {
        try? NBTEncoder.encode(object)
    }

    init() {
        self.object = NBTObject(name: "<Root>", root: .compound([:]))
    }

    static let readableContentTypes = [
        UTType(filenameExtension: "dat", conformingTo: .data)!
    ]

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents
        else {
            throw CocoaError(.fileReadCorruptFile)
        }

        let decodedData: Data
        if data.isGzipped {
            decodedData = try! data.gunzipped()
        } else {
            decodedData = data
        }

        self.object = try NBTDecoder.decode(from: decodedData)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        guard let data = self.data else {
            throw CocoaError(.coderInvalidValue)
        }
        return .init(regularFileWithContents: data)
    }
}
