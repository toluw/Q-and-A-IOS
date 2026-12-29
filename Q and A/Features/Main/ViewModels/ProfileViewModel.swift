//
//  ProfileViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 23/12/2026.
//

import Foundation
import UIKit

enum ProfileTab: Int, CaseIterable, Identifiable {
    case posts
    case comments
    case replies

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .posts:
            return "Posts"
        case .comments:
            return "Comments"
        case .replies:
            return "Replies"
        }
    }
}

enum ProfileOptionTarget {
    case post(ForumPost)
    case comment(Comment)
    case reply(Reply)

    var authorEmail: String {
        switch self {
        case .post(let forumPost):
            return forumPost.post.user.email
        case .comment(let comment):
            return comment.user.email
        case .reply(let reply):
            return reply.user.email
        }
    }
}

@MainActor
final class ProfileViewModel: ObservableObject {

    @Published var postState = ForumPostState()
    @Published var commentState = CommentState()
    @Published var replyState = ReplyState()

    @Published var isRefreshing = false
    @Published var showBlockedLoader = false
    @Published var responseMessage: ToastData? = nil
    @Published var activeOptionSheet: ProfileOptionTarget? = nil

    @Published var profileImageUrl: String? = UserSettings.profileImage
    @Published var phoneNumber: String = UserSettings.phoneNumber ?? ""
    @Published var updatedProfileImage: UIImage? = nil
    @Published var showImageSourcePicker = false
    @Published var showImagePicker = false
    @Published var imagePickerSourceType: UIImagePickerController.SourceType = .photoLibrary
    @Published var pendingProfileImage: UIImage? = nil
    @Published var pendingProfileImageBase64: String? = nil
    @Published var isConvertingImage = false

    var isShowingSaveImageState: Bool {
        pendingProfileImage != nil
    }

    var canSaveProfileImage: Bool {
        pendingProfileImage != nil && pendingProfileImageBase64 != nil && !isConvertingImage && !showBlockedLoader
    }

    private let service: CommunityServiceProtocol
    private let mainService: MainServiceProtocol
    private var hasLoadedPostsOnce = false
    private var hasLoadedCommentsOnce = false
    private var hasLoadedRepliesOnce = false
    private var activeRefreshTask: Task<Void, Never>?
    private var imageConversionTask: Task<Void, Never>?

    init(
        service: CommunityServiceProtocol = CommunityService(),
        mainService: MainServiceProtocol = MainService()
    ) {
        self.service = service
        self.mainService = mainService
    }

    // MARK: - Tab Coordination

    func loadInitial(for tab: ProfileTab, buyerEmail: String) async {
        switch tab {
        case .posts:
            await loadInitialPosts(buyerEmail: buyerEmail)
        case .comments:
            await loadInitialComments(buyerEmail: buyerEmail)
        case .replies:
            await loadInitialReplies(buyerEmail: buyerEmail)
        }
    }

    func refresh(for tab: ProfileTab, buyerEmail: String) async {
        switch tab {
        case .posts:
            await refreshPosts(buyerEmail: buyerEmail)
        case .comments:
            await refreshComments(buyerEmail: buyerEmail)
        case .replies:
            await refreshReplies(buyerEmail: buyerEmail)
        }
    }

    /// Pull-to-refresh handler that refreshes Posts, Comments, and Replies concurrently.
    func refreshAll(buyerEmail: String, activeTab: ProfileTab? = nil) async {
        if let existingTask = activeRefreshTask {
            await existingTask.value
            return
        }

        let task = Task { [weak self] in
            guard let self else { return }
            self.isRefreshing = true
            defer {
                self.isRefreshing = false
                self.activeRefreshTask = nil
            }

            async let postsError = self.fetchPosts(buyerEmail: buyerEmail, page: 1, isRefresh: true)
            async let commentsError = self.fetchComments(buyerEmail: buyerEmail, page: 1, isRefresh: true)
            async let repliesError = self.fetchReplies(buyerEmail: buyerEmail, page: 1, isRefresh: true)
            async let userRefresh: Void = self.fetchUserDetails(email: buyerEmail)

            let (postErr, commentErr, replyErr, _) = await (postsError, commentsError, repliesError, userRefresh)

            if let activeTab {
                let activeError: String?
                let activeHasItems: Bool

                switch activeTab {
                case .posts:
                    activeError = postErr
                    activeHasItems = !self.postState.items.isEmpty
                case .comments:
                    activeError = commentErr
                    activeHasItems = !self.commentState.items.isEmpty
                case .replies:
                    activeError = replyErr
                    activeHasItems = !self.replyState.items.isEmpty
                }

                if let activeError, activeHasItems {
                    self.responseMessage = ToastData(message: activeError, type: .error)
                }
            }
        }

        activeRefreshTask = task
        await task.value
    }

    // MARK: - Posts (v2/get_default_post.php?mine=1)

    func loadInitialPosts(buyerEmail: String) async {
        guard !hasLoadedPostsOnce, !postState.isLoading, !isRefreshing else { return }
        await fetchPosts(buyerEmail: buyerEmail, page: 1)
    }

    func refreshPosts(buyerEmail: String) async {
        await fetchPosts(buyerEmail: buyerEmail, page: 1)
    }

    func loadMorePostsIfNeeded(buyerEmail: String, currentItem: ForumPost) async {
        guard let last = postState.items.last, last.post.id == currentItem.post.id else { return }
        await loadMorePosts(buyerEmail: buyerEmail)
    }

    func loadMorePosts(buyerEmail: String) async {
        guard !postState.isLoading, !postState.isLoadingMore, !isRefreshing else { return }
        guard postState.hasMorePages else { return }
        await fetchPosts(buyerEmail: buyerEmail, page: postState.currentPage + 1)
    }

    @discardableResult
    private func fetchPosts(buyerEmail: String, page: Int, isRefresh: Bool = false) async -> String? {
        let isLoadMore = page > 1

        if isLoadMore {
            postState.isLoadingMore = true
            postState.loadMoreErrorMessage = nil
        } else {
            postState.isLoading = true
            if !isRefresh || postState.items.isEmpty {
                postState.errorMessage = nil
            }
            postState.loadMoreErrorMessage = nil
        }

        do {
            let response = try await service.getDefaultPost(
                buyerEmail: buyerEmail,
                page: String(page),
                mine: "1"
            )

            postState.currentPage = response.data.page
            postState.totalPages = response.data.totalPages

            if isLoadMore {
                postState.items.append(contentsOf: response.data.items)
            } else {
                postState.items = response.data.items
                postState.errorMessage = nil
                hasLoadedPostsOnce = true
                postState.hasLoadedPosts = true
            }

            postState.isLoading = false
            postState.isLoadingMore = false
            return nil
        } catch {
            if isLoadMore {
                postState.isLoadingMore = false
                postState.loadMoreErrorMessage = error.localizedDescription
            } else {
                postState.isLoading = false
                if !isRefresh || postState.items.isEmpty {
                    postState.errorMessage = error.localizedDescription
                }
            }
            return error.localizedDescription
        }
    }

    func likePost(postBody: PostBody) {
        Task {
            do {
                _ = try await service.likePost(postBody: postBody)
            } catch {
            }
        }
    }

    func deletePost(deletePostBody: DeletePostBody, buyerEmail: String) {
        showBlockedLoader = true

        Task {
            do {
                _ = try await service.deletePost(deletePostBody: deletePostBody)
                showBlockedLoader = false
                responseMessage = ToastData(message: "Post Deleted Successfully", type: .success)
                await refreshPosts(buyerEmail: buyerEmail)
            } catch {
                showBlockedLoader = false
                showErrorMessage(message: error.localizedDescription, actionTitle: "Retry") {
                    self.deletePost(deletePostBody: deletePostBody, buyerEmail: buyerEmail)
                }
            }
        }
    }

    // MARK: - Comments (v2/get_all_comment.php?mine=1)

    func loadInitialComments(buyerEmail: String) async {
        guard !hasLoadedCommentsOnce, !commentState.isLoading, !isRefreshing else { return }
        await fetchComments(buyerEmail: buyerEmail, page: 1)
    }

    func refreshComments(buyerEmail: String) async {
        await fetchComments(buyerEmail: buyerEmail, page: 1)
    }

    func loadMoreCommentsIfNeeded(buyerEmail: String, currentItem: Comment) async {
        guard let last = commentState.items.last, last.id == currentItem.id else { return }
        await loadMoreComments(buyerEmail: buyerEmail)
    }

    func loadMoreComments(buyerEmail: String) async {
        guard !commentState.isLoading, !commentState.isLoadingMore, !isRefreshing else { return }
        guard commentState.hasMorePages else { return }
        await fetchComments(buyerEmail: buyerEmail, page: commentState.currentPage + 1)
    }

    @discardableResult
    private func fetchComments(buyerEmail: String, page: Int, isRefresh: Bool = false) async -> String? {
        let isLoadMore = page > 1

        if isLoadMore {
            commentState.isLoadingMore = true
            commentState.loadMoreErrorMessage = nil
        } else {
            commentState.isLoading = true
            if !isRefresh || commentState.items.isEmpty {
                commentState.errorMessage = nil
            }
            commentState.loadMoreErrorMessage = nil
        }

        do {
            let response = try await service.getAllComment(
                buyerEmail: buyerEmail,
                page: String(page),
                mine: "1"
            )

            commentState.currentPage = response.data.page
            commentState.totalPages = response.data.total_pages

            if isLoadMore {
                commentState.items.append(contentsOf: response.data.items)
            } else {
                commentState.items = response.data.items
                commentState.errorMessage = nil
                hasLoadedCommentsOnce = true
            }

            commentState.isLoading = false
            commentState.isLoadingMore = false
            return nil
        } catch {
            if isLoadMore {
                commentState.isLoadingMore = false
                commentState.loadMoreErrorMessage = error.localizedDescription
            } else {
                commentState.isLoading = false
                if !isRefresh || commentState.items.isEmpty {
                    commentState.errorMessage = error.localizedDescription
                }
            }
            return error.localizedDescription
        }
    }

    func likeComment(likeCommentBody: LikeCommentBody) {
        Task {
            do {
                _ = try await service.likeComment(likeCommentBody: likeCommentBody)
            } catch {
            }
        }
    }

    func deleteComment(deleteCommentBody: DeleteCommentBody, buyerEmail: String) {
        showBlockedLoader = true

        Task {
            do {
                _ = try await service.deleteComment(deleteCommentBody: deleteCommentBody)
                showBlockedLoader = false
                responseMessage = ToastData(message: "Comment Deleted Successfully", type: .success)
                await refreshComments(buyerEmail: buyerEmail)
            } catch {
                showBlockedLoader = false
                showErrorMessage(message: error.localizedDescription, actionTitle: "Retry") {
                    self.deleteComment(deleteCommentBody: deleteCommentBody, buyerEmail: buyerEmail)
                }
            }
        }
    }

    // MARK: - Replies (v2/get_all_reply.php?mine=1)

    func loadInitialReplies(buyerEmail: String) async {
        guard !hasLoadedRepliesOnce, !replyState.isLoading, !isRefreshing else { return }
        await fetchReplies(buyerEmail: buyerEmail, page: 1)
    }

    func refreshReplies(buyerEmail: String) async {
        await fetchReplies(buyerEmail: buyerEmail, page: 1)
    }

    func loadMoreRepliesIfNeeded(buyerEmail: String, currentItem: Reply) async {
        guard let last = replyState.items.last, last.id == currentItem.id else { return }
        await loadMoreReplies(buyerEmail: buyerEmail)
    }

    func loadMoreReplies(buyerEmail: String) async {
        guard !replyState.isLoading, !replyState.isLoadingMore, !isRefreshing else { return }
        guard replyState.hasMorePages else { return }
        await fetchReplies(buyerEmail: buyerEmail, page: replyState.currentPage + 1)
    }

    @discardableResult
    private func fetchReplies(buyerEmail: String, page: Int, isRefresh: Bool = false) async -> String? {
        let isLoadMore = page > 1

        if isLoadMore {
            replyState.isLoadingMore = true
            replyState.loadMoreErrorMessage = nil
        } else {
            replyState.isLoading = true
            if !isRefresh || replyState.items.isEmpty {
                replyState.errorMessage = nil
            }
            replyState.loadMoreErrorMessage = nil
        }

        do {
            let response = try await service.getAllReply(
                buyerEmail: buyerEmail,
                page: String(page),
                mine: "1"
            )

            replyState.currentPage = response.data.page
            replyState.totalPages = response.data.total_pages

            if isLoadMore {
                replyState.items.append(contentsOf: response.data.items)
            } else {
                replyState.items = response.data.items
                replyState.errorMessage = nil
                hasLoadedRepliesOnce = true
            }

            replyState.isLoading = false
            replyState.isLoadingMore = false
            return nil
        } catch {
            if isLoadMore {
                replyState.isLoadingMore = false
                replyState.loadMoreErrorMessage = error.localizedDescription
            } else {
                replyState.isLoading = false
                if !isRefresh || replyState.items.isEmpty {
                    replyState.errorMessage = error.localizedDescription
                }
            }
            return error.localizedDescription
        }
    }

    func likeReply(likeReplyBody: LikeReplyBody) {
        Task {
            do {
                _ = try await service.likeReply(likeReplyBody: likeReplyBody)
            } catch {
            }
        }
    }

    func deleteReply(deleteReplyBody: DeleteReplyBody, buyerEmail: String) {
        showBlockedLoader = true

        Task {
            do {
                _ = try await service.deleteReply(deleteReplyBody: deleteReplyBody)
                showBlockedLoader = false
                responseMessage = ToastData(message: "Reply Deleted Successfully", type: .success)
                await refreshReplies(buyerEmail: buyerEmail)
            } catch {
                showBlockedLoader = false
                showErrorMessage(message: error.localizedDescription, actionTitle: "Retry") {
                    self.deleteReply(deleteReplyBody: deleteReplyBody, buyerEmail: buyerEmail)
                }
            }
        }
    }

    // MARK: - User Details (v2/get_user.php)

    func fetchUserDetails(email: String) async {
        phoneNumber = UserSettings.phoneNumber ?? ""

        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedEmail.isEmpty else { return }

        do {
            let response = try await mainService.getUser(email: trimmedEmail)
            guard response.status, let user = response.data else { return }

            let updatedPhone = user.phone.trimmingCharacters(in: .whitespacesAndNewlines)
            UserSettings.phoneNumber = updatedPhone
            phoneNumber = updatedPhone

            let updatedImage = user.image.trimmingCharacters(in: .whitespacesAndNewlines)
            if !updatedImage.isEmpty {
                UserSettings.profileImage = updatedImage
                if updatedProfileImage == nil {
                    profileImageUrl = updatedImage
                }
            }
        } catch {
            // Keep cached UserSettings values if background refresh fails.
        }
    }

    // MARK: - Profile Image Update

    func selectImageSource() {
        showImageSourcePicker = true
    }

    func chooseImageSource(_ sourceType: UIImagePickerController.SourceType) {
        imagePickerSourceType = sourceType
        showImagePicker = true
    }

    func handleSelectedImage(_ image: UIImage) {
        imageConversionTask?.cancel()
        pendingProfileImage = image
        pendingProfileImageBase64 = nil
        isConvertingImage = true

        imageConversionTask = Task { [weak self] in
            // Compress to 50% quality, matching CreatePostScreen image handling.
            let base64 = await Task.detached(priority: .userInitiated) {
                image.jpegData(compressionQuality: 0.5)?.base64EncodedString()
            }.value

            guard !Task.isCancelled else { return }
            guard let self, self.pendingProfileImage === image else { return }

            self.pendingProfileImageBase64 = base64
            self.isConvertingImage = false

            if base64 == nil {
                self.responseMessage = ToastData(
                    message: "Unable to process selected image. Please try another photo.",
                    type: .error
                )
            }
        }
    }

    func cancelImageUpdate() {
        imageConversionTask?.cancel()
        imageConversionTask = nil
        pendingProfileImage = nil
        pendingProfileImageBase64 = nil
        isConvertingImage = false
    }

    func saveProfileImage(email: String) {
        guard !showBlockedLoader,
              !isConvertingImage,
              let selectedImage = pendingProfileImage,
              let base64Image = pendingProfileImageBase64 else {
            return
        }

        let updateImageBody = UpdateImageBody(image: base64Image, email: email)
        showBlockedLoader = true

        Task { [weak self] in
            guard let self else { return }

            do {
                let response = try await mainService.updateImage(updateImageBody: updateImageBody)
                showBlockedLoader = false

                let trimmedMessage = response.message.trimmingCharacters(in: .whitespacesAndNewlines)

                guard response.status else {
                    showErrorMessage(
                        message: trimmedMessage.isEmpty ? "Unable to update profile image. Please try again." : trimmedMessage,
                        actionTitle: "Retry"
                    ) { [weak self] in
                        self?.saveProfileImage(email: email)
                    }
                    return
                }

                let uploadedImageUrl = response.data?.image.trimmingCharacters(in: .whitespacesAndNewlines)
                if let uploadedImageUrl, !uploadedImageUrl.isEmpty {
                    UserSettings.profileImage = uploadedImageUrl
                    profileImageUrl = uploadedImageUrl
                    if let url = URL(string: uploadedImageUrl) {
                        URLCache.shared.removeCachedResponse(for: URLRequest(url: url))
                    }
                }

                updatedProfileImage = selectedImage
                cancelImageUpdate()
                responseMessage = ToastData(
                    message: trimmedMessage.isEmpty ? "Profile image updated successfully" : trimmedMessage,
                    type: .success
                )
            } catch {
                showBlockedLoader = false
                showErrorMessage(message: error.localizedDescription, actionTitle: "Retry") { [weak self] in
                    self?.saveProfileImage(email: email)
                }
            }
        }
    }
}
