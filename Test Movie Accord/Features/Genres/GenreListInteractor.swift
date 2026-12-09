//
//  GenreListInteractor.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

struct GenreListInteractor {
    let repository: MovieListRepository

    func load() async throws -> [MovieGenre] {
        try await repository.getMovieGenres()
    }
}
