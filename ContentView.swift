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
struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var value = "0"
    @State private var runningNumber = 0.0
    @State private var currentOperation: String? = nil
    @State private var secondaryExpression = ""
    @State private var isNewInput = true
    @State private var secretSequence = ""
    @State private var isVaultUnlocked = false
    
    private let haptic = UIImpactFeedbackGenerator(style: .light)

    let buttons: [[CalculatorButton]] = [
        [.action("delete.left"), .action("AC"), .action("%"), .operation("÷")],
        [.digit("7"), .digit("8"), .digit("9"), .operation("×")],
        [.digit("4"), .digit("5"), .digit("6"), .operation("−")],
        [.digit("1"), .digit("2"), .digit("3"), .operation("+")],
        [.action("+/-"), .digit("0"), .digit("."), .action("=")]
    ]

    var body: some View {
        Group {
            if isVaultUnlocked {
                VaultView(isUnlocked: $isVaultUnlocked)
            } else {
                calculatorBody
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .background {
                isVaultUnlocked = false
                secretSequence = ""
            }
        }
    }

    private var calculatorBody: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            VStack(spacing: 12) {
                HStack {
                    topButton(icon: "clock")
                    Spacer()
                    topButton(icon: "list.bullet.rectangle")
                }
                .padding(.horizontal, 20).padding(.top, 10)
                
                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(secondaryExpression)
                        .font(.system(size: 24))
                        .foregroundColor(.gray)
                        .frame(height: 30)
                    
                    Text(value)
                        .font(.system(size: 88, weight: .light))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, alignment: .trailing)

                VStack(spacing: 12) {
                    ForEach(buttons, id: \.self) { row in
                        HStack(spacing: 12) {
                            ForEach(row, id: \.self) { item in
                                Button(action: { didTap(item) }) {
                                    ZStack {
                                        Circle().fill(item.backgroundColor)
                                        Circle().stroke(Color.white.opacity(0.08), lineWidth: 0.5)
                                        if item.label == "delete.left" {
                                            Image(systemName: "delete.left")
                                                .font(.system(size: 26, weight: .medium))
                                        } else {
                                            Text(item.label)
                                                .font(.system(size: 34, weight: .regular))
                                        }
                                    }
                                    .foregroundColor(.white)
                                    .frame(width: buttonSize(), height: buttonSize())
                                }
                                .buttonStyle(CirclePressStyle())
                            }
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
    private func topButton(icon: String) -> some View {
        Button(action: { haptic.impactOccurred() }) {
            ZStack {
                Circle().fill(Color(red: 0.12, green: 0.12, blue: 0.13))
                Circle().stroke(Color.white.opacity(0.15), lineWidth: 0.5)
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white)
            }
            .frame(width: 44, height: 44)
        }
    }

    private func buttonSize() -> CGFloat {
        let spacing: CGFloat = 12
        return (UIScreen.main.bounds.width - (spacing * 5)) / 4
    }

    private func didTap(_ item: CalculatorButton) {
        haptic.impactOccurred()
        
        // Passcode trigger
        secretSequence.append(item.label)
        if secretSequence.count > 20 { secretSequence = String(secretSequence.suffix(20)) }
        if secretSequence.hasSuffix("67+67") {
            secretSequence = ""
            withAnimation { isVaultUnlocked = true }
            return
        }

        switch item {
        case .digit(let n): handleDigit(n)
        case .operation(let o): handleOperation(o)
        case .action(let a): handleAction(a)
        }
    }

    private func handleDigit(_ n: String) {
        if isNewInput || value == "0" {
            value = n
            isNewInput = false
        } else {
            value += n
        }
    }

    private func handleOperation(_ o: String) {
        runningNumber = Double(value) ?? 0
        currentOperation = o
        secondaryExpression = "\(formatNumber(runningNumber)) \(o)"
        isNewInput = true
    }

    private func handleAction(_ a: String) {
        switch a {
        case "AC":
            value = "0"; runningNumber = 0; currentOperation = nil; secondaryExpression = ""; isNewInput = true; secretSequence = ""
        case "delete.left":
            if value.count > 1 { value.removeLast() } else { value = "0"; isNewInput = true }
        case "=":
            let cur = Double(value) ?? 0
            var res = cur
            if let op = currentOperation {
                if op == "+" { res = runningNumber + cur }
                else if op == "−" { res = runningNumber - cur }
                else if op == "×" { res = runningNumber * cur }
                else if op == "÷" { res = cur == 0 ? 0 : runningNumber / cur }
                secondaryExpression = "\(formatNumber(runningNumber)) \(op) \(formatNumber(cur)) ="
                value = formatNumber(res)
                currentOperation = nil
                isNewInput = true
            }
        case "+/-":
            if let num = Double(value), num != 0 { value = formatNumber(-num) }
        case "%":
            if let num = Double(value) { value = formatNumber(num / 100.0) }
        case ".":
            if isNewInput { value = "0."; isNewInput = false }
            else if !value.contains(".") { value += "." }
        default: break
        }
    }

    private func formatNumber(_ n: Double) -> String {
        if n.truncatingRemainder(dividingBy: 1) == 0 && abs(n) < 1e12 {
            return String(format: "%.0f", n)
        }
        return String(format: "%.g", n)
    }
}

    }

