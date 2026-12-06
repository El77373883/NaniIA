import SwiftUI

struct ChatView: View {
    @EnvironmentObject private var chat: ChatViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 18) {
                            if chat.messages.count == 1 {
                                welcome
                            }
                            ForEach(chat.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 22)
                    }
                    .onChange(of: chat.messages.count) { _ in
                        if let last = chat.messages.last {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }

                composer
            }
            .background(Color.naniBackground.ignoresSafeArea())
            .navigationTitle("NANI IA")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        chat.clearConversation()
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                    .accessibilityLabel("Nueva conversación")
                }
            }
        }
        .tint(Color.naniAccent)
    }

    private var welcome: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.naniAccent.opacity(0.13))
                    .frame(width: 88, height: 88)
                Image(systemName: "sparkles")
                    .font(.system(size: 34, weight: .medium))
                    .foregroundStyle(Color.naniAccent)
            }
            Text("Hola, soy NANI")
                .font(.system(size: 27, weight: .semibold, design: .rounded))
            Text("Tu espacio de ideas, aprendizaje y memoria.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            HStack(spacing: 8) {
                suggestion("Quiero enseñarte algo")
                suggestion("¿Qué puedes hacer?")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 42)
        .padding(.bottom, 18)
    }

    private func suggestion(_ title: String) -> some View {
        Button {
            chat.draft = title
        } label: {
            Text(title)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.naniPanel, in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.08), lineWidth: 1))
        }
        .foregroundStyle(.white)
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 10) {
            TextField("Escribe a NANI...", text: $chat.draft, axis: .vertical)
                .lineLimit(1...5)
                .padding(.horizontal, 15)
                .padding(.vertical, 12)
                .background(Color.naniPanel, in: RoundedRectangle(cornerRadius: 22))
                .submitLabel(.send)
                .onSubmit { chat.send() }

            Button {
                chat.send()
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 44, height: 44)
                    .background(Color.naniAccent, in: Circle())
            }
            .disabled(chat.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(chat.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            .accessibilityLabel("Enviar mensaje")
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial)
    }
}

private struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.role == .user { Spacer(minLength: 45) }
            Text(message.text)
                .font(.body)
                .foregroundStyle(.white)
                .padding(.horizontal, 15)
                .padding(.vertical, 12)
                .background(
                    message.role == .user ? Color.naniAccent.opacity(0.28) : Color.naniPanel,
                    in: RoundedRectangle(cornerRadius: 19)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 19)
                        .stroke(.white.opacity(0.06), lineWidth: 1)
                }
            if message.role == .assistant { Spacer(minLength: 35) }
        }
        .frame(maxWidth: .infinity)
    }
}
