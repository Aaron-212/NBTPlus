import SwiftUI

struct TableView: View {
    @Binding var decoded: NBTObject
    @State private var searchText = ""
    @Binding var selectedObjectIDs: Set<NBTObject.ID>

    var body: some View {
        let rootNodes = [decoded]

        Table(rootNodes, children: \.children, selection: $selectedObjectIDs) {
            TableColumn("Name") { object in
                Text(object.name)
            }
            .width(min: 180, ideal: 180)

            TableColumn("Type") { object in
                Text(object.typeString)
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
        .searchable(text: $searchText, placement: .toolbarPrincipal, prompt: "Search in NBT")
    }
}
