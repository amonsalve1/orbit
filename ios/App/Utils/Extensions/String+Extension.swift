//
//  String+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

extension String {

    var shortDate: String {
        guard let date = DateFormatter.apiDate.date(from: self) else { return self }
        return DateFormatter.shortDate.string(from: date).lowercased()
    }

    var firstName: String {
        split(separator: " ").first.map(String.init) ?? self
    }

    var initials: String {
        split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }

    var mediaURL: URL? {
        URL(string: hasPrefix("http") ? self : Config.baseURL + self)
    }

    var largeCoverURL: URL? {
        replacingOccurrences(of: "100x100bb", with: "600x600bb").mediaURL
    }

}
