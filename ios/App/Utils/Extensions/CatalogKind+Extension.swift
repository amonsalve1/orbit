//
//  CatalogKind+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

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

}
