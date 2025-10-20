//
//  EmojiArtDocumentView.swift
//  Emoji Art
//
//  Created by Кирилл on 17.10.2025.
//

import SwiftUI

struct EmojiArtDocumentView: View {
    typealias Emoji = EmojiArt.Emoji

    @ObservedObject var document: EmojiArtDocument
    
    private let emojis = "👻🍎😃🤪☹️🤯🐶🐭🦁🐵🦆🐝🐢🐄🐖🌲🌴🌵🍄🌞🌎🔥🌈🌧️🌨️☁️⛄️⛳️🚗🚙🚓🚲🛺🏍️🚘✈️🛩️🚀🚁🏰🏠❤️💤⛵️"
    
    private let paletteEmojiSize: CGFloat = 40
    
    var body: some View {
        VStack(spacing: 0) {
            documentBody
            PaletteChooser()
                .font(.system(size: paletteEmojiSize))
                .padding(.horizontal)
                .scrollIndicators(.hidden)
        }
    }
    private var documentBody: some View {
        GeometryReader { geometry in
            ZStack {
                Color.white
                documentContents(in: geometry)
                    .scaleEffect(zoom * (selectedEmojis.isEmpty ? gestureZoom : 1))
                    .offset(pan + gesturePan)
                    .onTapGesture {
                        selectedEmojis.removeAll()
                    }
            }
            .gesture(panGesture.simultaneously(with: zoomGesture))
            .dropDestination(for: Sturldata.self) { sturldatas, location in
                return drop(sturldatas, at: location, in: geometry)
            }
        }
    }
    
    @State private var zoom: CGFloat = 0.5
    @State private var pan: CGOffset = .zero
    @State private var selectedEmojis = Set<Emoji.ID>()
    
    
    @GestureState private var gestureZoom: CGFloat = 1
    @GestureState private var gesturePan: CGOffset = .zero
    @GestureState private var gestureEmoji: CGOffset = .zero
    @GestureState private var gestureEmojiZoom: CGFloat = 1
    
    private var zoomGesture: some Gesture {
        MagnificationGesture()
            .updating($gestureZoom) { inMotionPinchScale, gestureZoom, _ in
                if selectedEmojis.isEmpty {
                    gestureZoom = inMotionPinchScale
                }
            }
            .updating($gestureEmojiZoom) { inMotionPinchScale, gestureEmojiZoom, _ in
                if !selectedEmojis.isEmpty {
                    gestureEmojiZoom = inMotionPinchScale
                }
            }
            .onEnded { endingPinchScale in
                if selectedEmojis.isEmpty {
                    zoom *= endingPinchScale
                } else {
                    for id in selectedEmojis {
                        if let emoji = document.emojis.first(where: { id == $0.id }) {
                            document.scaleEmoji(emoji, by: endingPinchScale)
                        }
                    }
                }
            }
    }
    
    private var panGesture: some Gesture {
        DragGesture()
            .updating($gesturePan) { value, gesturePan, _ in
                if selectedEmojis.isEmpty {
                    gesturePan = value.translation
                }
            }
            .onEnded { value in
                if selectedEmojis.isEmpty {
                    pan += value.translation
                }
            }
    }
    
    private var emojiDragGesture: some Gesture {
        DragGesture()
            .updating($gestureEmoji) { value, gestureEmoji, _ in
                gestureEmoji = value.translation
            }
            .onEnded { value in
                for id in selectedEmojis {
                    if let emoji = document.emojis.first(where: { $0.id == id}) {
                        document.moveEmoji(emoji, by: value.translation)
                    }
                }
            }
    }
    
    private func toggleSelection(for emoji: Emoji) {
        if selectedEmojis.contains(emoji.id) {
            selectedEmojis.remove(emoji.id)
        } else {
            selectedEmojis.insert(emoji.id)
        }
    }
    
    @ViewBuilder
    private func documentContents(in geometry: GeometryProxy) -> some View {
        AsyncImage(url: document.background)
            .position(Emoji.Position.zero.in(geometry))
        ForEach(document.emojis) { emoji in
            Text(emoji.string)
                .font(emoji.font)
                .overlay {
                    if selectedEmojis.contains(emoji.id) {
                        ZStack(alignment: .topTrailing){
                            Circle().strokeBorder(Color.blue, lineWidth: 2)
                            Image(systemName: "minus.circle.fill")
                                .onTapGesture {
                                    document.deleteEmoji(emoji)
                                }
                                .foregroundStyle(Color.red)                        }
                    }
                }
                .onTapGesture {
                    toggleSelection(for: emoji)
                }
                .offset(selectedEmojis.contains(emoji.id) ? gestureEmoji : .zero)
                .position(emoji.position.in(geometry))
                .gesture(emojiDragGesture)
                .scaleEffect(selectedEmojis.contains(emoji.id) ? gestureEmojiZoom : 1)
        }
    }
    
    private func drop(_ sturldatas: [Sturldata], at location: CGPoint, in geometry: GeometryProxy) -> Bool {
        for sturldata in sturldatas {
            switch sturldata {
            case .url(let url):
                document.setBackground(url)
                return true
            case .string(let emoji):
                document.addEmoji(
                    emoji,
                    at: emojiPosition(at: location, in: geometry),
                size: paletteEmojiSize)
                return true
            default:
                break
            }
        }
        return false
    }
    
    private func emojiPosition(at location: CGPoint, in geometry: GeometryProxy) -> Emoji.Position {
        let center = geometry.frame(in: .local).center
        return Emoji.Position(
            x: Int((location.x - center.x - pan.width) / zoom),
            y: Int(-((location.y - center.y - pan.height) / zoom ))
        )
    }
}



#Preview {
    EmojiArtDocumentView(document: EmojiArtDocument())
        .environmentObject(PaletteStore(named: "Preview"))
}
