import Foundation

enum NBTEncodingError: Error {
    case stringTooLong(Int)
    case collectionTooLong(Int)
    case listElementTypeMismatch(expected: NBTType, actual: NBTType)
    case endTagHasNoPayload
}

private nonisolated final class NBTWriter {
    private var data = Data()

    func writeRoot(_ object: NBTObject) throws -> Data {
        guard case .compound = object.root else {
            throw NBTError.notCompoundRoot
        }

        try writeType(.compound)

        // Reserved display name: "<Root>" means the encoded root name is empty.
        try writeString(object.name == "<Root>" ? "" : object.name)

        try writePayload(object.root)

        return data
    }

    private func writePayload(_ nbt: NBT) throws {
        switch nbt {
        case .byte(let value):
            write(value)

        case .short(let value):
            write(value)

        case .int(let value):
            write(value)

        case .long(let value):
            write(value)

        case .float(let value):
            write(value.bitPattern)

        case .double(let value):
            write(value.bitPattern)

        case .byteArray(let values):
            try writeLength(values.count)
            for value in values {
                write(value)
            }

        case .string(let value):
            try writeString(value)

        case .list(let type, let elements):
            try writeList(type: type, elements: elements)

        case .compound(let compound):
            try writeCompound(compound)

        case .intArray(let values):
            try writeLength(values.count)
            for value in values {
                write(value)
            }

        case .longArray(let values):
            try writeLength(values.count)
            for value in values {
                write(value)
            }
        }
    }

    private func writeList(type: NBTType, elements: [NBT]) throws {
        try writeType(type)
        try writeLength(elements.count)

        for element in elements {
            let actualType = try tagType(of: element)

            guard actualType == type else {
                throw NBTEncodingError.listElementTypeMismatch(expected: type, actual: actualType)
            }

            try writePayload(element)
        }
    }

    private func writeCompound(_ compound: [String: NBT]) throws {
        for key in compound.keys.sorted() {
            guard let value = compound[key] else {
                continue
            }

            let type = try tagType(of: value)

            try writeType(type)
            try writeString(key)
            try writePayload(value)
        }

        try writeType(.end)
    }

    private func tagType(of nbt: NBT) throws -> NBTType {
        switch nbt {
        case .byte:
            return .byte
        case .short:
            return .short
        case .int:
            return .int
        case .long:
            return .long
        case .float:
            return .float
        case .double:
            return .double
        case .byteArray:
            return .byteArray
        case .string:
            return .string
        case .list:
            return .list
        case .compound:
            return .compound
        case .intArray:
            return .intArray
        case .longArray:
            return .longArray
        }
    }

    private func writeType(_ type: NBTType) throws {
        write(type.rawValue)
    }

    private func writeString(_ string: String) throws {
        guard let stringData = string.data(using: .utf8) else {
            throw NBTError.invalidString
        }

        guard stringData.count <= Int(UInt16.max) else {
            throw NBTEncodingError.stringTooLong(stringData.count)
        }

        write(UInt16(stringData.count))
        data.append(stringData)
    }

    private func writeLength(_ count: Int) throws {
        guard count <= Int(Int32.max) else {
            throw NBTEncodingError.collectionTooLong(count)
        }

        write(Int32(count))
    }

    private func write<T: FixedWidthInteger>(_ value: T) {
        let size = MemoryLayout<T>.size
        let unsigned = UInt64(truncatingIfNeeded: value)

        for shift in stride(from: (size - 1) * 8, through: 0, by: -8) {
            data.append(UInt8(truncatingIfNeeded: unsigned >> UInt64(shift)))
        }
    }
}

struct NBTEncoder {
    nonisolated static func encode(_ object: NBTObject) throws -> Data {
        try NBTWriter().writeRoot(object)
    }
}
