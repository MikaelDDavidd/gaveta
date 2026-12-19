import Testing
@testable import GavetaCore

@Test(arguments: [
    ("cc.ffitch.shottr", true, true),
    ("com.brave.Browser", false, true),
    ("com.brave.Browser.helper", true, false),
    ("com.apple.dock", true, false),
    ("com.apple.Safari", false, true),
    ("com.apple.controlcenter", true, false),
    ("me", true, false)
])
func onlyUsefulAppsAreListed(id: String, isAccessory: Bool, expected: Bool) {
    #expect(Candidate.isListed(id, isAccessory: isAccessory, own: "me") == expected)
}
