//
//  EditReplyViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 24/12/2026.
//

import Foundation

@MainActor
class EditReplyViewModel: ObservableObject {

    @Published var state: EditReplyState {
        didSet {
            updateCanUpdateReply()
        }
    }

    @Published private(set) var canUpdateReply: Bool = false

    private let service: CommunityServiceProtocol

    init(
        reply: Reply,
        service: CommunityServiceProtocol = CommunityService()
    ) {
        let trimmedImageUrl = reply.image?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalizedImageUrl = (trimmedImageUrl?.isEmpty == false) ? trimmedImageUrl : nil

        self.state = EditReplyState(
            replyId: reply.id,
            existingImageUrl: normalizedImageUrl,
            content: reply.content
        )
        self.service = service
        updateCanUpdateReply()
    }

    init(
        state: EditReplyState = EditReplyState(),
        service: CommunityServiceProtocol = CommunityService()
    ) {
        self.state = state
        self.service = service
        updateCanUpdateReply()
    }

    private func updateCanUpdateReply() {
        let isValid = !state.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if canUpdateReply != isValid {
            canUpdateReply = isValid
        }
    }

    func updateReply() {
        guard canUpdateReply, !state.convertingImage, !state.showBlockedLoader else { return }

        let updateReplyBody = UpdateReplyBody(
            reply_id: state.replyId,
            content: state.content,
            image: state.base64Image
        )

        state.showBlockedLoader = true

        Task { [weak self] in
            guard let self else { return }

            do {
                let response = try await service.updateReply(updateReplyBody: updateReplyBody)
                state.showBlockedLoader = false

                let trimmedMessage = response.message.trimmingCharacters(in: .whitespacesAndNewlines)
                if response.status {
                    showSuccessMessage(
                        message: trimmedMessage.isEmpty ? "Your reply was successfully updated" : trimmedMessage,
                        actionTitle: "Continue",
                        showCancel: false
                    ) { [weak self] in
                        self?.state.popBackStack = true
                    }
                } else {
                    showErrorMessage(
                        message: trimmedMessage.isEmpty ? "Unable to update your reply. Please try again." : trimmedMessage,
                        actionTitle: "Retry"
                    ) { [weak self] in
                        self?.updateReply()
                    }
                }
            } catch {
                state.showBlockedLoader = false
                showErrorMessage(
                    message: error.localizedDescription,
                    actionTitle: "Retry"
                ) { [weak self] in
                    self?.updateReply()
                }
            }
        }
    }
}
