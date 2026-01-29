import SwiftUI
import CoreImage.CIFilterBuiltins
import UIKit

struct TOTPSetupView: View {
    let email: String
    let issuer: String
    let onComplete: (String) -> Void
    let onCancel: () -> Void
    
    @State private var secret = TOTPService.shared.generateSecret()
    @State private var code: String = ""
    @State private var errorMessage: String = ""
    @Environment(\.appStyle) private var appStyle
    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()
    
    var otpauthURL: String {
        "otpauth://totp/\(issuer):\(email)?secret=\(secret)&issuer=\(issuer)&algorithm=SHA1&digits=6&period=30"
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Text("Scan this code with Google Authenticator, Microsoft Authenticator, or any TOTP-compatible app, then enter the current 6-digit code.")
                        .font(.custom("Poppins-Regular", size: 14))
                        .foregroundColor(appStyle.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    qrImageView
                        .frame(width: 220, height: 220)
                        .padding()
                        .background(appStyle.surface)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
                    
                    VStack(spacing: 8) {
                        Text("Setup Key")
                            .font(.custom("Poppins-SemiBold", size: 14))
                            .foregroundColor(appStyle.textSecondary)
                        Text(secret)
                            .font(.custom("Poppins-Medium", size: 16))
                            .foregroundColor(appStyle.textPrimary)
                            .textSelection(.enabled)
                        Button(action: regenerateSecret) {
                            Label("Generate New Key", systemImage: "arrow.clockwise")
                        }
                        .font(.custom("Poppins-Medium", size: 14))
                        .foregroundColor(appStyle.accent)
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Enter 6-digit Code")
                            .font(.custom("Poppins-SemiBold", size: 16))
                        TextField("123456", text: $code)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(appStyle.surface)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.custom("Poppins-Medium", size: 14))
                            .foregroundColor(appStyle.error)
                    }
                    
                    Button(action: confirmSetup) {
                        Text("Enable Authenticator")
                            .font(.custom("Poppins-SemiBold", size: 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(appStyle.accent)
                            .cornerRadius(16)
                            .shadow(color: appStyle.accent.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(code.count != 6)
                    .opacity(code.count == 6 ? 1 : 0.6)
                }
                .padding()
            }
            .navigationTitle("Authenticator Setup")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                        .font(.custom("Poppins-Medium", size: 14))
                }
            }
        }
    }
    
    private var qrImageView: some View {
        Group {
            if let image = generateQRCode(from: otpauthURL) {
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
            } else {
                Image(systemName: "qrcode")
                    .resizable()
                    .scaledToFit()
            }
        }
    }
    
    private func generateQRCode(from string: String) -> UIImage? {
        let data = Data(string.utf8)
        filter.setValue(data, forKey: "inputMessage")
        if let outputImage = filter.outputImage {
            if let cgImage = context.createCGImage(outputImage.transformed(by: CGAffineTransform(scaleX: 10, y: 10)), from: outputImage.extent) {
                return UIImage(cgImage: cgImage)
            }
        }
        return nil
    }
    
    private func regenerateSecret() {
        secret = TOTPService.shared.generateSecret()
        code = ""
        errorMessage = ""
    }
    
    private func confirmSetup() {
        guard TOTPService.shared.verifyTOTP(secretBase32: secret, code: code) else {
            errorMessage = "Invalid code. Make sure your authenticator time is correct."
            return
        }
        errorMessage = ""
        onComplete(secret)
    }
}

