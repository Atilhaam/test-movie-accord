//
//  MovieListInteractor.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

struct MovieListInteractor {
    let repository: MovieListRepository

    let genre: MovieGenre?

    func load(page: Int, query: String) async throws -> MovieListPage {
        if let genre {
            return try await repository.discoverMovies(genreID: genre.id, page: page)
        }
        if query.isEmpty {
            return try await repository.getPopularMovie(page: page)
        }
        return try await repository.searchMovie(query: query, page: page)
    }
}
