import Foundation

enum NBTError: Error {
    case unexpectedEOF
    case invalidString
    case invalidLength(Int32)
    case unknownTagID(UInt8)
    case notCompoundRoot
}

private nonisolated final class NBTReader {
    private let data: Data
    private var offset: Int = 0

    init(data: Data) {
        self.data = data
    }

    func readRoot() throws -> NBTObject {
        let rootType = try readType()
        guard rootType == .compound else {
            throw NBTError.notCompoundRoot
        }
        let rootName = try readString()
        return try readPayload(name: rootName.isEmpty ? "<Root>" : rootName, for: rootType)
    }

    private func readPayload(name: String, for type: NBTTag) throws -> NBTObject {
        switch type {
        case .end:
            throw NBTError.unexpectedEOF
        case .byte:
            return NBTObject(name: name, data: .byte(try read()))
        case .short:
            return NBTObject(name: name, data: .short(try read()))
        case .int:
            return NBTObject(name: name, data: .int(try read()))
        case .long:
            return NBTObject(name: name, data: .long(try read()))
        case .float:
            return NBTObject(name: name, data: .float(Float32(bitPattern: try read())))
        case .double:
            return NBTObject(name: name, data: .double(Float64(bitPattern: try read())))
        case .byteArray:
            return try readByteArray(name: name)
        case .string:
            return NBTObject(name: name, data: .string(try readString()))
        case .list:
            return try readList(name: name)
        case .compound:
            return try readCompound(name: name)
        case .intArray:
            return try readIntArray(name: name)
        case .longArray:
            return try readLongArray(name: name)
        }
    }

    private func read<T: FixedWidthInteger>() throws -> T {
        let size = MemoryLayout<T>.size
        guard offset + size <= data.count else { throw NBTError.unexpectedEOF }

        var value: UInt64 = 0
        for byte in data[offset..<offset + size] {
            value = (value << 8) | UInt64(byte)
        }
        offset += size
        return T(truncatingIfNeeded: value)
    }

    private func readType() throws -> NBTTag {
        let elementTypeID: UInt8 = try read()
        guard let type = NBTTag(rawValue: elementTypeID) else {
            throw NBTError.unknownTagID(elementTypeID)
        }
        return type
    }

    private func readString() throws -> String {
        let length: UInt16 = try read()
        let end = offset + Int(length)
        guard end <= data.count else { throw NBTError.unexpectedEOF }

        let stringData = data[offset..<end]
        offset = end

        guard let string = String(data: stringData, encoding: .utf8) else {
            throw NBTError.invalidString
        }
        return string
    }

    private func readList(name: String) throws -> NBTObject {
        let elementType = try readType()
        let length = try readLength()
        let children = try (0..<length).map { index in
            try readPayload(name: "[\(index)]", for: elementType)
        }
        return NBTObject(name: name, data: .list(type: elementType), children: children)
    }

    private func readCompound(name: String) throws -> NBTObject {
        var children: [NBTObject] = []

        while true {
            let nextType = try readType()
            if nextType == .end { break }

            let childName = try readString()
            children.append(try readPayload(name: childName, for: nextType))
        }

        return NBTObject(name: name, data: .compound, children: children)
    }

    private func readByteArray(name: String) throws -> NBTObject {
        let length = try readLength()
        let children = try (0..<length).map { index in
            let value: UInt8 = try read()
            return NBTObject(name: "[\(index)]", data: .byte(value))
        }
        return NBTObject(name: name, data: .byteArray, children: children)
    }

    private func readIntArray(name: String) throws -> NBTObject {
        let length = try readLength()
        let children = try (0..<length).map { index in
            let value: Int32 = try read()
            return NBTObject(name: "[\(index)]", data: .int(value))
        }
        return NBTObject(name: name, data: .intArray, children: children)
    }

    private func readLongArray(name: String) throws -> NBTObject {
        let length = try readLength()
        let children = try (0..<length).map { index in
            let value: Int64 = try read()
            return NBTObject(name: "[\(index)]", data: .long(value))
        }
        return NBTObject(name: name, data: .longArray, children: children)
    }

    private func readLength() throws -> Int {
        let length: Int32 = try read()
        guard length >= 0 else { throw NBTError.invalidLength(length) }
        return Int(length)
    }
}

struct NBTDecoder {
    nonisolated static func decode(from data: Data) throws -> NBTObject {
        try NBTReader(data: data).readRoot()
    }
}
