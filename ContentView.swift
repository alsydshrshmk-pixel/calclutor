import SwiftUI

enum CalculatorButton: Hashable {
    case digit(String)
    case operation(String)
    case action(String)

    var label: String {
        switch self {
        case .digit(let value), .operation(let value), .action(let value):
            return value
        }
    }

    var backgroundColor: Color {
        switch self {
        case .operation:
            return Color(red: 1.0, green: 159.0 / 255.0, blue: 10.0 / 255.0)
        case .action(let value) where value == "=":
            return Color(red: 1.0, green: 159.0 / 255.0, blue: 10.0 / 255.0)
        case .action(let value) where value == "AC" || value == "%" || value == "delete.left":
            return Color(red: 92.0 / 255.0, green: 92.0 / 255.0, blue: 95.0 / 255.0)
        default:
            return Color(red: 44.0 / 255.0, green: 44.0 / 255.0, blue: 46.0 / 255.0)
        }
    }
}

struct CirclePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.55 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
    }
}
