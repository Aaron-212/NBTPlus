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
    @State private var valueText: String
    @State private var validationMessage: String?

    init(object: Binding<NBTObject>) {
        self._object = object
        self._valueText = State(initialValue: object.wrappedValue.stringValue)
    }

    var body: some View {
        Form {
            Section("Identity") {
                TextField("Name", text: $object.name)
                LabeledContent("Path", value: object.path)
                LabeledContent("Type") {
                    Text(object.typeString)
                        .font(.system(.body, design: .monospaced))
                }
            }

            Section {
                switch object.data {
                case .byte, .short, .int, .long, .float, .double:
                    TextField("Value", text: $valueText)
                        .monospacedDigit()
                        .onChange(of: valueText) {
                            applyValueText()
                        }

                case .string:
                    TextEditor(text: stringValueBinding)
                        .font(.body)
                        .frame(minHeight: 120)
                        .scrollContentBackground(.hidden)

                case .compound, .list, .byteArray, .intArray, .longArray:
                    LabeledContent("Children Count", value: "\(object.children?.count ?? 0)")
                }
            } header: {
                Text("Edit")
            } footer: {
                if let validationMessage {
                    Text(validationMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .onChange(of: object.id) {
            resetValueText()
        }
        .onChange(of: object.data.type) {
            resetValueText()
        }
    }

    private var stringValueBinding: Binding<String> {
        Binding {
            guard case .string(let value) = object.data else {
                return ""
            }

            return value
        } set: { value in
            object.data = .string(value)
        }
    }

    private func resetValueText() {
        valueText = object.stringValue
        validationMessage = nil
    }

    private func applyValueText() {
        let trimmedValue = valueText.trimmingCharacters(in: .whitespacesAndNewlines)

        switch object.data {
        case .byte:
            guard let value = UInt8(trimmedValue) else {
                validationMessage = "Enter a whole number from 0 to 255."
                return
            }

            object.data = .byte(value)

        case .short:
            guard let value = Int16(trimmedValue) else {
                validationMessage = "Enter a whole number from -32768 to 32767."
                return
            }

            object.data = .short(value)

        case .int:
            guard let value = Int32(trimmedValue) else {
                validationMessage = "Enter a whole number from -2147483648 to 2147483647."
                return
            }

            object.data = .int(value)

        case .long:
            guard let value = Int64(trimmedValue) else {
                validationMessage = "Enter a whole number from -9223372036854775808 to 9223372036854775807."
                return
            }

            object.data = .long(value)

        case .float:
            guard let value = Float32(trimmedValue) else {
                validationMessage = "Enter a 32-bit floating-point number."
                return
            }

            object.data = .float(value)

        case .double:
            guard let value = Double(trimmedValue) else {
                validationMessage = "Enter a 64-bit floating-point number."
                return
            }

            object.data = .double(value)

        default:
            return
        }

        validationMessage = nil
    }
}

#Preview {
    NBTValueInspectorView(
        object: .constant(
            NBTObject(name: "Health", data: .float(20))
        )
    )
}
