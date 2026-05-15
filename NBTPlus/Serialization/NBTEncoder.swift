import Foundation

enum NBTEncodingError: Error {
    case stringTooLong(Int)
    case collectionTooLong(Int)
    case listElementTypeMismatch(expected: NBTTag, actual: NBTTag)
    case endTagHasNoPayload
}

private nonisolated final class NBTWriter {
    private var data = Data()

    func writeRoot(_ object: NBTObject) throws -> Data {
        guard case .compound = object.data else {
            throw NBTError.notCompoundRoot
        }

        try writeType(.compound)

        // Reserved display name: "<Root>" means the encoded root name is empty.
        try writeString(object.name == "<Root>" ? "" : object.name)

        try writePayload(object)

        return data
    }

    private func writePayload(_ object: NBTObject) throws {
        switch object.data {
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

        case .byteArray:
            try writeArrayElements(object, expectedType: .byte) { element in
                guard case .byte(let value) = element.data else { return }
                write(value)
            }

        case .string(let value):
            try writeString(value)

        case .list:
            try writeList(object)

        case .compound:
            try writeCompound(object)

        case .intArray:
            try writeArrayElements(object, expectedType: .int) { element in
                guard case .int(let value) = element.data else { return }
                write(value)
            }

        case .longArray:
            try writeArrayElements(object, expectedType: .long) { element in
                guard case .long(let value) = element.data else { return }
                write(value)
            }
        }
    }

    private func writeList(_ object: NBTObject) throws {
        guard case .list(let type) = object.data else { return }
        let elements = object.children ?? []

        try writeType(type)
        try writeLength(elements.count)

        for element in elements {
            let actualType = element.data.type

            guard actualType == type else {
                throw NBTEncodingError.listElementTypeMismatch(expected: type, actual: actualType)
            }

            try writePayload(element)
        }
    }

    private func writeCompound(_ object: NBTObject) throws {
        guard case .compound = object.data else { return }

        for child in (object.children ?? []).sorted(by: { $0.name < $1.name }) {
            let value = child.data

            try writeType(value.type)
            try writeString(child.name)
            try writePayload(child)
        }

        try writeType(.end)
    }

    private func writeArrayElements(
        _ object: NBTObject,
        expectedType: NBTTag,
        writeElement: (NBTObject) -> Void
    ) throws {
        let elements = object.children ?? []
        try writeLength(elements.count)

        for element in elements {
            let actualType = element.data.type

            guard actualType == expectedType else {
                throw NBTEncodingError.listElementTypeMismatch(expected: expectedType, actual: actualType)
            }

            writeElement(element)
        }
    }

    private func writeType(_ type: NBTTag) throws {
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
