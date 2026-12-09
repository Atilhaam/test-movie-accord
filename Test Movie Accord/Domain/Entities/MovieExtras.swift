//
//  MovieExtras.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation

struct MovieReview: Identifiable {
    let id: String
    let author: String
    let content: String
    let date: Date?
    let rating: Double?
}

struct MovieReviewPage {
    let reviews: [MovieReview]
    let page: Int
    let totalPages: Int

    var nextPage: Int? { page < totalPages ? page + 1 : nil }
}

struct MovieVideo {
    let key: String
    let site: String
    let type: String
    let isOfficial: Bool
}

struct YouTubeTrailer {
    let embedURL: URL
    let watchURL: URL

    init?(video: MovieVideo) {
        guard video.site == "YouTube", video.type == "Trailer",
              video.key.range(of: #"^[A-Za-z0-9_-]{11}$"#, options: .regularExpression) != nil,
              let embed = URL(string: "https://www.youtube.com/embed/\(video.key)?playsinline=1"),
              let watch = URL(string: "https://www.youtube.com/watch?v=\(video.key)") else { return nil }
        embedURL = embed
        watchURL = watch
    }
}
