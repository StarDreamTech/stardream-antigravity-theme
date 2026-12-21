import Cocoa

let application = NSApplication.shared
application.setActivationPolicy(.accessory)
if let id = Bundle.main.bundleIdentifier,
  NSRunningApplication.runningApplications(withBundleIdentifier: id).contains(where: {
    $0.processIdentifier != ProcessInfo.processInfo.processIdentifier
      && $0.bundleURL == Bundle.main.bundleURL
  })
{
  print("星芽已启动。")
  exit(0)
}
if CommandLine.arguments.contains("--foreground") {
  print(AXIsProcessTrusted() ? "星芽 · 已启用输入框跟随" : "星芽 · 按窗口估算位置")
  fflush(stdout)
}
let companion = Companion()
application.delegate = companion
application.run()
