//
//  ImageUploadView.swift
//  Q and A
//
//  Created by GIGL-PC on 13/12/2026.
//

import SwiftUI
import UIKit

struct ImageUploadView: View {
    @Binding var image: UIImage?
    @Binding var convertingImage: Bool
    let imageUrl: String?
    let buttonTitle: String
    let onUpload: () -> Void

    private let shadeBackground = Color(hex: "#F2F3F5")
    private let buttonBackground = Color(hex: "#E6F1FB")
    private let accentBlue = Color.blue

    init(
        image: Binding<UIImage?>,
        convertingImage: Binding<Bool> = .constant(false),
        imageUrl: String? = nil,
        buttonTitle: String = "Upload",
        onUpload: @escaping () -> Void
    ) {
        self._image = image
        self._convertingImage = convertingImage
        self.imageUrl = imageUrl
        self.buttonTitle = buttonTitle
        self.onUpload = onUpload
    }

    var body: some View {
        ZStack {
            // Fixed-height container that clips the center-cropped image without expanding layout width.
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: 110)
                .background(shadeBackground)
                .overlay {
                    if let selectedImage = image {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if let urlString = imageUrl,
                              !urlString.isEmpty,
                              let url = URL(string: urlString) {
                        AsyncImage(url: url) { phase in
                            if case .success(let remoteImage) = phase {
                                remoteImage
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .contentShape(RoundedRectangle(cornerRadius: 8))
            
            if(convertingImage){
                ProgressView()
                    .frame(width: 32, height: 32)
            }else{
                Button(action: onUpload) {
                    HStack(spacing: 6) {
                        Image(systemName: "icloud.and.arrow.up")
                            .font(.system(size: 13, weight: .medium))

                        Text(buttonTitle)
                            .font(AppFont.regular(12))
                    }
                    .foregroundStyle(accentBlue)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(buttonBackground, in: RoundedRectangle(cornerRadius: 10))
                    .contentShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(buttonTitle)
            }

           
        }
        .frame(maxWidth: .infinity)
    }
}

private struct ImageUploadViewPreview: View {
    @State private var emptyImage: UIImage?
    @State private var sampleImage: UIImage? = Self.makeSampleImage()
    @State private var isConverting = false
    @State private var isConvertingActive = true

    var body: some View {
        VStack(spacing: 20) {
            ImageUploadView(image: $emptyImage, convertingImage: $isConverting, onUpload: {})
            ImageUploadView(image: $sampleImage, convertingImage: $isConverting, onUpload: {})
            ImageUploadView(image: $emptyImage, convertingImage: $isConvertingActive, onUpload: {})
        }
        .padding(16)
        .background(Color.white)
    }

    private static func makeSampleImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 150))
        return renderer.image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 300, height: 150))
        }
    }
}

#Preview {
    ImageUploadViewPreview()
}
