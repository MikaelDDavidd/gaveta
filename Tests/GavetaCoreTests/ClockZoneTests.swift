import CoreGraphics
import Foundation
import Testing
@testable import GavetaCore

private let tela = CGRect(x: 0, y: 0, width: 1512, height: 982)
private let aoLado = CGRect(x: 1512, y: 0, width: 1920, height: 1080)

@Test(arguments: [CGPoint(x: 1420, y: 966), CGPoint(x: 1512, y: 982), CGPoint(x: 1340, y: 949)])
func pointerOnTheClock(point: CGPoint) {
    #expect(ClockZone.contains(point, screen: tela, barHeight: 34))
}

@Test(arguments: [CGPoint(x: 1300, y: 966), CGPoint(x: 1420, y: 940), CGPoint(x: 1600, y: 966)])
func pointerAwayFromTheClock(point: CGPoint) {
    #expect(!ClockZone.contains(point, screen: tela, barHeight: 34))
}

@Test func everyScreenHasItsOwnCorner() {
    #expect(ClockZone.contains(CGPoint(x: 3400, y: 1070), screen: aoLado, barHeight: 30))
}
