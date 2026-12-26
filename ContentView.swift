import SwiftUI

enum CalculatorButton: String {
    case one = "1", two = "2", three = "3", four = "4", five = "5"
    case six = "6", seven = "7", eight = "8", nine = "9", zero = "0"
    case add = "+", subtract = "-", multiply = "×", divide = "÷", equal = "="
    case clear = "AC", decimal = ".", percent = "%", negative = "+/-"

    var buttonColor: Color {
        switch self {
        case .add, .subtract, .multiply, .divide, .equal: return .orange
        case .clear, .negative, .percent: return Color(.lightGray)
        default: return Color(white: 0.2)
        }
    }

    var textColor: Color {
        switch self {
        case .clear, .negative, .percent: return .black
        default: return .white
        }
    }
}

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var value = "0"
    @State private var runningNumber = 0.0
    @State private var currentOperation: CalculatorButton? = nil
    @State private var isNewInput = true
    @State private var secretSequence = ""
    @State private var isVaultUnlocked = false

    let buttons: [[CalculatorButton]] = [
        [.clear, .negative, .percent, .divide],
        [.seven, .eight, .nine, .multiply],
        [.four, .five, .six, .subtract],
        [.one, .two, .three, .add],
        [.zero, .decimal, .equal]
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
                Spacer()

                HStack {
                    Spacer()
                    Text(value)
                        .font(.system(size: 80, weight: .light))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.4)
                }
                .padding(.horizontal, 24)

                ForEach(buttons, id: \.self) { row in
                    HStack(spacing: 12) {
                        ForEach(row, id: \.self) { item in
                            Button(action: { didTap(button: item) }) {
                                Text(item.rawValue)
                                    .font(.system(size: 32, weight: .medium))
                                    .frame(
                                        width: buttonWidth(item: item),
                                        height: buttonHeight(),
                                        alignment: item == .zero ? .leading : .center
                                    )
                                    .padding(.leading, item == .zero ? 28 : 0)
                                    .background(item.buttonColor)
                                    .foregroundColor(item.textColor)
                                    .cornerRadius(buttonHeight() / 2)
                            }
                        }
                    }
                }
            }
            .padding(.bottom, 20)
        }
    }

    private func didTap(button: CalculatorButton) {
        if button == .clear {
            secretSequence = ""
            value = "0"
            runningNumber = 0
            currentOperation = nil
            isNewInput = true
            return
        }

        secretSequence.append(button.rawValue)
        if secretSequence.count > 20 {
            secretSequence = String(secretSequence.suffix(20))
        }

        if secretSequence.hasSuffix("67+67") {
            secretSequence = ""
            value = "0"
            runningNumber = 0
            currentOperation = nil
            isNewInput = true
            withAnimation { isVaultUnlocked = true }
            return
        }

        switch button {
        case .add, .subtract, .multiply, .divide:
            runningNumber = Double(value) ?? 0
            currentOperation = button
            isNewInput = true
        case .equal:
            let current = Double(value) ?? 0
            var result = current
            switch currentOperation {
            case .add: result = runningNumber + current
            case .subtract: result = runningNumber - current
            case .multiply: result = runningNumber * current
            case .divide: result = current == 0 ? 0 : runningNumber / current
            default: break
            }
            value = formatNumber(result)
            currentOperation = nil
            isNewInput = true
        case .negative:
            if let num = Double(value), num != 0 { value = formatNumber(-num) }
        case .percent:
            if let num = Double(value) { value = formatNumber(num / 100.0) }
        case .decimal:
            if isNewInput { value = "0."; isNewInput = false }
            else if !value.contains(".") { value += "." }
        default:
            let num = button.rawValue
            if isNewInput || value == "0" { value = num; isNewInput = false }
            else { value += num }
        }
    }

    private func formatNumber(_ num: Double) -> String {
        if num.truncatingRemainder(dividingBy: 1) == 0 && abs(num) < 1e12 {
            return String(format: "%.0f", num)
        }
        return String(num)
    }

    private func buttonWidth(item: CalculatorButton) -> CGFloat {
        let spacing: CGFloat = 12
        let baseWidth = (UIScreen.main.bounds.width - (spacing * 5)) / 4
        return item == .zero ? (baseWidth * 2 + spacing) : baseWidth
    }

    private func buttonHeight() -> CGFloat {
        return (UIScreen.main.bounds.width - (12 * 5)) / 4
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
