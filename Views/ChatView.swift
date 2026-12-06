import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit

struct ChatView: View {
    @EnvironmentObject private var chat: ChatViewModel
    @FocusState private var inputFocused: Bool
    @State private var showFiles = false
    @State private var showPhotos = false
    @State private var photoItem: PhotosPickerItem?

    private var canSend: Bool {
        !chat.isSending &&
        (!chat.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || chat.pending != nil)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 16) {
                            if chat.messages.count == 1 {
                                welcome
                                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                            }
                            ForEach(chat.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                                    .transition(.asymmetric(
                                        insertion: .move(edge: .bottom).combined(with: .opacity),
                                        removal: .opacity))
                            }
                            if chat.isSending {
                                TypingIndicator()
                                    .id("typing")
                                    .transition(.opacity)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: chat.messages)
                        .animation(.easeInOut(duration: 0.2), value: chat.isSending)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onTapGesture { inputFocused = false }
                    .onChange(of: chat.messages.count) { _ in
                        if let last = chat.messages.last {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: chat.isSending) { sending in
                        if sending {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo("typing", anchor: .bottom)
                            }
                        }
                    }
                }

                Divider()
                composer
            }
            .background(Color.naniBackground.ignoresSafeArea())
            .navigationTitle("NANI IA")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation { chat.clearConversation() }
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                    .accessibilityLabel("Nueva conversación")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Listo") { inputFocused = false }
                        .fontWeight(.semibold)
                }
            }
        }
        .tint(Color.naniAccent)
        .fileImporter(isPresented: $showFiles,
                      allowedContentTypes: [.item],
                      allowsMultipleSelection: false) { result in
            if case .success(let urls) = result, let url = urls.first {
                chat.attach(url: url)
            }
        }
        .alert("Archivo", isPresented: Binding(
            get: { chat.attachError != nil },
            set: { if !$0 { chat.attachError = nil } }
        )) {
            Button("Entendido", role: .cancel) {}
        } message: {
            Text(chat.attachError ?? "")
        }
    }

    private var welcome: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.naniAccent.opacity(0.12))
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
            inputFocused = true
        } label: {
            Text(title)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color.naniPanel, in: Capsule())
                .overlay(Capsule().stroke(Color.naniBorder, lineWidth: 1))
        }
        .buttonStyle(PressableStyle())
        .foregroundStyle(.primary)
    }

    private var composer: some View {
        VStack(spacing: 8) {
            if let file = chat.pending {
                HStack(spacing: 8) {
                    Image(systemName: "doc.fill")
                        .foregroundStyle(Color.naniAccent)
                    Text(file.name)
                        .font(.footnote)
                        .lineLimit(1)
                    Spacer()
                    Button {
                        withAnimation { chat.pending = nil }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color.naniPanel, in: RoundedRectangle(cornerRadius: 12))
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            HStack(alignment: .bottom, spacing: 10) {
                Menu {
                    Button { showFiles = true } label: {
                        Label("Archivo", systemImage: "doc")
                    }
                    Button { showPhotos = true } label: {
                        Label("Foto o video", systemImage: "photo")
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.naniAccent)
                        .frame(width: 44, height: 44)
                        .background(Color.naniPanel, in: Circle())
                }
                .accessibilityLabel("Adjuntar")

                TextField("Escribe a NANI...", text: $chat.draft, axis: .vertical)
                    .lineLimit(1...5)
                    .focused($inputFocused)
                    .padding(.horizontal, 15)
                    .padding(.vertical, 12)
                    .background(Color.naniPanel, in: RoundedRectangle(cornerRadius: 22))
                    .submitLabel(.send)
                    .onSubmit { sendNow() }

                Button {
                    sendNow()
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.naniAccent, in: Circle())
                }
                .buttonStyle(PressableStyle())
                .disabled(!canSend)
                .opacity(canSend ? 1 : 0.35)
                .animation(.easeInOut(duration: 0.2), value: canSend)
                .accessibilityLabel("Enviar mensaje")
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(Color.naniBackground)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: chat.pending?.name)
        .photosPicker(isPresented: $showPhotos,
                      selection: $photoItem,
                      matching: .any(of: [.images, .videos]))
        .onChange(of: photoItem) { item in
            guard let item = item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    let ext = item.supportedContentTypes.first?.preferredFilenameExtension ?? "jpg"
                    chat.attach(data: data, name: "foto.\(ext)")
                } else {
                    chat.attachError = "No pude leer la foto."
                }
                photoItem = nil
            }
        }
    }

    private func sendNow() {
        guard canSend else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        chat.send()
    }
}

private struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        let isUser = message.role == .user
        HStack {
            if isUser { Spacer(minLength: 45) }
            VStack(alignment: .leading, spacing: 6) {
                if let name = message.attachmentName {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.fill")
                        Text(name).lineLimit(1)
                    }
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(isUser ? Color.white.opacity(0.9) : Color.naniAccent)
                }
                if !message.text.isEmpty {
                    Text(message.text)
                        .font(.body)
                        .foregroundStyle(isUser ? Color.white : Color.primary)
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 11)
            .background(
                isUser ? Color.naniAccent : Color.naniPanel,
                in: RoundedRectangle(cornerRadius: 19)
            )
            if !isUser { Spacer(minLength: 35) }
        }
        .frame(maxWidth: .infinity)
    }
}

private struct TypingIndicator: View {
    @State private var on = false

    var body: some View {
        HStack {
            HStack(spacing: 5) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Color.naniAccent.opacity(0.75))
                        .frame(width: 7, height: 7)
                        .scaleEffect(on ? 1 : 0.5)
                        .animation(
                            .easeInOut(duration: 0.55)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.18),
                            value: on)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.naniPanel, in: RoundedRectangle(cornerRadius: 19))
            Spacer(minLength: 35)
        }
        .frame(maxWidth: .infinity)
        .onAppear { on = true }
    }
}
