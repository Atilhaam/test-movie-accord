//
//  MovieListPresenter.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Combine
import Foundation

@MainActor
final class MovieListPresenter: ObservableObject {
    private let interactor: MovieListInteractor
    private let router: MovieListRouting
    private var nextPage: Int? = 1
    private var generation = 0

    @Published private(set) var movies: [Movie] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published var searchText = "" {
        didSet {
            guard searchText != oldValue else { return }
            generation += 1
            nextPage = 1
            movies = []
            isLoading = false
            errorMessage = nil
        }
    }

    init(interactor: MovieListInteractor, router: MovieListRouting) {
        self.interactor = interactor
        self.router = router
    }

    var genre: MovieGenre? { interactor.genre }
    var isEmptyResult: Bool { movies.isEmpty && nextPage == nil }

    func loadFirstPage() async {
        guard nextPage == 1 else { return }
        if !searchText.isEmpty {
            try? await Task.sleep(for: .milliseconds(400))
        }
        guard !Task.isCancelled else { return }
        await loadNextPage()
    }

    func loadMoreIfNeeded(movie: Movie) async {
        guard nextPage != 1, errorMessage == nil,
              movies.suffix(5).contains(where: { $0.id == movie.id }) else { return }
        await loadNextPage()
    }

    func loadNextPage() async {
        guard let page = nextPage, !isLoading else { return }
        let requestGeneration = generation
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        isLoading = true
        errorMessage = nil
        defer {
            if generation == requestGeneration { isLoading = false }
        }
        do {
            let result = try await interactor.load(page: page, query: query)
            guard generation == requestGeneration, !Task.isCancelled else { return }
            movies.append(contentsOf: result.movies)
            nextPage = result.nextPage
        } catch {
            guard generation == requestGeneration, !Task.isCancelled else { return }
            errorMessage = error.localizedDescription
        }
    }

    func select(_ movie: Movie) {
        guard let id = movie.id else { return }
        router.showMovie(id: id)
    }
}
