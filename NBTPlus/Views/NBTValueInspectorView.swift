import SwiftUI

struct NBTValueInspectorView: View {
    let object: Binding<NBTObject>?

    var body: some View {
        if let object {
            NBTSelectedValueInspector(object: object)
        } else {
            VStack(spacing: 12) {
                Image(systemName: "tag")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)

                Text("No Selection")
                    .font(.headline)

                Text("Select an NBT value to inspect it.")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
        }
    }
}

private struct NBTSelectedValueInspector: View {
    @Binding var object: NBTObject

    var body: some View {
        Form {
            Section("Identity") {
                LabeledContent("Name", value: object.name)
                LabeledContent("Path", value: object.path)
                LabeledContent("Type") {
                    Text(object.typeString)
                        .font(.system(.body, design: .monospaced))
                }
            }

            Section("Value") {
                if object.stringValue.isEmpty {
                    LabeledContent("Children Count", value: "\(object.children?.count ?? 0)")
                } else {
                    Text(object.stringValue)
                        .textSelection(.enabled)
                        .monospacedDigit()
                }
            }
        }
        .formStyle(.grouped)
    }
}

#Preview {
    NBTValueInspectorView(
        object: .constant(
            NBTObject(name: "Health", data: .float(20))
        )
    )
}
