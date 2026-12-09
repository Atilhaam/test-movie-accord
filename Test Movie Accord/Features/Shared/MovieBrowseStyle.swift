//
//  MovieBrowseStyle.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import SwiftUI

enum MovieBrowseStyle {
    static let background = Color(red: 0.045, green: 0.055, blue: 0.075)
    static let surface = Color(red: 0.10, green: 0.12, blue: 0.15)
    static let gold = Color(red: 0.98, green: 0.76, blue: 0.37)
}

extension View {
    func movieBrowseStyle() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(MovieBrowseStyle.background.ignoresSafeArea())
            .tint(MovieBrowseStyle.gold)
            .preferredColorScheme(.dark)
    }
}
