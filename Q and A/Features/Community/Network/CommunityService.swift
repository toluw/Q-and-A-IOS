//
//  CommunityService.swift
//  Q and A
//
//  Created by GIGL-PC on 17/07/2026.
//

import Foundation

protocol CommunityServiceProtocol{
    
    func getPost(examId: String, questionId: String, buyerEmail: String, page: String) async throws -> PostResponse
    func getParentPost(buyerEmail: String, parentId: String, page: String) async throws -> ForumPostResponse
    func getCategoryPost(buyerEmail: String, categoryId: String, page: String) async throws -> ForumPostResponse
    func getDefaultPost(buyerEmail: String, page: String, mine: String) async throws -> ForumPostResponse
    func getForumParent() async throws -> ForumParentResponse
    func getForumCategory(parentId: String) async throws -> ForumCategoryResponse
    func getPostById(id: String, buyerEmail: String) async throws -> SinglePostResponse
    func getCommentById(id: String, buyerEmail: String) async throws -> SingleCommentResponse
    func getComment(postId: String, buyerEmail: String, page: String) async throws -> ForumCommentResponse
    func getAllComment(buyerEmail: String, page: String, mine: String) async throws -> ForumCommentResponse
    func getReply(commentId: String, buyerEmail: String, page: String) async throws -> ForumReplyResponse
    func getAllReply(buyerEmail: String, page: String, mine: String) async throws -> ForumReplyResponse
    func likePost(postBody: PostBody) async throws -> GeneralResponse
    func deletePost(deletePostBody: DeletePostBody) async throws -> GeneralResponse
    func createPost(createPostBody: CreatePostBody) async throws -> GeneralResponse
    func createForumPost(createForumPostBody: CreateForumPostBody) async throws -> GeneralResponse
    func updatePost(updatePostBody: UpdatePostBody) async throws -> GeneralResponse
    func updateForumPost(updateForumPostBody: UpdateForumPostBody) async throws -> GeneralResponse
    func createComment(createCommentBody: CreateCommentBody) async throws -> GeneralResponse
    func updateComment(updateCommentBody: UpdateCommentBody) async throws -> GeneralResponse
    func deleteComment(deleteCommentBody: DeleteCommentBody) async throws -> GeneralResponse
    func likeComment(likeCommentBody: LikeCommentBody) async throws -> GeneralResponse
    func createReply(createReplyBody: CreateReplyBody) async throws -> GeneralResponse
    func updateReply(updateReplyBody: UpdateReplyBody) async throws -> GeneralResponse
    func deleteReply(deleteReplyBody: DeleteReplyBody) async throws -> GeneralResponse
    func likeReply(likeReplyBody: LikeReplyBody) async throws -> GeneralResponse
    func initiateReport(initiateReportBody: InitiateReportBody) async throws -> InitiateReportResponse
    func createReport(createReportBody: CreateReportBody) async throws -> GeneralResponse
    
}

extension CommunityServiceProtocol {
    func getDefaultPost(buyerEmail: String, page: String) async throws -> ForumPostResponse {
        return try await getDefaultPost(buyerEmail: buyerEmail, page: page, mine: "0")
    }
    
    func getAllComment(buyerEmail: String, page: String) async throws -> ForumCommentResponse {
        return try await getAllComment(buyerEmail: buyerEmail, page: page, mine: "1")
    }
    
    func getAllReply(buyerEmail: String, page: String) async throws -> ForumReplyResponse {
        return try await getAllReply(buyerEmail: buyerEmail, page: page, mine: "1")
    }
}


final class CommunityService: CommunityServiceProtocol{
   
    
    
   private let apiClient = APIClient<CommunityApi>()
   
    
    
    func createReply(createReplyBody: CreateReplyBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .createReply(createReplyBody: createReplyBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    func updateReply(updateReplyBody: UpdateReplyBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .updateReply(updateReplyBody: updateReplyBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    func deleteReply(deleteReplyBody: DeleteReplyBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .deleteReply(deleteReplyBody: deleteReplyBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
            
        )
    }
    
    func likeReply(likeReplyBody: LikeReplyBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .likeReply(likeReplyBody: likeReplyBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
            
        )
    }
    
    
    func deletePost(deletePostBody: DeletePostBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .deletePost(deletePostBody: deletePostBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
            
        )
    }
    
    func deleteComment(deleteCommentBody: DeleteCommentBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .deleteComment(deleteCommentBody: deleteCommentBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
            
        )
    }
    
    
    func createPost(createPostBody: CreatePostBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .createPost(createPostBody: createPostBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
            
        )
    }
    
    func createForumPost(createForumPostBody: CreateForumPostBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .createForumPost(createForumPostBody: createForumPostBody),
            responseType: GeneralResponse.self,
            errorParser: { data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    func createComment(createCommentBody: CreateCommentBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .createComment(createCommentBody: createCommentBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    func updatePost(updatePostBody: UpdatePostBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .updatePost(updatePostBody: updatePostBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
            
        )
    }
    
    func updateForumPost(updateForumPostBody: UpdateForumPostBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .updateForumPost(updateForumPostBody: updateForumPostBody),
            responseType: GeneralResponse.self,
            errorParser: { data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    
    func updateComment(updateCommentBody: UpdateCommentBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .updateComment(updateCommentBody: updateCommentBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    
    
    
    func likePost(postBody: PostBody) async throws -> GeneralResponse {
        
        return try await apiClient.request(
            .likePost(postBody: postBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
            
        )
        
    }
    
    func likeComment(likeCommentBody: LikeCommentBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .likeComment(likeCommentBody: likeCommentBody),
            responseType: GeneralResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
            
        )
    }
    
    func getPostById(id: String, buyerEmail: String) async throws -> SinglePostResponse {
        
        return try await apiClient.request(
            .getPostById(id: id, buyerEmail: buyerEmail),
            responseType: SinglePostResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
        
    }
    
    func getCommentById(id: String, buyerEmail: String) async throws -> SingleCommentResponse {
        return try await apiClient.request(
            .getCommentById(id: id, buyerEmail: buyerEmail),
            responseType: SingleCommentResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    
    
    
    func getPost(examId: String, questionId: String, buyerEmail: String, page: String) async throws -> PostResponse {
    
        return try await apiClient.request(
            .getPost(examId: examId, questionId: questionId, buyerEmail: buyerEmail, page: page, pageSize: String(PAGE_SIZE)), responseType: PostResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
        
    }
    
    func getParentPost(buyerEmail: String, parentId: String, page: String) async throws -> ForumPostResponse {
        
        return try await apiClient.request(
            .getParentPost(buyerEmail: buyerEmail, parentId: parentId, page: page, pageSize: String(PAGE_SIZE)),
            responseType: ForumPostResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
        
    }
    
    func getCategoryPost(buyerEmail: String, categoryId: String, page: String) async throws -> ForumPostResponse {
        
        return try await apiClient.request(
            .getCategoryPost(buyerEmail: buyerEmail, categoryId: categoryId, page: page, pageSize: String(PAGE_SIZE)),
            responseType: ForumPostResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
        
    }
    
    func getDefaultPost(buyerEmail: String, page: String, mine: String) async throws -> ForumPostResponse {
        
        return try await apiClient.request(
            .getDefaultPost(buyerEmail: buyerEmail, page: page, pageSize: String(PAGE_SIZE), mine: mine),
            responseType: ForumPostResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
        
    }
    
    func getForumParent() async throws -> ForumParentResponse {
        
        return try await apiClient.request(
            .getForumParent(isActive: "1"),
            responseType: ForumParentResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
        
    }
    
    func getForumCategory(parentId: String) async throws -> ForumCategoryResponse {
        
        return try await apiClient.request(
            .getForumCategory(isActive: "1", parentId: parentId),
            responseType: ForumCategoryResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
        
    }
    
    func getComment(postId: String, buyerEmail: String, page: String) async throws -> ForumCommentResponse {
    
        return try await apiClient.request(
            .getComment(postId: postId, buyerEmail: buyerEmail, page: page, pageSize: String(PAGE_SIZE)),
            responseType: ForumCommentResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
        
    }
    
    func getAllComment(buyerEmail: String, page: String, mine: String) async throws -> ForumCommentResponse {
        return try await apiClient.request(
            .getAllComment(buyerEmail: buyerEmail, page: page, mine: mine, pageSize: String(PAGE_SIZE)),
            responseType: ForumCommentResponse.self,
            errorParser: { data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    func getReply(commentId: String, buyerEmail: String, page: String) async throws -> ForumReplyResponse {
        return try await apiClient.request(
            .getReply(commentId: commentId, buyerEmail: buyerEmail, page: page, pageSize: String(PAGE_SIZE)),
            responseType: ForumReplyResponse.self,
            errorParser: {data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    func getAllReply(buyerEmail: String, page: String, mine: String) async throws -> ForumReplyResponse {
        return try await apiClient.request(
            .getAllReply(buyerEmail: buyerEmail, page: page, mine: mine, pageSize: String(PAGE_SIZE)),
            responseType: ForumReplyResponse.self,
            errorParser: { data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    func initiateReport(initiateReportBody: InitiateReportBody) async throws -> InitiateReportResponse {
        return try await apiClient.request(
            .initiateReport(initiateReportBody: initiateReportBody),
            responseType: InitiateReportResponse.self,
            errorParser: { data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    func createReport(createReportBody: CreateReportBody) async throws -> GeneralResponse {
        return try await apiClient.request(
            .createReport(createReportBody: createReportBody),
            responseType: GeneralResponse.self,
            errorParser: { data in
                data.jsonString(forKey: "message") ?? "An error occured"
            }
        )
    }
    
    
    
    
}
