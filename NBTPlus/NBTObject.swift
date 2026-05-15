import Foundation

nonisolated struct NBTObject: Equatable, Hashable, Identifiable, Sendable {
    let id: UUID
    private(set) var path: String
    var name: String {
        didSet {
            updatePathAfterNameChange(from: oldValue)
        }
    }
    var data: NBTValue {
        didSet {
            reparentChildren()
        }
    }
    var children: [NBTObject]? {
        get { storedChildren }
        set { storedChildren = normalizedChildren(newValue) }
    }

    private var storedChildren: [NBTObject]?

    init(
        id: UUID = UUID(),
        name: String,
        data: NBTValue,
        path: String? = nil,
        children: [NBTObject]? = nil
    ) {
        let resolvedPath = path ?? name
        self.id = id
        self.path = resolvedPath
        self.name = name
        self.data = data
        self.storedChildren = nil
        self.children = children
    }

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

    func object(id: NBTObject.ID) -> NBTObject? {
        if self.id == id {
            return self
        }

        return children?.lazy.compactMap { $0.object(id: id) }.first
    }

    @discardableResult
    mutating func replaceObject(id: NBTObject.ID, with replacement: NBTObject) -> Bool {
        if self.id == id {
            self = replacement
            return true
        }

        guard var children else {
            return false
        }

        for index in children.indices {
            if children[index].replaceObject(id: id, with: replacement) {
                self.children = children
                reparentChildren()
                return true
            }
        }

        return false
    }

    private func reparented(under parentPath: String, separator: String) -> NBTObject {
        return NBTObject(
            id: id,
            name: name,
            data: data,
            path: "\(parentPath)\(separator)\(name)",
            children: children
        )
    }

    private mutating func updatePathAfterNameChange(from oldName: String) {
        if path.hasSuffix(oldName) {
            path = "\(path.dropLast(oldName.count))\(name)"
        } else {
            path = name
        }

        reparentChildren()
    }

    private mutating func reparentChildren() {
        storedChildren = normalizedChildren(storedChildren)
    }

    private func normalizedChildren(_ children: [NBTObject]?) -> [NBTObject]? {
        children?.isEmpty == true
            ? nil
            : children?.map { $0.reparented(under: path, separator: data.childPathSeparator) }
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
