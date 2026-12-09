//
//  MovieDetailInteractor.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

struct MovieDetailInteractor {
    let movieID: Int
    let repository: MovieListRepository

    func loadReviews(page: Int) async throws -> MovieReviewPage {
        try await repository.reviews(id: movieID, page: page)
    }

    func loadTrailer() async throws -> YouTubeTrailer? {
        let videos = try await repository.videos(id: movieID)
        let official = videos.lazy.filter { $0.isOfficial }.compactMap(YouTubeTrailer.init).first
        return official ?? videos.lazy.compactMap(YouTubeTrailer.init).first
    }

    func loadMovie() async throws -> Movie {
        try await repository.getDetailMovie(id: movieID)
    }
}
