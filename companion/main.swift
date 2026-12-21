import Cocoa

let application = NSApplication.shared
application.setActivationPolicy(.accessory)
let companion = Companion()
application.delegate = companion
application.run()
