//
//  EditPostScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 23/12/2026.
//

import SwiftUI

struct EditPostScreen: View {

    let post: Post
    @StateObject private var viewModel: EditPostViewModel
    @State private var showExpiryDatePicker = false
    @State private var selectedExpiryDate = Date()
    @ObservedObject var navVm: MainNavViewModel

    private static let expiryDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        return formatter
    }()

    init(post: Post, navVm: MainNavViewModel) {
        self.post = post
        self.navVm = navVm
        _viewModel = StateObject(wrappedValue: EditPostViewModel(post: post))
    }

    var body: some View {
        ZStack {

            VStack {

                ScrollView {
                    VStack(alignment: .leading) {

                        TextInputField(
                            title: "Title (Optional)",
                            text: $viewModel.state.title,
                            placeholder: "Enter post title",
                            isRequired: false,
                            isMultiline: false,
                            minHeight: nil,
                            showsClearButton: false
                        )
                        .padding(.top, 20)

                        TextInputField(
                            title: "Post",
                            text: $viewModel.state.content,
                            placeholder: "Enter your post",
                            isRequired: true,
                            isMultiline: true,
                            minHeight: 126,
                            showsClearButton: true
                        )
                        .padding(.top, 30)

                        if viewModel.state.isJobPost {
                            // If it's a Job post, allow editing expiry and application link
                            VStack {

                                TextInputField(
                                    title: "Application Link (Optional)",
                                    text: $viewModel.state.link,
                                    placeholder: "Enter URL",
                                    isRequired: false,
                                    isMultiline: false,
                                    minHeight: nil,
                                    showsClearButton: false
                                )
                                .padding(.top, 30)

                                SelectionInputField(
                                    title: "Expiry Date(Optional)",
                                    value: viewModel.state.expiry,
                                    placeholder: "Select",
                                    isRequired: false,
                                    action: {
                                        selectExpiryDate()
                                    }
                                )
                                .padding(.top, 30)

                            }
                            .frame(maxWidth: .infinity)
                        }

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

                    if viewModel.canUpdatePost && !viewModel.state.convertingImage {
                        PrimaryButton(buttonText: "Update", action: {
                            viewModel.updateForumPost()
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
        .sheet(isPresented: $showExpiryDatePicker) {
            expiryDatePickerSheet
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Edit Post").font(AppFont.regular(18))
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

    private func selectExpiryDate() {
        if let existingExpiry = viewModel.state.expiry {
            if let parsedDate = Self.expiryDateFormatter.date(from: existingExpiry) {
                selectedExpiryDate = parsedDate
            } else if existingExpiry.count >= 10,
                      let parsedDate = Self.expiryDateFormatter.date(from: String(existingExpiry.prefix(10))) {
                selectedExpiryDate = parsedDate
            } else {
                selectedExpiryDate = Date()
            }
        } else {
            selectedExpiryDate = Date()
        }
        showExpiryDatePicker = true
    }

    private var expiryDatePickerSheet: some View {
        VStack(spacing: 12) {
            ZStack {
                Text("Select Expiry Date")
                    .font(AppFont.medium(16))
                    .foregroundStyle(Color.black)

                HStack {
                    Button("Cancel") {
                        showExpiryDatePicker = false
                    }
                    .font(AppFont.regular(15))
                    .foregroundStyle(Color.gray)

                    Spacer()

                    Button("Done") {
                        viewModel.state.expiry = Self.expiryDateFormatter.string(from: selectedExpiryDate)
                        showExpiryDatePicker = false
                    }
                    .font(AppFont.medium(15))
                    .foregroundStyle(Color.black)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            ScrollView {
                DatePicker(
                    "Expiry Date",
                    selection: $selectedExpiryDate,
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .labelsHidden()
                .padding(.horizontal, 12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .compatiblePresentationDetents([.height(450), .large])
        .compatiblePresentationDragIndicator(.visible)
        .compatiblePresentationCornerRadius(24)
    }
}

#Preview {
    EditPostScreen(post: Post.preview, navVm: MainNavViewModel())
}
