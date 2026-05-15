import SwiftUI

struct ContentView: View {
    @Binding var document: NBTDocument
    @State private var isInspectorPresented = false
    @State private var selectedObjectIDs = Set<NBTObject.ID>()
    @State private var selectedTab = InspectorTabs.ValueInspector

    var body: some View {
        TableView(decoded: $document.object, selectedObjectIDs: $selectedObjectIDs)
            .toolbar(id: "main") {
                ToolbarItem(id: "toggleinspector", placement: .primaryAction) {
                    Button {
                        isInspectorPresented.toggle()
                    } label: {
                        Label("Toggle Inspector", systemImage: "sidebar.trailing")
                    }
                }
            }
            .inspector(isPresented: $isInspectorPresented) {
                VStack(spacing: 0) {
                    Picker(selection: $selectedTab) {
                        Image(systemName: "pencil")
                            .tag(InspectorTabs.ValueInspector)
                        Image(systemName: "number")
                            .tag(InspectorTabs.HexInspector)
                    } label: {
                        EmptyView()
                    }
                    .pickerStyle(.segmented)
                    .buttonBorderShape(.capsule)
                    .controlSize(.large)
                    .buttonSizing(.flexible)
                    .padding(.horizontal)

                    Group {
                        switch selectedTab {
                        case .ValueInspector:
                            NBTValueInspectorView(object: selectedObjectBinding)
                        case .HexInspector:
                            NBTHexInspectorView(data: document.data)
                        }
                    }
                }
                .inspectorColumnWidth(min: 360, ideal: 360, max: 640)
            }
    }

    private var selectedObjectBinding: Binding<NBTObject>? {
        guard let selectedObjectID = selectedObjectIDs.first,
            document.object.object(id: selectedObjectID) != nil
        else {
            return nil
        }

        return Binding {
            document.object.object(id: selectedObjectID) ?? document.object
        } set: { updatedObject in
            document.object.replaceObject(id: selectedObjectID, with: updatedObject)
        }
    }

    enum InspectorTabs {
        case ValueInspector
        case HexInspector
    }
}

#Preview {
    ContentView(document: .constant(NBTDocument()))
}
