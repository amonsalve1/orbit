//
//  CatalogKind+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import SwiftUI

extension CatalogKind {

    var symbol: String {
        switch self {
        case .book:
            "book"
        case .game:
            "gamecontroller"
        case .music:
            "music.note"
        case .show:
            "tv"
        }
    }

    var orb: String {
        "orb-\(rawValue)"
    }

    var verb: String {
        switch self {
        case .book:
            "reading"
        case .game:
            "playing"
        case .music:
            "on repeat"
        case .show:
            "watching"
        }
    }

    var layerTitle: String {
        switch self {
        case .book:
            "READING"
        case .game:
            "PLAYING"
        case .music:
            "LISTENING"
        case .show:
            "WATCHING"
        }
    }

    var layerColor: Color {
        switch self {
        case .book:
            Constants.Colors.layerBook
        case .game:
            Constants.Colors.layerGame
        case .music:
            Constants.Colors.layerMusic
        case .show:
            Constants.Colors.layerShow
        }
    }

    var layerArc: String {
        switch self {
        case .book, .show:
            "layer-arc-show"
        case .game:
            "layer-arc-game"
        case .music:
            "layer-arc-music"
        }
    }

    var halo: Color {
        switch self {
        case .book:
            Constants.Colors.layerBook
        case .game:
            Constants.Colors.haloGame
        case .music:
            Constants.Colors.haloMusic
        case .show:
            Constants.Colors.layerShow
        }
    }

    var activity: String {
        "now \(layerTitle.lowercased())"
    }

    var searchTitle: String {
        switch self {
        case .book:
            "books"
        case .game:
            "games"
        case .music:
            "music"
        case .show:
            "shows"
        }
    }

    var searchHint: String {
        switch self {
        case .book:
            "check the spelling, or try the author"
        case .music:
            "check the spelling, or try the artist"
        case .game, .show:
            "check the spelling, or try the full title"
        }
    }

    var coverAspect: CGFloat {
        switch self {
        case .book, .show:
            2.0 / 3.0
        case .game, .music:
            1
        }
    }

}
