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

    var mediaURL: URL? {
        URL(string: hasPrefix("http") ? self : Config.baseURL + self)
    }

}
