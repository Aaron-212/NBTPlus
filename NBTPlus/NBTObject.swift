nonisolated struct NBTObject: Equatable, Hashable, Identifiable, Sendable {
    let path: String
    let name: String
    let data: NBTValue
    let children: [NBTObject]?

    init(name: String, data: NBTValue, path: String? = nil, children: [NBTObject]? = nil) {
        let resolvedPath = path ?? name
        self.path = resolvedPath
        self.name = name
        self.data = data
        self.children = children?.isEmpty == true
            ? nil
            : children?.map { $0.reparented(under: resolvedPath, separator: data.childPathSeparator) }
    }

    var id: String { path }

    var typeString: String {
        switch data {
        case .byteArray:
            return "ByteArray[\(children?.count ?? 0)]"
        case .list(let type):
            return "List<\(type.typeString)>[\(children?.count ?? 0)]"
        case .intArray:
            return "IntArray[\(children?.count ?? 0)]"
        case .longArray:
            return "LongArray[\(children?.count ?? 0)]"
        default:
            return data.typeString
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

    private func reparented(under parentPath: String, separator: String) -> NBTObject {
        return NBTObject(
            name: name,
            data: data,
            path: "\(parentPath)\(separator)\(name)",
            children: children
        )
    }
}

nonisolated enum NBTTag: UInt8, Sendable {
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

nonisolated enum NBTValue: Equatable, Hashable, Sendable {
    fileprivate var childPathSeparator: String {
        switch self {
        case .compound:
            "."
        default:
            ""
        }
    }

    var type: NBTTag {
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
        case .byteArray:
            "ByteArray"
        case .string:
            "String"
        case .list(let type):
            "List<\(type.typeString)>"
        case .compound:
            "Compound"
        case .intArray:
            "IntArray"
        case .longArray:
            "LongArray"
        }
    }

    case byte(UInt8)
    case short(Int16)
    case int(Int32)
    case long(Int64)
    case float(Float32)
    case double(Float64)
    case byteArray
    case string(String)
    case list(type: NBTTag)
    case compound
    case intArray
    case longArray
}
