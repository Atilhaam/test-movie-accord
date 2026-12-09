//
//  MovieDetailPresenter.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation
import Combine

@MainActor
final class MovieDetailPresenter: ObservableObject {
    private let interactor: MovieDetailInteractor

    @Published private(set) var movie: Movie?
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoading = false

    enum TrailerState {
        case idle, loading, failed
        case loaded(YouTubeTrailer?)
    }

    @Published private(set) var trailerState = TrailerState.idle
    @Published private(set) var reviews: [MovieReview] = []
    @Published private(set) var lastReviewPage: MovieReviewPage?
    var nextReviewPage: Int? {
        guard let lastReviewPage else { return 1 }
        return lastReviewPage.nextPage
    }
    @Published private(set) var reviewLoadFailed = false
    @Published private(set) var loadingReviews = false
    private var reviewIDs: Set<String> = []

    func loadTrailer() async {
        switch trailerState {
        case .idle, .failed: break
        case .loading, .loaded: return
        }
        trailerState = .loading
        do {
            let trailer = try await interactor.loadTrailer()
            try Task.checkCancellation()
            trailerState = .loaded(trailer)
        } catch {
            trailerState = Task.isCancelled ? .idle : .failed
        }
    }

    func loadReviews(page: Int) async {
        guard page == nextReviewPage, !loadingReviews, !Task.isCancelled else { return }
        loadingReviews = true
        reviewLoadFailed = false
        defer { loadingReviews = false }
        do {
            let result = try await interactor.loadReviews(page: page)
            try Task.checkCancellation()
            reviews.append(contentsOf: result.reviews.filter { reviewIDs.insert($0.id).inserted })
            lastReviewPage = result
        } catch {
            reviewLoadFailed = !Task.isCancelled
        }
    }

    init(interactor: MovieDetailInteractor) {
        self.interactor = interactor
    }

    func loadMovie() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let result = try await interactor.loadMovie()
            try Task.checkCancellation()
            movie = result
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = "Please check your connection and try again."
        }
    }
}
