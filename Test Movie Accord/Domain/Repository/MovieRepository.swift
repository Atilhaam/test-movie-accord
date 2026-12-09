//
//  MovieRepository.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation

protocol MovieListRepository {
    func reviews(id: Int, page: Int) async throws -> MovieReviewPage
    func videos(id: Int) async throws -> [MovieVideo]
    func getMovieGenres() async throws -> [MovieGenre]
    func discoverMovies(genreID: Int, page: Int) async throws -> MovieListPage
    func getPopularMovie(page: Int) async throws -> MovieListPage
    func getDetailMovie(id: Int) async throws -> Movie
    func searchMovie(query: String, page: Int) async throws -> MovieListPage
}

final class MovieListRepositoryImpl: MovieListRepository {

    private let service: MovieRemoteService

    init(service: MovieRemoteService) {
        self.service = service
    }

    func reviews(id: Int, page: Int) async throws -> MovieReviewPage {
        let response = try await service.reviews(id: id, page: page)
        guard response.page == page else { throw URLError(.badServerResponse) }
        let reviews = response.results.map { item in
            MovieReview(id: item.id, author: item.author, content: item.content,
                        date: item.created_at.flatMap { try? Date.ISO8601FormatStyle().parse($0) },
                        rating: item.author_details?.rating)
        }
        return MovieReviewPage(reviews: reviews, page: response.page, totalPages: response.total_pages)
    }

    func videos(id: Int) async throws -> [MovieVideo] {
        let response = try await service.videos(id: id)
        return response.results.map {
            MovieVideo(key: $0.key, site: $0.site, type: $0.type, isOfficial: $0.official == true)
        }
    }

    func getMovieGenres() async throws -> [MovieGenre] {
        let response = try await service.getMovieGenres()
        return response.genres.map { MovieGenre(id: $0.id, name: $0.name) }
    }

    func discoverMovies(genreID: Int, page: Int) async throws -> MovieListPage {
        try await service.discoverMovies(genreID: genreID, page: page).toEntity(requestedPage: page)
    }

    func getPopularMovie(page: Int) async throws -> MovieListPage {
        try await service.getPopularMovie(page: page).toEntity(requestedPage: page)
    }

    func getDetailMovie(id: Int) async throws -> Movie {
        try await service.getDetailMovie(id: id).toEntity()
    }

    func searchMovie(query: String, page: Int) async throws -> MovieListPage {
        try await service.searchMovie(query: query, page: page).toEntity(requestedPage: page)
    }
}

private extension MovieListResponse {
    func toEntity(requestedPage: Int) -> MovieListPage {
        let currentPage = page ?? requestedPage
        let hasMore = currentPage >= requestedPage && currentPage < (totalPages ?? currentPage)
        return MovieListPage(
            movies: (results ?? []).map { $0.toEntity() },
            nextPage: hasMore ? currentPage + 1 : nil
        )
    }
}

private extension MovieResponse {
    func toEntity() -> Movie {
        Movie(
            adult: adult,
            backdropPath: backdropPath,
            genreIds: genreIds,
            id: id,
            originalLanguage: originalLanguage,
            originalTitle: originalTitle,
            overview: overview,
            popularity: popularity,
            posterPath: posterPath,
            releaseDate: releaseDate,
            title: title,
            video: video,
            voteAverage: voteAverage,
            voteCount: voteCount
        )
    }
}
