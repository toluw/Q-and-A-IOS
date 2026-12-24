//
//  CommunityApi.swift
//  Q and A
//
//  Created by GIGL-PC on 17/07/2026.
//

import Foundation
import Moya


enum CommunityApi{
    
    case getPost(examId: String, questionId: String, buyerEmail: String, page: String, pageSize: String = String(PAGE_SIZE))
    
    case getParentPost(buyerEmail: String, parentId: String, page: String, pageSize: String = String(PAGE_SIZE))
    
    case getCategoryPost(buyerEmail: String, categoryId: String, page: String, pageSize: String = String(PAGE_SIZE))
    
    case getDefaultPost(buyerEmail: String, page: String, pageSize: String = String(PAGE_SIZE), mine: String = "0")
    
    case getForumParent(isActive: String = "1")
    
    case getForumCategory(isActive: String = "1", parentId: String)
    
    case getPostById(id: String, buyerEmail: String)
    
    case getCommentById(id: String, buyerEmail: String)
    
    case getComment(postId: String, buyerEmail: String, page: String, pageSize: String = String(PAGE_SIZE))
    
    case getAllComment(buyerEmail: String, page: String, mine: String = "1", pageSize: String = String(PAGE_SIZE))
    
    case getReply(commentId: String, buyerEmail: String, page: String, pageSize: String = String(PAGE_SIZE))
    
    case getAllReply(buyerEmail: String, page: String, mine: String = "1", pageSize: String = String(PAGE_SIZE))
    
    case likePost(postBody: PostBody)
    
    case deletePost(deletePostBody: DeletePostBody)
    
    case createPost(createPostBody: CreatePostBody)
    
    case createForumPost(createForumPostBody: CreateForumPostBody)
    
    
    case updatePost(updatePostBody: UpdatePostBody)
    
    case updateForumPost(updateForumPostBody: UpdateForumPostBody)
    
    
    case createComment(createCommentBody: CreateCommentBody)
    
    case updateComment(updateCommentBody: UpdateCommentBody)
    
    case deleteComment(deleteCommentBody: DeleteCommentBody)
    
    case likeComment(likeCommentBody: LikeCommentBody)
    
    
    case createReply(createReplyBody: CreateReplyBody)
    case updateReply(updateReplyBody: UpdateReplyBody)
    case deleteReply(deleteReplyBody: DeleteReplyBody)
    case likeReply(likeReplyBody: LikeReplyBody)
    
    case initiateReport(initiateReportBody: InitiateReportBody)
    case createReport(createReportBody: CreateReportBody)
    
    
    
    
    
    
    
}


extension CommunityApi: TargetType{
    var baseURL: URL {
        return URL(string: baseUrl)!
    }
    
    var path: String {
        switch self{
            
        case .getPost:
            return "v2/get_post.php"
        case .getParentPost:
            return "v2/get_parent_post.php"
        case .getCategoryPost:
            return "v2/get_category_post.php"
        case .getDefaultPost:
            return "v2/get_default_post.php"
        case .getForumParent:
            return "v2/get_forum_parent.php"
        case .getForumCategory:
            return "v2/get_forum_category.php"
        
        case .likePost:
            return "v2/like_post.php"
        case .deletePost:
            return "v2/delete_cbt_post.php"
        case .createPost:
            return "v2/create_post.php"
        case .createForumPost:
            return "v2/create_forum_post.php"
        case .updatePost:
            return "v2/update_cbt_post.php"
        case .updateForumPost:
            return "v2/update_cbt_post.php"
        case .getComment:
            return "v2/get_cbt_comment.php"
        case .getAllComment:
            return "v2/get_all_comment.php"
        case .createComment:
           return "v2/create_cbt_comment.php"
        case .updateComment:
            return "v2/update_cbt_comment.php"
        case .deleteComment:
            return "v2/delete_cbt_comment.php"
        case .likeComment:
            return "v2/like_comment.php"
        case .getPostById:
            return "v2/get_post_by_id.php"
        case .getReply:
            return "v2/get_cbt_reply.php"
        case .getAllReply:
            return "v2/get_all_reply.php"
        case .createReply:
           return "v2/create_cbt_reply.php"
        case .updateReply:
            return "v2/update_cbt_reply.php"
        case .deleteReply:
            return "v2/delete_cbt_reply.php"
        case .likeReply:
            return "v2/like_reply.php"
        case .getCommentById:
            return "v2/get_comment_by_id.php"
        case .initiateReport:
            return "v2/init_report.php"
        case .createReport:
            return "v2/create_report.php"
        }
    }
    
    var method: Moya.Method {
        switch self{
            
        case .getPost:
            .get
        case .getParentPost:
            .get
        case .getCategoryPost:
            .get
        case .getDefaultPost:
            .get
        case .getForumParent:
            .get
        case .getForumCategory:
            .get
        case .likePost:
            .post
        case .deletePost:
            .post
        case .createPost:
            .post
        case .createForumPost:
            .post
        case .updatePost:
            .post
        case .updateForumPost:
            .post
        case .getComment:
            .get
        case .getAllComment:
            .get
        case .createComment:
            .post
        case .updateComment:
            .post
        case .deleteComment:
            .post
        case .likeComment:
            .post
        case .getPostById:
            .get
        case .getReply:
            .get
        case .getAllReply:
            .get
        case .createReply:
                .post
        case .updateReply:
            .post
        case .deleteReply:
            .post
        case .likeReply:
            .post
        case .getCommentById:
            .get
        case .initiateReport:
            .post
        case .createReport:
            .post
        }
    }
    
    var task: Moya.Task {
        switch self{
            
        case .getPost(examId: let examId, questionId: let questionId, buyerEmail: let buyerEmail, page: let page, pageSize: let pageSize):
            
            do {
                
                var params: [String: Any] = [:]
                params.addOptional(key: "exam_id", value: examId)
                params.addOptional(key: "question_id", value: questionId)
                params.addOptional(key: "buyer_email", value: buyerEmail)
                params.addOptional(key: "page", value: page)
                params.addOptional(key: "page_size", value: pageSize)
                
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
                
            }
            
        case .getParentPost(buyerEmail: let buyerEmail, parentId: let parentId, page: let page, pageSize: let pageSize):
            
            do {
                
                var params: [String: Any] = [:]
                params.addOptional(key: "buyer_email", value: buyerEmail)
                params.addOptional(key: "parent_id", value: parentId)
                params.addOptional(key: "page", value: page)
                params.addOptional(key: "page_size", value: pageSize)
                
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
                
            }
            
        case .getCategoryPost(buyerEmail: let buyerEmail, categoryId: let categoryId, page: let page, pageSize: let pageSize):
            
            do {
                
                var params: [String: Any] = [:]
                params.addOptional(key: "buyer_email", value: buyerEmail)
                params.addOptional(key: "category_id", value: categoryId)
                params.addOptional(key: "page", value: page)
                params.addOptional(key: "page_size", value: pageSize)
                
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
                
            }
            
        case .getDefaultPost(buyerEmail: let buyerEmail, page: let page, pageSize: let pageSize, mine: let mine):
            
            do {
                
                var params: [String: Any] = [:]
                params.addOptional(key: "buyer_email", value: buyerEmail)
                params.addOptional(key: "page", value: page)
                params.addOptional(key: "page_size", value: pageSize)
                params.addOptional(key: "mine", value: mine)
                
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
                
            }
            
        case .getForumParent(isActive: let isActive):
            
            do {
                
                var params: [String: Any] = [:]
                params.addOptional(key: "is_active", value: isActive)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
                
            }
            
        case .getForumCategory(isActive: let isActive, parentId: let parentId):
            
            do {
                
                var params: [String: Any] = [:]
                params.addOptional(key: "is_active", value: isActive)
                params.addOptional(key: "parent_id", value: parentId)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
                
            }
            
        case .getCommentById(id: let id, buyerEmail: let buyerEmail):
            do{
                var params: [String: Any] = [:]
                params.addOptional(key: "id", value: id)
                params.addOptional(key: "buyer_email", value: buyerEmail)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
            }
            
        case .getPostById(id: let id, buyerEmail: let buyerEmail):
            do{
                var params: [String: Any] = [:]
                params.addOptional(key: "id", value: id)
                params.addOptional(key: "buyer_email", value: buyerEmail)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
            }
            
        case .getReply(commentId: let commentId, buyerEmail: let buyerEmail, page: let page, pageSize: let pageSize):
            do {
                
                var params: [String: Any] = [:]
                params.addOptional(key: "comment_id", value: commentId)
                params.addOptional(key: "buyer_email", value: buyerEmail)
                params.addOptional(key: "page", value: page)
                params.addOptional(key: "page_size", value: pageSize)
                
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
                
            }
            
        case .getAllReply(buyerEmail: let buyerEmail, page: let page, mine: let mine, pageSize: let pageSize):
            do {
                var params: [String: Any] = [:]
                params.addOptional(key: "buyer_email", value: buyerEmail)
                params.addOptional(key: "page", value: page)
                params.addOptional(key: "mine", value: mine)
                params.addOptional(key: "page_size", value: pageSize)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
            }
            
        case .getComment(postId: let postId, buyerEmail: let buyerEmail, page: let page, pageSize: let pageSize):
            do {
                
                var params: [String: Any] = [:]
                params.addOptional(key: "post_id", value: postId)
                params.addOptional(key: "buyer_email", value: buyerEmail)
                params.addOptional(key: "page", value: page)
                params.addOptional(key: "page_size", value: pageSize)
                
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
                
            }
            
        case .getAllComment(buyerEmail: let buyerEmail, page: let page, mine: let mine, pageSize: let pageSize):
            do {
                var params: [String: Any] = [:]
                params.addOptional(key: "buyer_email", value: buyerEmail)
                params.addOptional(key: "page", value: page)
                params.addOptional(key: "mine", value: mine)
                params.addOptional(key: "page_size", value: pageSize)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
            }
            
        case .likePost(postBody: let postBody):
            return .requestJSONEncodable(postBody)
        case .deletePost(deletePostBody: let deletePostBody):
            return .requestJSONEncodable(deletePostBody)
        case .createPost(createPostBody: let createPostBody):
            return .requestJSONEncodable(createPostBody)
        case .createForumPost(createForumPostBody: let createForumPostBody):
            return .requestJSONEncodable(createForumPostBody)
        case .updatePost(updatePostBody: let updatePostBody):
            return .requestJSONEncodable(updatePostBody)
        case .updateForumPost(updateForumPostBody: let updateForumPostBody):
            return .requestJSONEncodable(updateForumPostBody)
        
        case .createComment(createCommentBody: let createCommentBody):
            return .requestJSONEncodable(createCommentBody)
        case .updateComment(updateCommentBody: let updateCommentBody):
            return .requestJSONEncodable(updateCommentBody)
        case .deleteComment(deleteCommentBody: let deleteCommentBody):
            return .requestJSONEncodable(deleteCommentBody)
        case .likeComment(likeCommentBody: let likeCommentBody):
            return .requestJSONEncodable(likeCommentBody)
        
        
        case .createReply(createReplyBody: let createReplyBody):
            return .requestJSONEncodable(createReplyBody)
        case .updateReply(updateReplyBody: let updateReplyBody):
            return .requestJSONEncodable(updateReplyBody)
        case .deleteReply(deleteReplyBody: let deleteReplyBody):
            return .requestJSONEncodable(deleteReplyBody)
        case .likeReply(likeReplyBody: let likeReplyBody):
            return .requestJSONEncodable(likeReplyBody)
        case .initiateReport(initiateReportBody: let initiateReportBody):
            return .requestJSONEncodable(initiateReportBody)
        case .createReport(createReportBody: let createReportBody):
            return .requestJSONEncodable(createReportBody)
       
        }
    }
    
    var headers: [String : String]? {
        return ["Content-Type": "application/json", "Key": apiKey]
    }
    
    
    
}
