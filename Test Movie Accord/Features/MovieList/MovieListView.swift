//
//  MovieListView.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation
import SwiftUI

struct MovieListView: View {
    @StateObject private var presenter: MovieListPresenter
    
    @Environment(\.dynamicTypeSize) private var typeSize

    init(presenter: MovieListPresenter) {
        _presenter = StateObject(wrappedValue: presenter)
    }
    
    var body: some View {
        Group {
            if let genre = presenter.genre {
                grid.navigationTitle(genre.name)
            } else {
                grid.navigationTitle("Popular Movies")
                    .searchable(text: $presenter.searchText, prompt: "Search Movies")
            }
        }
        .movieBrowseStyle()
        .task(id: presenter.searchText) {
            await presenter.loadFirstPage()
        }
    }

    private var grid: some View {
        Group {
            if presenter.isLoading && presenter.movies.isEmpty {
                ProgressView("Loading movies…")
            } else if let message = presenter.errorMessage, presenter.movies.isEmpty {
                ContentUnavailableView {
                    Label("Couldn't load movies", systemImage: "film")
                } description: {
                    Text(message)
                } actions: {
                    Button("Try again") { Task { await presenter.loadFirstPage() } }
                }
            } else if presenter.isEmptyResult {
                ContentUnavailableView("No movies found", systemImage: "film")
            } else {
                ScrollView {
                    VStack(spacing: 22) {
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                            ForEach(presenter.movies) { movie in
                                Button {
                                    presenter.select(movie)
                                } label: {
                                    MovieCardView(movie: movie)
                                }
                                .buttonStyle(.plain)
                                .onAppear {
                                    Task { await presenter.loadMoreIfNeeded(movie: movie) }
                                }
                            }
                        }
                        if presenter.errorMessage != nil {
                            Button("Retry loading more") { Task { await presenter.loadNextPage() } }
                                .buttonStyle(.bordered)
                        } else if presenter.isLoading {
                            ProgressView("Loading more movies…")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
            }
        }
    }
    private var columns: [GridItem] {
        if typeSize.isAccessibilitySize { return [GridItem(.flexible())] }
        return [GridItem(.adaptive(minimum: 142, maximum: 240), spacing: 14, alignment: .top)]
    }
}

struct MovieCardView: View {
    let movie: Movie

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            poster
                .accessibilityHidden(true)
            Text(movie.title ?? movie.originalTitle ?? "Untitled movie")
                .font(.system(.headline, design: .serif, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 7) {
                if let date = movie.releaseDate, !date.isEmpty {
                    Text(String(date.prefix(4)))
                }
                if let score = movie.voteAverage, (movie.voteCount ?? 0) > 0 {
                    Label {
                        Text(score, format: .number.precision(.fractionLength(1)))
                            .monospacedDigit()
                    } icon: {
                        Image(systemName: "star.fill").foregroundStyle(MovieBrowseStyle.gold)
                    }
                    .accessibilityLabel("Rating \(score, specifier: "%.1f") out of ten")
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var poster: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        let url = movie.posterPath.flatMap { path in
            path.isEmpty ? nil : URL(string: "https://image.tmdb.org/t/p/w500\(path)")
        }
        return Rectangle()
            .fill(MovieBrowseStyle.surface.gradient)
            .aspectRatio(2.0 / 3.0, contentMode: .fit)
            .overlay {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        Image(systemName: "film")
                            .font(.largeTitle.weight(.light))
                            .foregroundStyle(MovieBrowseStyle.gold.opacity(0.6))
                    }
                }
            }
            .clipShape(shape)
            .overlay { shape.strokeBorder(.white.opacity(0.1)) }
    }
}
