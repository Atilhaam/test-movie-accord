//
//  GenreListView.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import SwiftUI

struct GenreListView: View {
    @StateObject var presenter: GenreListPresenter

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            switch presenter.state {
            case .idle, .loading:
                ProgressView("Loading genres…")
            case .failed:
                ContentUnavailableView {
                    Label("Couldn’t load genres", systemImage: "film")
                } actions: {
                    Button("Try again") { Task { await presenter.load() } }
                }
            case .loaded(let genres) where genres.isEmpty:
                ContentUnavailableView("No genres available", systemImage: "film")
            case .loaded(let genres):
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(genres) { genre in
                            Button {
                                presenter.select(genre)
                            } label: {
                                GenreTile(genre: genre)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(16)
                }
            }
        }
        .movieBrowseStyle()
        .navigationTitle("Genres")
        .task { await presenter.load() }
    }

    private var columns: [GridItem] {
        if typeSize.isAccessibilitySize { return [GridItem(.flexible())] }
        return [GridItem(.adaptive(minimum: 140, maximum: 280), spacing: 12)]
    }
}

private struct GenreTile: View {
    let genre: MovieGenre

    // TMDB genre IDs stay consistent across translated genre names.
    private var artwork: (symbol: String, tint: Color) {
        switch genre.id {
        case 28: ("bolt.fill", .orange)
        case 12: ("mountain.2.fill", .mint)
        case 16: ("paintpalette.fill", .pink)
        case 35: ("theatermasks.fill", .yellow)
        case 80: ("touchid", .cyan)
        case 99: ("video.fill", .teal)
        case 18: ("theatermask.and.paintbrush.fill", .purple)
        case 10751: ("house.fill", .green)
        case 14: ("wand.and.stars", .indigo)
        case 36: ("building.columns.fill", .orange)
        case 27: ("moon.fill", .purple)
        case 10402: ("music.note", .pink)
        case 9648: ("magnifyingglass", .teal)
        case 10749: ("heart.fill", .pink)
        case 878: ("sparkles", .cyan)
        case 10770: ("tv.fill", .blue)
        case 53: ("waveform.path.ecg", .red)
        case 10752: ("shield.fill", .green)
        case 37: ("sun.horizon.fill", .orange)
        default: ("film", MovieBrowseStyle.gold)
        }
    }

    var body: some View {
        let art = artwork
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        VStack(alignment: .leading, spacing: 22) {
            Image(systemName: art.symbol)
                .font(.title2)
                .foregroundStyle(art.tint)
                .accessibilityHidden(true)
            HStack(alignment: .firstTextBaseline) {
                Text(genre.name)
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.caption2.bold())
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background {
            LinearGradient(colors: [art.tint.opacity(0.16), .clear],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .background(MovieBrowseStyle.surface)
        }
        .overlay {
            shape.strokeBorder(art.tint.opacity(0.28))
        }
        .clipShape(shape)
        .contentShape(shape)
    }
}
