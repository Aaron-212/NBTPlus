struct NBTObject: Equatable, Hashable, Sendable {
    let name: String
    let root: NBT
}

enum NBTType: UInt8, Sendable {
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
            "Compoung"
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

enum NBT: Equatable, Hashable, Sendable {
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
