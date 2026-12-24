//
//  EditCommentScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 24/12/2026.
//

import SwiftUI

struct EditCommentScreen: View {

    let comment: Comment
    @StateObject private var viewModel: EditCommentViewModel
    @ObservedObject var navVm: MainNavViewModel

    init(comment: Comment, navVm: MainNavViewModel) {
        self.comment = comment
        self.navVm = navVm
        _viewModel = StateObject(wrappedValue: EditCommentViewModel(comment: comment))
    }

    var body: some View {
        ZStack {

            VStack {

                ScrollView {
                    VStack(alignment: .leading) {

                        TextInputField(
                            title: "Comment",
                            text: $viewModel.state.content,
                            placeholder: "Enter your comment",
                            isRequired: true,
                            isMultiline: true,
                            minHeight: 126,
                            showsClearButton: true
                        )
                        .padding(.top, 20)

                        Text("Image (Optional)")
                            .font(AppFont.regular(14))
                            .padding(.top, 30)

                        ImageUploadView(
                            image: $viewModel.state.selectedImage,
                            convertingImage: $viewModel.state.convertingImage,
                            imageUrl: viewModel.state.existingImageUrl,
                            buttonTitle: "Upload",
                            onUpload: selectImage
                        )
                        .padding(.top, 8)

                    }
                    .padding(.horizontal, 16)
                }

                Spacer()

                ZStack {

                    if viewModel.canUpdateComment && !viewModel.state.convertingImage {
                        PrimaryButton(buttonText: "Update", action: {
                            viewModel.updateComment()
                        })
                        .frame(maxWidth: .infinity)
                    } else {
                        DisabledButton(buttonText: "Update")
                            .frame(maxWidth: .infinity)
                    }

                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 30)
                .padding(.horizontal, 16)
                .padding(.top, 10)

            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if viewModel.state.showBlockedLoader {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()

                ProgressView()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }

        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Edit Comment").font(AppFont.regular(18))
            }
        }
        .toastBanner(toast: $viewModel.state.toastMessage)
        .onCompatibleChange(of: viewModel.state.popBackStack) { _, present in
            if present {
                navVm.pop()
            }
        }
        .confirmationDialog(
            "Choose Image",
            isPresented: $viewModel.state.showSourcePicker
        ) {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("Camera") {
                    viewModel.state.sourceType = .camera
                    viewModel.state.showImagePicker = true
                }
            }

            Button("Photo Library") {
                viewModel.state.sourceType = .photoLibrary
                viewModel.state.showImagePicker = true
            }
        }
        .sheet(isPresented: $viewModel.state.showImagePicker) {
            ImagePicker(
                sourceType: viewModel.state.sourceType
            ) { image in
                guard let image else {
                    return
                }

                convertToBase64(image)
            }
        }
    }

    private func selectImage() {
        viewModel.state.showSourcePicker = true
    }

    private func convertToBase64(_ image: UIImage) {
        viewModel.state.convertingImage = true

        Task.detached {
            // Compress to 50% quality
            let imageData = image.jpegData(compressionQuality: 0.5)
            let base64 = imageData?.base64EncodedString()

            await MainActor.run {
                viewModel.state.selectedImage = image
                viewModel.state.base64Image = base64
                viewModel.state.convertingImage = false
            }
        }
    }
}

#Preview {
    EditCommentScreen(comment: Comment.preview, navVm: MainNavViewModel())
}
