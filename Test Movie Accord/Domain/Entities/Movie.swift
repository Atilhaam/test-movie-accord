//
//  Movie.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation

struct Movie: Identifiable, Hashable {
    let adult: Bool?
    let backdropPath: String?
    let genreIds: [Int]?
    let id: Int?
    let originalLanguage: String?
    let originalTitle: String?
    let overview: String?
    let popularity: Double?
    let posterPath: String?
    let releaseDate: String?
    let title: String?
    let video: Bool?
    let voteAverage: Double?
    let voteCount: Int?
}
