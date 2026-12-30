//
//  ProfileScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 23/12/2026.
//

import SwiftUI

struct ProfileScreen: View {

    @ObservedObject var navVm: MainNavViewModel
    @StateObject private var viewModel = ProfileViewModel()
    @State private var selectedTab: ProfileTab = .posts
    @Namespace private var tabAnimation

    private var buyerEmail: String {
        UserSettings.email ?? ""
    }

    private var displayName: String {
        UserSettings.name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private var displayEmail: String {
        UserSettings.email?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    private var displayPhone: String {
        viewModel.phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var profileImageUrl: String? {
        let trimmed = viewModel.profileImageUrl?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed?.isEmpty == false) ? trimmed : nil
    }

    var body: some View {
        ZStack {
            if let pendingImage = viewModel.pendingProfileImage {
                saveProfileImageView(image: pendingImage)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                        profileHeader

                        Section {
                            tabContent
                        } header: {
                            profileTabBar
                        }
                    }
                    .padding(.bottom, 24)
                }
                .refreshable {
                    let currentTab = selectedTab
                    let email = buyerEmail
                    await Task { @MainActor in
                        await viewModel.refreshAll(buyerEmail: email, activeTab: currentTab)
                    }.value
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            if viewModel.showBlockedLoader {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()

                ProgressView()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }

            if let target = viewModel.activeOptionSheet {
                optionSheetOverlay(for: target)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("post_bg").ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .modifier(ProfileNavigationBarModifier(isHidden: viewModel.isShowingSaveImageState))
        .toolbar {
            ToolbarItem(placement: .principal) {
                if !viewModel.isShowingSaveImageState {
                    Text("Edit Profile")
                        .font(AppFont.semi_bold(18))
                        .foregroundColor(.black)
                }
            }
        }
        .onAppear {
            Task {
                await viewModel.fetchUserDetails(email: buyerEmail)
            }
        }
        .task {
            await viewModel.loadInitial(for: selectedTab, buyerEmail: buyerEmail)
        }
        .onCompatibleChange(of: selectedTab) { _, newTab in
            Task {
                await viewModel.loadInitial(for: newTab, buyerEmail: buyerEmail)
            }
        }
        .confirmationDialog(
            "Choose Image",
            isPresented: $viewModel.showImageSourcePicker
        ) {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button("Camera") {
                    viewModel.chooseImageSource(.camera)
                }
            }

            Button("Photo Library") {
                viewModel.chooseImageSource(.photoLibrary)
            }
        }
        .sheet(isPresented: $viewModel.showImagePicker) {
            ImagePicker(
                sourceType: viewModel.imagePickerSourceType
            ) { image in
                guard let image else {
                    return
                }

                viewModel.handleSelectedImage(image)
            }
        }
        .toastBanner(toast: $viewModel.responseMessage)
    }

    // MARK: - Save Profile Image State

    private func saveProfileImageView(image: UIImage) -> some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: viewModel.cancelImageUpdate) {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.black)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close")

                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)

            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 220, height: 220)
                    .clipped()

                if viewModel.isConvertingImage {
                    Color.black.opacity(0.25)
                        .frame(width: 220, height: 220)

                    ProgressView()
                        .tint(.white)
                }
            }
            .padding(.top, 56)

            Group {
                if viewModel.canSaveProfileImage {
                    Button(action: {
                        viewModel.saveProfileImage(email: buyerEmail)
                    }) {
                        Text("Save")
                            .font(AppFont.medium(16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.black)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                } else {
                    Text("Save")
                        .font(AppFont.medium(16))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color("disabled"))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 56)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Collapsible Profile Header

    private var profileHeader: some View {
        VStack(spacing: 0) {
            Button(action: onUpdateProfileImageClicked) {
                ZStack {
                    profileAvatarImage

                    Circle()
                        .fill(Color.black.opacity(0.25))
                        .frame(width: 118, height: 118)

                    addPhotoOverlayIcon
                }
                .frame(width: 118, height: 118)
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Change profile photo")
            .padding(.top, 24)

            Text(displayName)
                .font(AppFont.semi_bold(18))
                .foregroundColor(Color(hex: "#1A1A18"))
                .multilineTextAlignment(.center)
                .padding(.top, 16)
                .padding(.horizontal, 16)

            Text(displayEmail)
                .font(AppFont.regular(15))
                .foregroundColor(Color(hex: "#788092"))
                .multilineTextAlignment(.center)
                .padding(.top, 4)
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Phone")
                        .font(AppFont.semi_bold(16))
                        .foregroundColor(.black)

                    Spacer()

                    Button(action: onEditPhoneClicked) {
                        Text("Edit")
                            .font(AppFont.semi_bold(16))
                            .foregroundColor(Color(hex: "#00A3E0"))
                    }
                    .buttonStyle(.plain)
                }

                Text(displayPhone)
                    .font(AppFont.regular(16))
                    .foregroundColor(Color(hex: "#525B6C"))
                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                    .padding(.horizontal, 14)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color(hex: "#C5CBD8"), lineWidth: 1)
                    )
            }
            .padding(.horizontal, 16)
            .padding(.top, 26)

            Rectangle()
                .fill(Color(hex: "#D0D6E2"))
                .frame(height: 1)
                .padding(.top, 24)
        }
        .frame(maxWidth: .infinity)
        .background(Color("post_bg"))
    }

    @ViewBuilder
    private var profileAvatarImage: some View {
        if let updatedProfileImage = viewModel.updatedProfileImage {
            Image(uiImage: updatedProfileImage)
                .resizable()
                .scaledToFill()
                .frame(width: 118, height: 118)
                .clipShape(Circle())
        } else if let profileImageUrl, let url = URL(string: profileImageUrl) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 118, height: 118)
                        .background(Color.gray.opacity(0.2))
                        .clipShape(Circle())
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 118, height: 118)
                        .clipShape(Circle())
                case .failure:
                    defaultProfileImage
                @unknown default:
                    defaultProfileImage
                }
            }
        } else {
            defaultProfileImage
        }
    }

    private var defaultProfileImage: some View {
        Image("default_profile")
            .resizable()
            .renderingMode(.original)
            .scaledToFit()
            .frame(width: 118, height: 118)
            .background(Color.white)
            .clipShape(Circle())
    }

    @ViewBuilder
    private var addPhotoOverlayIcon: some View {
        if #available(iOS 17.0, *), !AppCompatibility.forceIOS15 {
            Image(systemName: "photo.badge.plus")
                .font(.system(size: 26, weight: .semibold))
                .foregroundColor(.white)
        } else {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "photo.fill")
                    .font(.system(size: 24, weight: .regular))
                    .foregroundColor(.white)
                    .padding(.top, 4)
                    .padding(.trailing, 4)

                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
            }
        }
    }

    // MARK: - Sticky Tab Bar

    private var profileTabBar: some View {
        let tabs = ProfileTab.allCases

        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(tabs.enumerated()), id: \.element.id) { index, tab in
                    Button {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            selectedTab = tab
                        }
                    } label: {
                        ZStack {
                            if selectedTab == tab {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(hex: "#8F82DE"))
                                    .matchedGeometryEffect(id: "profileActiveTab", in: tabAnimation)
                            }

                            Text(tab.title)
                                .font(AppFont.semi_bold(16))
                                .foregroundColor(selectedTab == tab ? .white : Color(hex: "#9DA3B4"))
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if index < tabs.count - 1 {
                        let nextTab = tabs[index + 1]
                        let hideDivider = selectedTab == tab || selectedTab == nextTab
                        Rectangle()
                            .fill(hideDivider ? Color.clear : Color(hex: "#C6C8D6"))
                            .frame(width: 1)
                    }
                }
            }
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color(hex: "#C6C8D6"), lineWidth: 1)
            )
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .frame(maxWidth: .infinity)
        .background(Color("post_bg"))
    }

    // MARK: - Tab Content

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .posts:
            postsContent
        case .comments:
            commentsContent
        case .replies:
            repliesContent
        }
    }

    // MARK: - Posts Tab

    @ViewBuilder
    private var postsContent: some View {
        if viewModel.postState.isLoading && viewModel.postState.items.isEmpty && !viewModel.isRefreshing {
            initialLoadingView
        } else if let error = viewModel.postState.errorMessage, viewModel.postState.items.isEmpty {
            ErrorView(message: error) {
                Task {
                    await viewModel.refreshPosts(buyerEmail: buyerEmail)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
        } else if viewModel.postState.isEmpty {
            emptyStateText("You have not created any posts yet")
        } else {
            ForEach($viewModel.postState.items) { $forumPost in
                ForumPostView(
                    forumPost: $forumPost,
                    onClick: {
                        moveToComments(post: forumPost.post, showKeypad: false)
                    },
                    onOptionClicked: {
                        viewModel.activeOptionSheet = .post(forumPost)
                    },
                    onCommentClicked: {
                        moveToComments(post: forumPost.post, showKeypad: true)
                    },
                    onLikeClicked: {
                        let postBody = PostBody(post_id: forumPost.post.id, email: buyerEmail)
                        viewModel.likePost(postBody: postBody)
                    },
                    onMoveToYoutube: { youtubePost in
                        navVm.navigate(route: .youtubePostScreen(youtubePost: youtubePost))
                    }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 15)
                .task {
                    await viewModel.loadMorePostsIfNeeded(buyerEmail: buyerEmail, currentItem: forumPost)
                }
            }

            paginationFooter(
                isLoadingMore: viewModel.postState.isLoadingMore,
                error: viewModel.postState.loadMoreErrorMessage
            ) {
                Task {
                    await viewModel.loadMorePosts(buyerEmail: buyerEmail)
                }
            }
        }
    }

    // MARK: - Comments Tab

    @ViewBuilder
    private var commentsContent: some View {
        if viewModel.commentState.isLoading && viewModel.commentState.items.isEmpty && !viewModel.isRefreshing {
            initialLoadingView
        } else if let error = viewModel.commentState.errorMessage, viewModel.commentState.items.isEmpty {
            ErrorView(message: error) {
                Task {
                    await viewModel.refreshComments(buyerEmail: buyerEmail)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
        } else if viewModel.commentState.isEmpty {
            emptyStateText("You have not made any comments yet")
        } else {
            ForEach($viewModel.commentState.items) { $comment in
                CommentView(
                    comment: $comment,
                    onClick: {
                        navVm.navigate(route: .replyScreen(comment: comment, commentId: comment.id, showKeyPad: false))
                    },
                    onOptionClicked: {
                        viewModel.activeOptionSheet = .comment(comment)
                    },
                    onReplyClicked: {
                        navVm.navigate(route: .replyScreen(comment: comment, commentId: comment.id, showKeyPad: true))
                    },
                    onLikeClicked: {
                        let likeCommentBody = LikeCommentBody(comment_id: comment.id, email: buyerEmail)
                        viewModel.likeComment(likeCommentBody: likeCommentBody)
                    }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 15)
                .task {
                    await viewModel.loadMoreCommentsIfNeeded(buyerEmail: buyerEmail, currentItem: comment)
                }
            }

            paginationFooter(
                isLoadingMore: viewModel.commentState.isLoadingMore,
                error: viewModel.commentState.loadMoreErrorMessage
            ) {
                Task {
                    await viewModel.loadMoreComments(buyerEmail: buyerEmail)
                }
            }
        }
    }

    // MARK: - Replies Tab

    @ViewBuilder
    private var repliesContent: some View {
        if viewModel.replyState.isLoading && viewModel.replyState.items.isEmpty && !viewModel.isRefreshing {
            initialLoadingView
        } else if let error = viewModel.replyState.errorMessage, viewModel.replyState.items.isEmpty {
            ErrorView(message: error) {
                Task {
                    await viewModel.refreshReplies(buyerEmail: buyerEmail)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
        } else if viewModel.replyState.isEmpty {
            emptyStateText("You have not made any replies yet")
        } else {
            ForEach($viewModel.replyState.items) { $reply in
                ReplyView(
                    reply: $reply,
                    onOptionClicked: {
                        viewModel.activeOptionSheet = .reply(reply)
                    },
                    onReplyClicked: {
                        navVm.navigate(route: .replyScreen(comment: nil, commentId: reply.commentId, showKeyPad: true))
                    },
                    onLikeClicked: {
                        let likeReplyBody = LikeReplyBody(reply_id: reply.id, email: buyerEmail)
                        viewModel.likeReply(likeReplyBody: likeReplyBody)
                    }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 15)
                .task {
                    await viewModel.loadMoreRepliesIfNeeded(buyerEmail: buyerEmail, currentItem: reply)
                }
            }

            paginationFooter(
                isLoadingMore: viewModel.replyState.isLoadingMore,
                error: viewModel.replyState.loadMoreErrorMessage
            ) {
                Task {
                    await viewModel.loadMoreReplies(buyerEmail: buyerEmail)
                }
            }
        }
    }

    // MARK: - Option Bottom Sheet Overlay

    private func optionSheetOverlay(for target: ProfileOptionTarget) -> some View {
        
        
        let items: [String] =
        
        switch target{
        case .post(reportType: let reportType): [EDIT,DELETE]
        
        case .comment(_): [EDIT,DELETE,VIEW_POST]
        case .reply(_): [EDIT,DELETE,VIEW_COMMENT]
            
        }

        return ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.activeOptionSheet = nil
                }

            VStack {
                Spacer()

                OptionBottomSheet(items: items) { option in
                    viewModel.activeOptionSheet = nil
                    handleOptionSelection(option: option, target: target)
                }
                .transition(.scale)
            }
        }
    }

    private func handleOptionSelection(option: String, target: ProfileOptionTarget) {
        switch target {
        case .post(let forumPost):
            if option == DELETE {
                confirmDeletePost(forumPost.post)
            } else if option == EDIT {
                navVm.navigate(route: .editPostScreen(post: forumPost.post))
                
            }

        case .comment(let comment):
            if option == DELETE {
                confirmDeleteComment(comment)
            } else if option == EDIT {
                navVm.navigate(route: .editCommentScreen(comment: comment))
            }else if option == VIEW_POST {
                navVm.navigate(route: .commentScreen(post: nil, postId: comment.postId, showKeyPad: false))
            }

        case .reply(let reply):
            if option == DELETE {
                confirmDeleteReply(reply)
            } else if option == EDIT {
                navVm.navigate(route: .editReply(reply: reply))
            }else if option == VIEW_COMMENT {
                navVm.navigate(route: .replyScreen(comment: nil, commentId: reply.commentId, showKeyPad: false))
            }
        }
    }

    // MARK: - Shared Helpers

    private var initialLoadingView: some View {
        ProgressView()
            .padding(.top, 24)
            .frame(maxWidth: .infinity)
    }

    private func emptyStateText(_ message: String) -> some View {
        Text(message)
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .font(AppFont.regular(14))
            .foregroundColor(Color("empty"))
            .padding(.top, 40)
            .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func paginationFooter(
        isLoadingMore: Bool,
        error: String?,
        onRetry: @escaping () -> Void
    ) -> some View {
        if isLoadingMore {
            ProgressView()
                .padding()
                .frame(maxWidth: .infinity)
        } else if let error {
            VStack(spacing: 8) {
                Text(error)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Button(action: onRetry) {
                    Text("Retry")
                        .font(.subheadline.bold())
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Actions & Navigation

    private func moveToComments(post: Post, showKeypad: Bool) {
        navVm.navigate(route: .commentScreen(post: post, postId: post.id, showKeyPad: showKeypad))
    }

    private func confirmDeletePost(_ post: Post) {
        showErrorMessage(
            message: "Are you sure you want to delete this post",
            actionTitle: "Delete",
            showCancel: true
        ) {
            let deletePostBody = DeletePostBody(post_id: post.id)
            viewModel.deletePost(deletePostBody: deletePostBody, buyerEmail: buyerEmail)
        }
    }

    private func confirmDeleteComment(_ comment: Comment) {
        showErrorMessage(
            message: "Are you sure you want to delete this comment",
            actionTitle: "Delete",
            showCancel: true
        ) {
            let deleteCommentBody = DeleteCommentBody(comment_id: comment.id, reason: "", is_admin: false)
            viewModel.deleteComment(deleteCommentBody: deleteCommentBody, buyerEmail: buyerEmail)
        }
    }

    private func confirmDeleteReply(_ reply: Reply) {
        showErrorMessage(
            message: "Are you sure you want to delete this reply",
            actionTitle: "Delete",
            showCancel: true
        ) {
            let deleteReplyBody = DeleteReplyBody(reply_id: reply.id, reason: "", is_admin: false)
            viewModel.deleteReply(deleteReplyBody: deleteReplyBody, buyerEmail: buyerEmail)
        }
    }

    private func onUpdateProfileImageClicked() {
        viewModel.selectImageSource()
    }

    private func onEditPhoneClicked() {
        navVm.navigate(route: .editPhoneNumberScreen(phoneNumber: displayPhone))
    }
}

private struct ProfileNavigationBarModifier: ViewModifier {
    let isHidden: Bool

    func body(content: Content) -> some View {
        if #available(iOS 16.0, *), !AppCompatibility.forceIOS15 {
            content
                .toolbar(isHidden ? .hidden : .visible, for: .navigationBar)
                .toolbarBackground(isHidden ? Color("post_bg") : .white, for: .navigationBar)
                .toolbarBackground(isHidden ? .hidden : .visible, for: .navigationBar)
        } else {
            content
                .navigationBarHidden(isHidden)
        }
    }
}

#Preview {
    CompatibleNavigationView {
        ProfileScreen(navVm: MainNavViewModel())
    }
}
