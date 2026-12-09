//
//  AppRouter.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Combine
import SwiftUI

enum AppRoute: Hashable {
    case genreMovies(MovieGenre)
    case detailMovie(id: Int)
}

@MainActor
protocol MovieListRouting {
    func showMovie(id: Int)
}

@MainActor
protocol GenreListRouting {
    func showGenre(_ genre: MovieGenre)
}

@MainActor
final class AppRouter: ObservableObject, MovieListRouting, GenreListRouting {
    @Published var path: [AppRoute] = []
    private let repository: MovieListRepository

    init(repository: MovieListRepository) {
        self.repository = repository
    }

    func showMovie(id: Int) {
        path.append(.detailMovie(id: id))
    }

    func showGenre(_ genre: MovieGenre) {
        path.append(.genreMovies(genre))
    }

    func genreList() -> GenreListView {
        let interactor = GenreListInteractor(repository: repository)
        return GenreListView(presenter: GenreListPresenter(interactor: interactor, router: self))
    }

    func movieList(genre: MovieGenre? = nil) -> MovieListView {
        let interactor = MovieListInteractor(repository: repository, genre: genre)
        return MovieListView(presenter: MovieListPresenter(interactor: interactor, router: self))
    }

    @ViewBuilder
    func destination(for route: AppRoute) -> some View {
        switch route {
        case .genreMovies(let genre):
            movieList(genre: genre)
        case .detailMovie(let id):
            let interactor = MovieDetailInteractor(movieID: id, repository: repository)
            MovieDetailView(presenter: MovieDetailPresenter(interactor: interactor))
        }
    }
}
