//
//  ForumPostView.swift
//  Q and A
//
//  Created by GIGL-PC on 05/12/2026.
//

import SwiftUI

struct ForumPostView: View {
    
    @Binding var forumPost: ForumPost
    
    let onClick: () -> Void
    
    let onOptionClicked: () -> Void
    
    let onCommentClicked: () -> Void
    
    let onLikeClicked: () -> Void
    
    @Environment(\.openURL) private var openURL
    
    
    let onMoveToYoutube: (YoutubePost) -> Void
    
    
   
    
    
    var body: some View {
        Button(action: onClick){
            
            VStack(alignment: .leading){
                
                HStack{
                    
                    if(forumPost.post.user.image.isEmpty){
                        AvartarView(name: forumPost.post.user.name)
                    }else{
                        LoadCircularImageView(url: forumPost.post.user.image, width: 36, height: 36)
                    }
                    
                    Text(forumPost.post.user.name)
                        .font(AppFont.semi_bold(14))
                        .padding(.leading, 8)
                    
                    Circle()
                        .frame(width: 3, height: 3)
                        .foregroundColor(Color("GreyText"))
                        .padding(.leading, 6)
                    
                    Text(getTimeDifference(pastTime: forumPost.post.createdAt))
                        .foregroundColor(Color("faint"))
                        .font(AppFont.regular(15))
                        .padding(.leading, 6)
                    
                    
                    Spacer()
                    
                
                    if(UserSettings.isLoggedIn){
                        
                        Button(action: onOptionClicked){
                                
                              Image("horizontal_menu")
                            }.buttonStyle(.plain)
                        
                    }
               
                    
                    
                    
                    
                    
                    
                    
                    
                    
                    
                }.frame(maxWidth: .infinity)
                  .padding(.top, 17)
                  .padding(.horizontal, 16)
                
                
                
                VStack(alignment: .leading){
                    
                    if(!forumPost.post.title.isEmpty){
                        Text(forumPost.post.title)
                            .font(AppFont.semi_bold(14))
                            .padding(.top, 8)
                    }
                    
                    let youtubeText = forumPost.post.content.extractYoutubeData()
                   
                    ExpandableText(content: youtubeText.content, postLimit: POST_NUM, isLinkify: true)
                    
                    if(forumPost.post.isEdited){
                        Text("(Edited)")
                            .font(AppFont.medium(12))
                            .foregroundColor(Color("FaintGrey"))
                    }
                    
                    
                    
                    if(!(forumPost.post.image?.isEmpty ?? true)){
                        FullWidthImageView(url: forumPost.post.image, placeholderHeight: 64).padding(.top,13)
                    }
                    
                    if let youtubeUrl = youtubeText.youtubeUrl {
                        YoutubePreview(onClick: {
                            
                            onMoveToYoutube(YoutubePost(post: forumPost.post, youtubeUrl: youtubeUrl))
                            
                        }).padding(.top, 13)
                        
                        Button(action: {
                            openExternalYoutubeLink(youtubeUrl)
                        }) {
                            Text(youtubeUrl)
                                .font(AppFont.regular(14))
                                .foregroundColor(.blue)
                                .underline()
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 8)
                    }
                    
                    if(forumPost.parent != nil && forumPost.category != nil){
                        
                        HStack{
                          
                            if let data = forumPost.parent{
                                ForumStatusView(colour: data.colour, content: data.content)
                            }
                            
                            if let cat = forumPost.category{
                                ForumStatusView(colour: cat.colour, content: cat.content).padding(.leading, 10)
                            }
                           
                        }.padding(.top,16)
                        
                    }else{
                        ForumStatusView(colour: "CD0000", content: "CBT")
                    }
                    
                    
                    
                    HStack{
                        
                        Button(action: onCommentClicked){
                            HStack{
                               Image("comment")
                                Text(forumPost.post.numComment > 1 ? "\(forumPost.post.numComment) Comments" : "\(forumPost.post.numComment) Comment")
                                    .foregroundColor(Color("faint"))
                                    .font(AppFont.regular(14))
                            }.contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        
                        
                        
                        Button(action: {
                            if(forumPost.post.hasLiked){
                                forumPost.post.numLikes -= 1
                            }else{
                                forumPost.post.numLikes += 1
                            }
                            forumPost.post.hasLiked = !forumPost.post.hasLiked
                            onLikeClicked()
                        }){
                            HStack{
                                Image(forumPost.post.hasLiked ? "active_like" : "in_active_like")
                                
                                Text(String(forumPost.post.numLikes))
                                    .foregroundColor(Color(forumPost.post.hasLiked ? "SecColor" : "faint"))
                                    .font(AppFont.regular(14))
                                
                            }.contentShape(Rectangle())
                        }.buttonStyle(.plain)
                            .padding(.leading, 15)
                        
                        
                        Image("eye")
                            .renderingMode(.template)
                            .foregroundStyle(Color("like_blue"))
                            .padding(.leading, 15)
                        
                        Text(String(forumPost.post.numViews))
                            .foregroundColor(Color("faint"))
                            .font(AppFont.regular(14))
                            
                        
                    }.padding(.top, 12)
                     .padding(.bottom, 12)
                    
                    
                   
                        
                    
                }.padding(.leading, 50)
                 .padding(.trailing, 16)
                
                
               
                
                
            }.frame(maxWidth: .infinity)
                .background(Color.white)
                .cornerRadius(20)
                .contentShape(Rectangle())
            
        }.buttonStyle(.plain)
    }
    
    private func openExternalYoutubeLink(_ link: String) {
        // Upgrade http to https so iOS Universal Links open directly in the YouTube app when installed.
        let secureLink = link.hasPrefix("http://")
            ? "https://" + link.dropFirst("http://".count)
            : link
        guard let url = secureLink.normalizedURL() else { return }
        openURL(url)
    }
}




#Preview {
    ForumPostPreviewWrapper(post: ForumPost.preview)
}

struct ForumPostPreviewWrapper: View{
    
    @State var post: ForumPost
    
    init(post: ForumPost) {
        self.post = post
    }
    
    var body: some View{
        ForumPostView(forumPost: $post, onClick: {}, onOptionClicked: {}, onCommentClicked: {}, onLikeClicked: {}, onMoveToYoutube: {dt in})
    }
}
