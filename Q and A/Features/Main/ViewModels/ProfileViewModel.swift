//
//  ProfileViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 23/12/2026.
//

import Foundation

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

    @Published var showBlockedLoader = false
    @Published var responseMessage: ToastData? = nil
    @Published var activeOptionSheet: ProfileOptionTarget? = nil

    private let service: CommunityServiceProtocol
    private var hasLoadedPostsOnce = false
    private var hasLoadedCommentsOnce = false
    private var hasLoadedRepliesOnce = false

    init(service: CommunityServiceProtocol = CommunityService()) {
        self.service = service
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

    // MARK: - Posts (v2/get_default_post.php?mine=1)

    func loadInitialPosts(buyerEmail: String) async {
        guard !hasLoadedPostsOnce, !postState.isLoading else { return }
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
        guard !postState.isLoading, !postState.isLoadingMore else { return }
        guard postState.hasMorePages else { return }
        await fetchPosts(buyerEmail: buyerEmail, page: postState.currentPage + 1)
    }

    private func fetchPosts(buyerEmail: String, page: Int) async {
        let isLoadMore = page > 1

        if isLoadMore {
            postState.isLoadingMore = true
            postState.loadMoreErrorMessage = nil
        } else {
            postState.isLoading = true
            postState.errorMessage = nil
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
                hasLoadedPostsOnce = true
                postState.hasLoadedPosts = true
            }

            postState.isLoading = false
            postState.isLoadingMore = false
        } catch {
            if isLoadMore {
                postState.isLoadingMore = false
                postState.loadMoreErrorMessage = error.localizedDescription
            } else {
                postState.isLoading = false
                postState.errorMessage = error.localizedDescription
            }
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
        guard !hasLoadedCommentsOnce, !commentState.isLoading else { return }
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
        guard !commentState.isLoading, !commentState.isLoadingMore else { return }
        guard commentState.hasMorePages else { return }
        await fetchComments(buyerEmail: buyerEmail, page: commentState.currentPage + 1)
    }

    private func fetchComments(buyerEmail: String, page: Int) async {
        let isLoadMore = page > 1

        if isLoadMore {
            commentState.isLoadingMore = true
            commentState.loadMoreErrorMessage = nil
        } else {
            commentState.isLoading = true
            commentState.errorMessage = nil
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
                hasLoadedCommentsOnce = true
            }

            commentState.isLoading = false
            commentState.isLoadingMore = false
        } catch {
            if isLoadMore {
                commentState.isLoadingMore = false
                commentState.loadMoreErrorMessage = error.localizedDescription
            } else {
                commentState.isLoading = false
                commentState.errorMessage = error.localizedDescription
            }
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
        guard !hasLoadedRepliesOnce, !replyState.isLoading else { return }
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
        guard !replyState.isLoading, !replyState.isLoadingMore else { return }
        guard replyState.hasMorePages else { return }
        await fetchReplies(buyerEmail: buyerEmail, page: replyState.currentPage + 1)
    }

    private func fetchReplies(buyerEmail: String, page: Int) async {
        let isLoadMore = page > 1

        if isLoadMore {
            replyState.isLoadingMore = true
            replyState.loadMoreErrorMessage = nil
        } else {
            replyState.isLoading = true
            replyState.errorMessage = nil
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
                hasLoadedRepliesOnce = true
            }

            replyState.isLoading = false
            replyState.isLoadingMore = false
        } catch {
            if isLoadMore {
                replyState.isLoadingMore = false
                replyState.loadMoreErrorMessage = error.localizedDescription
            } else {
                replyState.isLoading = false
                replyState.errorMessage = error.localizedDescription
            }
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
}
