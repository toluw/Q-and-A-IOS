//
//  MainCommunityScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 05/04/2026.
//

import SwiftUI

struct MainCommunityScreen: View {
    
    @ObservedObject var navVm: MainNavViewModel
    @StateObject  var viewModel: ForumPostViewModel = .init()
    
    
    var body: some View {
        
        ZStack{
            ForumView(forumArg: .mainForum,
                      onPostClicked: {forumPost in
                moveToComments(post: forumPost.post, showKeypad: false)
            }, onCommentClicked: {forumPost in
                moveToComments(post: forumPost.post, showKeypad: true)
            }, onForumParentClicked:{forumParent in
                
                navVm.navigate(route: .forumParentScreen(forumParent: forumParent))
                
            }, onForumCategoryClicked: {forumCategory in
                
            }, onCreatePost: {
                moveToCreatePost(forumParent: nil, forumCategory: nil)
            }, onReportPost: {forumPost in
                navVm.navigate(route: .reportScreen(reportType: .post(forumPost.post.id)))
            }, onEditPost: {forumPost in
                navVm.navigate(route: .editPostScreen(post: forumPost.post))
            }, onMoveToYoutube: {youtubePost in
                navVm.navigate(route: .youtubePostScreen(youtubePost: youtubePost))
            }, onPostsLoaded: {
                NotificationManager.shared.presentPrimerIfNeeded(for: .community)
            }
            )
            
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("post_bg"))
        .sheet(isPresented: $viewModel.showLogin){
               LoginScreen(
                   onDismiss: {
                       viewModel.showLogin = false
                   }, onForgotpassword: {
                       viewModel.showLogin = false
                       navVm.navigate(route: .forgotPasswordScreen)
                   }, onLoginSuccess: {userProfile in
                       viewModel.showLogin = false
                       showSuccessMessage(message: "Thanks \(userProfile.name)! You are now logged in", actionTitle: "Continue", showCancel: false){
                           moveToCreatePost(forumParent: nil, forumCategory: nil)
                       }
                      
                   },
                   navVM: navVm
                   
               )
           }
        .toolbar {
            // Title
            ToolbarItem(placement: .principal) {
                Text("Community").font(AppFont.regular(18))
            }

            // Trailing Profile Image
            ToolbarItem(placement: .navigationBarTrailing) {
                if UserSettings.isLoggedIn {
                    Button(action: onProfileClicked) {
                        ForumProfileImageView(imageUrl: UserSettings.profileImage)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Profile")
                }
            }
        }
        
       
    }

    private func onProfileClicked() {
        navVm.navigate(route: .profileScreen)
    }
    
    private func moveToCreatePost(forumParent: ForumParent?, forumCategory: ForumCategory?){
        
        if(UserSettings.isLoggedIn){
            
            navVm.navigate(route: .createPostScreen(forumParent: forumParent, forumCategory: forumCategory))
            
        }else{
            showNoticeMessage(message:  "You must be logged in to proceed", actionTitle: "Login", showCancel: true){
                viewModel.showLogin = true
            }
        }
        
    }
    
    private func moveToComments(post: Post, showKeypad: Bool){
        if(UserSettings.isLoggedIn){
            navVm.navigate(route: .commentScreen(post: post, postId: post.id, showKeyPad: showKeypad))
        }else{
            showNoticeMessage(message:  "You must be logged view comments", actionTitle: "Login", showCancel: true){
                viewModel.showLogin = true
            }
        }
        
    }
}



#Preview {
    MainCommunityScreen(navVm: MainNavViewModel())
}
