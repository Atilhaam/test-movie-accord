//
//  GenreListPresenter.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Combine

@MainActor
final class GenreListPresenter: ObservableObject {
    enum State {
        case idle, loading
        case loaded([MovieGenre])
        case failed
    }

    @Published private(set) var state = State.idle
    private let interactor: GenreListInteractor
    private let router: GenreListRouting

    init(interactor: GenreListInteractor, router: GenreListRouting) {
        self.interactor = interactor
        self.router = router
    }

    func load() async {
        switch state {
        case .idle, .failed: break
        case .loading, .loaded: return
        }
        state = .loading
        do {
            let genres = try await interactor.load()
            try Task.checkCancellation()
            state = .loaded(genres)
        } catch {
            state = Task.isCancelled ? .idle : .failed
        }
    }

    func select(_ genre: MovieGenre) {
        router.showGenre(genre)
    }
}
