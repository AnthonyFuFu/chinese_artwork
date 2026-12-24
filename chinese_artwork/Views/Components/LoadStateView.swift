//
//  LoadStateView.swift
//  chinese_artwork
//
//  後端資料的載入中與失敗狀態；載入完成後不佔空間。
//

import SwiftUI

struct LoadStateView<Value>: View {
    let remote: Remote<Value>

    var body: some View {
        Group {
            if remote.hasFailed {
                LoadFailedView { remote.load() }
            } else if remote.value == nil {
                LoadingView()
            }
        }
        .onAppear { remote.load() }
    }
}

struct LoadingView: View {
    var body: some View {
        ProgressView("載入中…")
            .frame(maxWidth: .infinity)
            .padding(.vertical, 48)
    }
}

struct LoadFailedView: View {
    @Environment(\.palette) private var palette
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Text("目前無法取得資料，請確認網路後再試一次。")
                .font(.subheadline)
                .foregroundStyle(palette.ink2)
                .multilineTextAlignment(.center)
            Button("重新載入", action: retry)
                .buttonStyle(SealButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}
