import SwiftUI

// A wrapper that gives each NBT value a stable identity from its hierarchy path.
struct NBTNode: Identifiable {
    let path: String
    let name: String
    let data: NBT

    var id: String { path }

    var children: [NBTNode]? {
        switch data {
        case .compound(let values):
            let mapped = values.keys.sorted().compactMap { key in
                values[key].map {
                    NBTNode(path: "\(path).\(key)", name: key, data: $0)
                }
            }
            return mapped.isEmpty ? nil : mapped

        case .list(_, let elements):
            let mapped = elements.enumerated().map { index, element in
                NBTNode(path: "\(path)[\(index)]", name: "[\(index)]", data: element)
            }
            return mapped.isEmpty ? nil : mapped

        case .byteArray(let elements):
            let mapped = elements.enumerated().map { index, element in
                NBTNode(path: "\(path)[\(index)]", name: "[\(index)]", data: .byte(element))
            }
            return mapped.isEmpty ? nil : mapped

        case .intArray(let elements):
            let mapped = elements.enumerated().map { index, element in
                NBTNode(path: "\(path)[\(index)]", name: "[\(index)]", data: .int(element))
            }
            return mapped.isEmpty ? nil : mapped

        case .longArray(let elements):
            let mapped = elements.enumerated().map { index, element in
                NBTNode(path: "\(path)[\(index)]", name: "[\(index)]", data: .long(element))
            }
            return mapped.isEmpty ? nil : mapped

        default:
            return nil
        }
    }

    var stringValue: String {
        switch data {
        case .compound, .list, .byteArray, .intArray, .longArray: return ""
        case .byte(let value): return "\(value)"
        case .short(let value): return "\(value)"
        case .int(let value): return "\(value)"
        case .long(let value): return "\(value)"
        case .float(let value): return "\(value)"
        case .double(let value): return "\(value)"
        case .string(let value): return value
        }
    }
}

struct TableView: View {
    @Binding var decoded: NBTObject
    @State private var searchText = ""
    @State private var selectedNodeIDs = Set<NBTNode.ID>()
    @State private var expandedNodeIDs = Set<NBTNode.ID>()

    var body: some View {
        let rootName = decoded.name
        let rootNodes = [NBTNode(path: rootName, name: rootName, data: decoded.root)]

        // Provide the children keypath to enable hierarchical outlines
        Table(rootNodes, children: \.children, selection: $selectedNodeIDs) {
            TableColumn("Name") { node in
                Text(node.name)
            }
            .width(min: 180, ideal: 180)

            TableColumn("Type") { node in
                Text(node.data.typeString)
                    .foregroundStyle(.secondary)
                    .font(.system(.body, design: .monospaced))
            }
            .width(min: 80, ideal: 80, max: 160)

            TableColumn("Value") { node in
                Text(node.stringValue)
                    .textSelection(.enabled)
                    .monospacedDigit()
            }
            .width(min: 180, ideal: 320)
        }
        .searchable(text: $searchText, prompt: "Search in NBT")
        .toolbar(id: "editingtools") {
            ToolbarItem(id: "addkey", placement: .principal) {
                Button {

                } label: {
                    Label("Add Key", systemImage: "plus")
                }

            }

            ToolbarItem(id: "removekey", placement: .principal) {
                Button {

                } label: {
                    Label("Remove Key", systemImage: "minus")
                }
            }
        }
    }
}
