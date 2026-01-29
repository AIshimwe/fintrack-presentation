import SwiftUI

struct AnimatedCounter: View {
    let value: Double
    let format: String
    
    @State private var displayValue: Double = 0
    
    var body: some View {
        Text(String(format: format, displayValue))
            .onAppear {
                withAnimation(.easeOut(duration: 1.0)) {
                    displayValue = value
                }
            }
            .onChange(of: value) {
                withAnimation(.easeOut(duration: 0.8)) {
                    displayValue = value
                }
            }
    }
}

#Preview {
    VStack(spacing: 20) {
        AnimatedCounter(value: 1234.56, format: "%.2f")
        AnimatedCounter(value: 999.99, format: "%.2f")
    }
    .font(.title)
}
