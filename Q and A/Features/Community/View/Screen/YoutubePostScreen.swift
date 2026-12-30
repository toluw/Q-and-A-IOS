//
//  YoutubePostScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 29/12/2026.
//

import SwiftUI

struct YoutubePostScreen: View {

    let youtubePost: YoutubePost

    @EnvironmentObject private var navVm: MainNavViewModel
    @StateObject private var viewModel = ForumPostViewModel()
    @State private var post: Post

    init(youtubePost: YoutubePost) {
        self.youtubePost = youtubePost
        _post = State(initialValue: youtubePost.post)
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 16)
                Spacer(minLength: 0)

                AppYoutubePlayerView(
                    videoURLString: youtubePost.youtubeUrl,
                    disableExternalLinks: false,
                    isDarkBackground: true
                )

                Spacer(minLength: 24)

                postDetailsContainer
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationBarTitleDisplayMode(.inline)
        .compatibleNavigationBarBackground(.black)
        .compatibleNavigationBarColorScheme(.dark)
        .sheet(isPresented: $viewModel.showLogin) {
            LoginScreen(
                onDismiss: {
                    viewModel.showLogin = false
                },
                onForgotpassword: {
                    viewModel.showLogin = false
                    navVm.navigate(route: .forgotPasswordScreen)
                },
                onLoginSuccess: { userProfile in
                    viewModel.showLogin = false
                    showSuccessMessage(
                        message: "Thanks \(userProfile.name)! You are now logged in",
                        actionTitle: "Continue",
                        showCancel: false
                    ) {
                        moveToComments()
                    }
                },
                navVM: navVm
            )
        }
    }

    @ViewBuilder
    private var postDetailsContainer: some View {
        if #available(iOS 16.0, *), !AppCompatibility.forceIOS15 {
            ViewThatFits(in: .vertical) {
                postDetailsSection
                ScrollView(.vertical, showsIndicators: false) {
                    postDetailsSection
                }
            }
        } else {
            postDetailsSection
        }
    }

    private var postDetailsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                if post.user.image.isEmpty {
                    AvartarView(name: post.user.name)
                } else {
                    LoadCircularImageView(url: post.user.image, width: 36, height: 36)
                }

                Text(post.user.name)
                    .font(AppFont.semi_bold(15))
                    .foregroundColor(.white)
                    .padding(.leading, 12)

                Circle()
                    .frame(width: 4, height: 4)
                    .foregroundColor(Color("GreyText"))
                    .padding(.leading, 8)

                Text(getTimeDifference(pastTime: post.createdAt))
                    .foregroundColor(Color("faint"))
                    .font(AppFont.regular(15))
                    .padding(.leading, 8)

                Spacer()
            }

            VStack(alignment: .leading, spacing: 6) {
                if !post.title.isEmpty {
                    Text(post.title)
                        .font(AppFont.semi_bold(15))
                        .foregroundColor(.white)
                        .padding(.top, 6)
                }

                if !post.content.isEmpty {
                    Text(
                        LinkifiedText.attributedString(
                            text: post.content,
                            textColor: .white,
                            linkColor: Color("SecColor")
                        )
                    )
                    .font(AppFont.regular(15))
                    .tint(Color("SecColor"))
                    .fixedSize(horizontal: false, vertical: true)
                }

                if post.isEdited {
                    Text("(Edited)")
                        .font(AppFont.medium(13))
                        .foregroundColor(Color("faint"))
                }

                statsRow
                    .padding(.top, 12)
            }
            .padding(.leading, 48)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var statsRow: some View {
        HStack(spacing: 24) {
            Button(action: moveToComments) {
                HStack(spacing: 6) {
                    Image("comment")
                        .renderingMode(.template)
                        .foregroundStyle(Color("faint"))

                    Circle()
                        .frame(width: 3.5, height: 3.5)
                        .foregroundColor(Color("faint"))

                    Text(post.numComment > 1 ? "\(post.numComment) Comments" : "\(post.numComment) Comment")
                        .foregroundColor(Color("faint"))
                        .font(AppFont.regular(14))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button(action: toggleLike) {
                HStack(spacing: 6) {
                    Image(post.hasLiked ? "active_like" : "in_active_like")
                        .renderingMode(.template)
                        .foregroundStyle(Color(post.hasLiked ? "SecColor" : "faint"))

                    Circle()
                        .frame(width: 3.5, height: 3.5)
                        .foregroundColor(Color(post.hasLiked ? "SecColor" : "faint"))

                    Text(String(post.numLikes))
                        .foregroundColor(Color(post.hasLiked ? "SecColor" : "faint"))
                        .font(AppFont.regular(14))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            HStack(spacing: 6) {
                Image("eye")
                    .renderingMode(.template)
                    .foregroundStyle(Color("faint"))

                Circle()
                    .frame(width: 3.5, height: 3.5)
                    .foregroundColor(Color("faint"))

                Text(String(post.numViews))
                    .foregroundColor(Color("faint"))
                    .font(AppFont.regular(14))
            }

            Spacer(minLength: 0)
        }
    }

    private func toggleLike() {
        if post.hasLiked {
            post.numLikes -= 1
        } else {
            post.numLikes += 1
        }
        post.hasLiked.toggle()

        let postBody = PostBody(post_id: post.id, email: UserSettings.email ?? "")
        viewModel.likePost(postBody: postBody)
    }

    private func moveToComments() {
        if UserSettings.isLoggedIn {
            navVm.navigate(route: .commentScreen(post: post, postId: post.id, showKeyPad: true))
        } else {
            showNoticeMessage(message: "You must be logged in to view comments", actionTitle: "Login", showCancel: true) {
                viewModel.showLogin = true
            }
        }
    }
}

#Preview {
    YoutubePostScreen(youtubePost: YoutubePost.preview)
        .environmentObject(MainNavViewModel())
}
