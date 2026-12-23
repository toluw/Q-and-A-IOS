//
//  EditPostViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 23/12/2026.
//

import Foundation

@MainActor
class EditPostViewModel: ObservableObject {

    @Published var state: EditPostState {
        didSet {
            updateCanUpdatePost()
        }
    }

    @Published private(set) var canUpdatePost: Bool = false

    private let service: CommunityServiceProtocol

    init(
        post: Post,
        service: CommunityServiceProtocol = CommunityService()
    ) {
        let trimmedExpiry = post.expiry?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedExpiry = (trimmedExpiry?.isEmpty == false) ? trimmedExpiry : nil
        let trimmedImageUrl = post.image?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedImageUrl = (trimmedImageUrl?.isEmpty == false) ? trimmedImageUrl : nil
        let isJobPost = post.parentId == "2"
            || post.category?.parentId == "2"
            || !post.link.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || normalizedExpiry != nil

        self.state = EditPostState(
            postId: post.id,
            existingImageUrl: normalizedImageUrl,
            title: post.title,
            expiry: normalizedExpiry,
            content: post.content,
            link: post.link,
            isJobPost: isJobPost
        )
        self.service = service
        updateCanUpdatePost()
    }

    init(
        state: EditPostState = EditPostState(),
        service: CommunityServiceProtocol = CommunityService()
    ) {
        self.state = state
        self.service = service
        updateCanUpdatePost()
    }

    private func updateCanUpdatePost() {
        let isValid = !state.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if canUpdatePost != isValid {
            canUpdatePost = isValid
        }
    }

    func updateForumPost() {
        guard canUpdatePost, !state.convertingImage, !state.showBlockedLoader else { return }

        let updateForumPostBody = UpdateForumPostBody(
            post_id: state.postId,
            content: state.content,
            image: state.base64Image,
            title: state.title,
            expiry: state.isJobPost ? state.expiry : nil,
            link: state.isJobPost ? state.link : ""
        )

        state.showBlockedLoader = true

        Task { [weak self] in
            guard let self else { return }

            do {
                let response = try await service.updateForumPost(updateForumPostBody: updateForumPostBody)
                state.showBlockedLoader = false

                let trimmedMessage = response.message.trimmingCharacters(in: .whitespacesAndNewlines)
                if response.status {
                    showSuccessMessage(
                        message: trimmedMessage.isEmpty ? "Your post was successfully updated" : trimmedMessage,
                        actionTitle: "Continue",
                        showCancel: false
                    ) { [weak self] in
                        self?.state.popBackStack = true
                    }
                } else {
                    showErrorMessage(
                        message: trimmedMessage.isEmpty ? "Unable to update your post. Please try again." : trimmedMessage,
                        actionTitle: "Retry"
                    ) { [weak self] in
                        self?.updateForumPost()
                    }
                }
            } catch {
                state.showBlockedLoader = false
                showErrorMessage(
                    message: error.localizedDescription,
                    actionTitle: "Retry"
                ) { [weak self] in
                    self?.updateForumPost()
                }
            }
        }
    }
}
