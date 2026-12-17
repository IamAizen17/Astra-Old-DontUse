import SwiftUI

struct ProjectBackupPasswordSheet: View {
    let title: String
    let message: String
    let requiresConfirmation: Bool
    let onConfirm: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var password = ""
    @State private var confirmation = ""
    @State private var passwordVisible = false

    private var isValid: Bool {
        password.count >= 12 && (!requiresConfirmation || password == confirmation)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text(message)
                    .font(.system(size: 13))
                    .foregroundStyle(EditorPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)

                Group {
                    if passwordVisible {
                        TextField("Backup password", text: $password)
                    } else {
                        SecureField("Backup password", text: $password)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(13)
                .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 11))

                if requiresConfirmation {
                    SecureField("Confirm password", text: $confirmation)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(13)
                        .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 11))
                    if !confirmation.isEmpty && confirmation != password {
                        Text("Passwords do not match.")
                            .font(.system(size: 11))
                            .foregroundStyle(.red)
                    }
                }

                HStack(spacing: 8) {
                    Image(systemName: "lock.shield")
                        .foregroundStyle(EditorPalette.accent)
                    Text("Use at least 12 characters. Luma cannot recover a forgotten backup password.")
                        .font(.system(size: 11))
                        .foregroundStyle(EditorPalette.muted)
                }

                Button {
                    onConfirm(password)
                    dismiss()
                } label: {
                    Text("Continue")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(!isValid)
                .opacity(isValid ? 1 : 0.45)
                Spacer(minLength: 0)
            }
            .padding(20)
            .background(EditorPalette.background.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(passwordVisible ? "Hide" : "Show") {
                        passwordVisible.toggle()
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }
}
