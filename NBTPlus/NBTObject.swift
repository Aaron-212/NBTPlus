nonisolated struct NBTObject: Equatable, Hashable, Identifiable, Sendable {
    let path: String
    let name: String
    let data: NBT

    init(name: String, data: NBT, path: String? = nil) {
        self.path = path ?? name
        self.name = name
        self.data = data
    }

    var id: String { path }

    var children: [NBTObject]? {
        switch data {
        case .compound(let values):
            let mapped = values.keys.sorted().compactMap { key in
                values[key].map {
                    NBTObject(name: key, data: $0, path: "\(path).\(key)")
                }
            }
            return mapped.isEmpty ? nil : mapped

        case .list(_, let elements):
            let mapped = elements.enumerated().map { index, element in
                NBTObject(name: "[\(index)]", data: element, path: "\(path)[\(index)]")
            }
            return mapped.isEmpty ? nil : mapped

        case .byteArray(let elements):
            let mapped = elements.enumerated().map { index, element in
                NBTObject(name: "[\(index)]", data: .byte(element), path: "\(path)[\(index)]")
            }
            return mapped.isEmpty ? nil : mapped

        case .intArray(let elements):
            let mapped = elements.enumerated().map { index, element in
                NBTObject(name: "[\(index)]", data: .int(element), path: "\(path)[\(index)]")
            }
            return mapped.isEmpty ? nil : mapped

        case .longArray(let elements):
            let mapped = elements.enumerated().map { index, element in
                NBTObject(name: "[\(index)]", data: .long(element), path: "\(path)[\(index)]")
            }
            return mapped.isEmpty ? nil : mapped

        default:
            return nil
        }
    }

    var stringValue: String {
        switch data {
        case .compound, .list, .byteArray, .intArray, .longArray:
            return ""
        case .byte(let value):
            return "\(value)"
        case .short(let value):
            return "\(value)"
        case .int(let value):
            return "\(value)"
        case .long(let value):
            return "\(value)"
        case .float(let value):
            return "\(value)"
        case .double(let value):
            return "\(value)"
        case .string(let value):
            return value
        }
    }
}

nonisolated enum NBTType: UInt8, Sendable {
    var typeString: String {
        switch self {
        case .end:
            "<END>"
        case .byte:
            "Byte"
        case .short:
            "Short"
        case .int:
            "Int"
        case .long:
            "Long"
        case .float:
            "Float"
        case .double:
            "Double"
        case .byteArray:
            "ByteArray"
        case .string:
            "String"
        case .list:
            "List"
        case .compound:
            "Compound"
        case .intArray:
            "IntArray"
        case .longArray:
            "LongArray"
        }
    }

    case end = 0x0
    case byte = 0x1
    case short = 0x2
    case int = 0x3
    case long = 0x4
    case float = 0x5
    case double = 0x6
    case byteArray = 0x7
    case string = 0x8
    case list = 0x9
    case compound = 0xA
    case intArray = 0xB
    case longArray = 0xC
}

nonisolated enum NBT: Equatable, Hashable, Sendable {
    var type: NBTType {
        switch self {
        case .byte:
            .byte
        case .short:
            .short
        case .int:
            .int
        case .long:
            .long
        case .float:
            .float
        case .double:
            .double
        case .byteArray:
            .byteArray
        case .string:
            .string
        case .list:
            .list
        case .compound:
            .compound
        case .intArray:
            .intArray
        case .longArray:
            .longArray
        }
    }

    var typeString: String {
        switch self {
        case .byte:
            "Byte"
        case .short:
            "Short"
        case .int:
            "Int"
        case .long:
            "Long"
        case .float:
            "Float"
        case .double:
            "Double"
        case .byteArray(let elements):
            "ByteArray[\(elements.count)]"
        case .string:
            "String"
        case .list(let type, let elements):
            "List<\(type.typeString)>[\(elements.count)]"
        case .compound:
            "Compound"
        case .intArray(let elements):
            "IntArray[\(elements.count)]"
        case .longArray(let elements):
            "LongArray[\(elements.count)]"
        }
    }

    case byte(UInt8)
    case short(Int16)
    case int(Int32)
    case long(Int64)
    case float(Float32)
    case double(Float64)
    case byteArray([UInt8])
    case string(String)
    case list(type: NBTType, elements: [NBT])
    case compound([String: NBT])
    case intArray([Int32])
    case longArray([Int64])
}
