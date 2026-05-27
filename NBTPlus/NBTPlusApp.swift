import SwiftUI

@main
struct NBTPlusApp: App {
    var body: some Scene {
        DocumentGroup(newDocument: NBTDocument()) { file in
            ContentView(document: file.$document)
        }
        .commands {
            CommandGroup(replacing: .help) {
                Link(
                    "Check NBT Format on minecraft.wiki",
                    destination: URL(string: "https://minecraft.wiki/w/NBT_format")!
                )

                Link(
                    "View NBTPlus Repo on GitHub",
                    destination: URL(string: "https://github.com/Aaron-212/NBTPlus")!
                )
            }
        }
    }
}
