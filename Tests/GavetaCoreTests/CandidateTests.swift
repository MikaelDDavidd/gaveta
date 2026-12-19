import Testing
@testable import GavetaCore

@Test(arguments: [
    ("cc.ffitch.shottr", true, true),
    ("com.brave.Browser", false, true),
    ("com.brave.Browser.helper", true, false)
])
func helpersStayOut(id: String, isAccessory: Bool, expected: Bool) {
    #expect(Candidate.isListed(id, isAccessory: isAccessory, path: "/Applications/X.app") == expected)
}

@Test func systemBackgroundStaysOutButInstalledToolsEnter() {
    let dock = "/System/Library/CoreServices/Dock.app"
    let xcode = "/Applications/Xcode.app/Contents/Developer/Library/Xcode/Agents/Xcode Service.app"
    #expect(!Candidate.isListed("com.apple.dock", isAccessory: true, path: dock))
    #expect(Candidate.isListed("com.apple.dt.mcp-server", isAccessory: true, path: xcode))
}
