import SwiftUI

struct TableView: View {
    @Binding var decoded: NBTObject
    @State private var searchText = ""
    @State private var selectedObjectIDs = Set<NBTObject.ID>()

    var body: some View {
        let rootNodes = [decoded]

        Table(rootNodes, children: \.children, selection: $selectedObjectIDs) {
            TableColumn("Name") { object in
                Text(object.name)
            }
            .width(min: 180, ideal: 180)

            TableColumn("Type") { object in
                Text(object.data.typeString)
                    .foregroundStyle(.secondary)
                    .font(.system(.body, design: .monospaced))
            }
            .width(min: 80, ideal: 80, max: 160)

            TableColumn("Value") { object in
                Text(object.stringValue)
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
