import SwiftUI

struct ContentView: View {
    @Binding var document: NBTDocument
    @State private var isInspectorPresented = false

    var body: some View {
        TableView(decoded: $document.object)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isInspectorPresented.toggle()
                    } label: {
                        Label("Toggle Inspector", systemImage: "sidebar.trailing")
                    }
                }
            }
            .inspector(isPresented: $isInspectorPresented) {
                HexView(data: document.data)
                    .inspectorColumnWidth(min: 360, ideal: 360, max: 640)
            }

    }
}

#Preview {
    ContentView(document: .constant(NBTDocument()))
}
