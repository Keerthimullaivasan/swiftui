import SwiftUI
import UIKit

/// Displays user-uploaded gear photo data or falls back cleanly to the lightweight sport thumbnail asset.
struct GearThumbnailView: View {
    let category: SportCategory
    let imageData: Data?
    var size: CGFloat = 58
    var cornerRadius: CGFloat = 14

    var body: some View {
        Group {
            if let imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(category.thumbnailAssetName)
                    .resizable()
                    .scaledToFill()
            }
        }
        .frame(width: size, height: size)
        .background(AppColors.primaryNavy)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(AppColors.divider.opacity(0.6), lineWidth: 0.5)
        )
    }
}
