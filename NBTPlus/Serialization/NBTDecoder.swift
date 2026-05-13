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

        return NBTObject(
            name: rootName.isEmpty ? "<Root>" : rootName, root: try readPayload(for: rootType)
        )
    }

    private func readPayload(for type: NBTType) throws -> NBT {
        switch type {
        case .end:
            throw NBTError.unexpectedEOF
        case .byte:
            return .byte(try read())
        case .short:
            return .short(try read())
        case .int:
            return .int(try read())
        case .long:
            return .long(try read())
        case .float:
            return .float(Float32(bitPattern: try read()))
        case .double:
            return .double(Float64(bitPattern: try read()))
        case .byteArray:
            return .byteArray(try readArray(UInt8.self, count: readLength()))
        case .string:
            return .string(try readString())
        case .list:
            return try readList()
        case .compound:
            return try readCompound()
        case .intArray:
            return .intArray(try readArray(Int32.self, count: readLength()))
        case .longArray:
            return .longArray(try readArray(Int64.self, count: readLength()))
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

    private func readType() throws -> NBTType {
        let elementTypeID: UInt8 = try read()
        guard let type = NBTType(rawValue: elementTypeID) else {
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

    private func readList() throws -> NBT {
        let elementType = try readType()
        let length = try readLength()
        let elements = try (0..<length).map { _ in try readPayload(for: elementType) }
        return .list(type: elementType, elements: elements)
    }

    private func readCompound() throws -> NBT {
        var compound: [String: NBT] = [:]

        while true {
            let nextType = try readType()
            if nextType == .end { break }

            compound[try readString()] = try readPayload(for: nextType)
        }

        return .compound(compound)
    }

    private func readArray<T: FixedWidthInteger>(_: T.Type, count: Int) throws -> [T] {
        try (0..<count).map { _ in try read() }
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
