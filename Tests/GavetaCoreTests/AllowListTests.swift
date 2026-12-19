import Testing
@testable import GavetaCore

@Test func hiddenAppsLeaveTheList() {
    let allowed = AllowList.bundles(running: ["a", "b", "c", "b"], hidden: ["b"], own: "me")
    #expect(allowed.contains("a") && allowed.contains("c"))
    #expect(!allowed.contains("b"))
    #expect(allowed.count == Set(allowed).count)
}

@Test func ownAppAndSystemNeverHide() {
    let hidden: Set<String> = ["me", "com.apple.controlcenter"]
    let allowed = AllowList.bundles(running: [], hidden: hidden, own: "me")
    #expect(Set(allowed) == AllowList.systemOwners.union(["me"]))
}
