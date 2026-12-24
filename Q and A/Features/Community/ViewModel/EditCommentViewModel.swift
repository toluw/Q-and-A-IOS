//
//  EditCommentViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 24/12/2026.
//

import Foundation

@MainActor
class EditCommentViewModel: ObservableObject {

    @Published var state: EditCommentState {
        didSet {
            updateCanUpdateComment()
        }
    }

    @Published private(set) var canUpdateComment: Bool = false

    private let service: CommunityServiceProtocol

    init(
        comment: Comment,
        service: CommunityServiceProtocol = CommunityService()
    ) {
        let trimmedImageUrl = comment.image?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedImageUrl = (trimmedImageUrl?.isEmpty == false) ? trimmedImageUrl : nil

        self.state = EditCommentState(
            commentId: comment.id,
            existingImageUrl: normalizedImageUrl,
            content: comment.content
        )
        self.service = service
        updateCanUpdateComment()
    }

    init(
        state: EditCommentState = EditCommentState(),
        service: CommunityServiceProtocol = CommunityService()
    ) {
        self.state = state
        self.service = service
        updateCanUpdateComment()
    }

    private func updateCanUpdateComment() {
        let isValid = !state.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if canUpdateComment != isValid {
            canUpdateComment = isValid
        }
    }

    func updateComment() {
        guard canUpdateComment, !state.convertingImage, !state.showBlockedLoader else { return }

        let updateCommentBody = UpdateCommentBody(
            content: state.content,
            comment_id: state.commentId,
            image: state.base64Image
        )

        state.showBlockedLoader = true

        Task { [weak self] in
            guard let self else { return }

            do {
                let response = try await service.updateComment(updateCommentBody: updateCommentBody)
                state.showBlockedLoader = false

                let trimmedMessage = response.message.trimmingCharacters(in: .whitespacesAndNewlines)
                if response.status {
                    showSuccessMessage(
                        message: trimmedMessage.isEmpty ? "Your comment was successfully updated" : trimmedMessage,
                        actionTitle: "Continue",
                        showCancel: false
                    ) { [weak self] in
                        self?.state.popBackStack = true
                    }
                } else {
                    showErrorMessage(
                        message: trimmedMessage.isEmpty ? "Unable to update your comment. Please try again." : trimmedMessage,
                        actionTitle: "Retry"
                    ) { [weak self] in
                        self?.updateComment()
                    }
                }
            } catch {
                state.showBlockedLoader = false
                showErrorMessage(
                    message: error.localizedDescription,
                    actionTitle: "Retry"
                ) { [weak self] in
                    self?.updateComment()
                }
            }
        }
    }
}
