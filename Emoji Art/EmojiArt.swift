//
//  EmojiArt.swift
//  Emoji Art
//
//  Created by Кирилл on 17.10.2025.
//

import Foundation

struct EmojiArt {
    var background: URL?
    private(set) var emojis = [Emoji]()
    
    private var uniqueEmojiID = 0
    
    mutating func addEmoji(_ emoji: String, at position: Emoji.Position, size: Int) {
        uniqueEmojiID += 1
        emojis.append(Emoji(
            string: emoji,
            position: position,
            size: size,
            id: uniqueEmojiID
        ))
    }
    
    mutating func moveEmoji(_ emoji: Emoji, by offset: CGOffset) {
        if let index = emojis.firstIndex(where: { $0.id == emoji.id }) {
            emojis[index].position.x += Int(offset.width)
            emojis[index].position.y -= Int(offset.height)
        }
    }
    
    mutating func scaleEmoji(_ emoji: Emoji, by scale: CGFloat) {
        if let index = emojis.firstIndex(where: { $0.id == emoji.id }) {
            let emojiSize = CGFloat(emojis[index].size)
            let finalSize = Int(emojiSize * scale)
            emojis[index].size = finalSize
        }
    }
    
    mutating func deleteEmoji(_ emoji: Emoji) {
        emojis.removeAll(where: { $0.id == emoji.id })
    }
    
    struct Emoji: Identifiable {
        let string: String
        var position: Position
        var size: Int
        var id: Int
        
        struct Position {
            var x: Int
            var y: Int
            
            static let zero = Self(x: 0, y: 0)
        }
    }
}
