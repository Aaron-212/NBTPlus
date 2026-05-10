import SwiftUI

@main
struct NBTPlusApp: App {
    var body: some Scene {
        DocumentGroup(newDocument: NBTDocument()) { file in
            ContentView(document: file.$document)
        }
    }
}
