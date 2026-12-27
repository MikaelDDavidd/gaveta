import CoreGraphics
import Foundation

/// O pedaço da barra de menu onde fica o relógio, em coordenadas do AppKit.
public enum ClockZone {
    /// Do canto direito para dentro, com folga: o texto muda de largura com a data.
    public static let width: CGFloat = 175

    public static func contains(_ point: CGPoint, screen: CGRect, barHeight: CGFloat) -> Bool {
        point.x >= screen.maxX - width && point.x <= screen.maxX
            && point.y > screen.maxY - barHeight && point.y <= screen.maxY
    }
}
