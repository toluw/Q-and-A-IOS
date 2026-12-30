//
//  MainRoute.swift
//  Q and A
//
//  Created by GIGL-PC on 26/03/2026.
//

import Foundation

enum MainRoute: Hashable{
    
    case none
    case mainCommunityScreen
    case forgotPasswordScreen
    case confirmOtpScreen(otp: String, email: String)
    case changePassword(email: String)
    case parentCatScreen(title: String, cbcId: String, level: String, isMock: String, hasOffer: Bool, offerType: String, offerId: String)
    case examSubCatScreen
    case examCatScreen
    case mockDescriptionScreen
    case examDescriptionScreen
    case cbtPaymentScreen
    case examPracticeScreen
    case cbtCartScreen
    case examLoaderScreen
    case paystackPaymentScreen(authorizationUrl: String, accessCode: String, reference: String)
    case examSceen
    case resultScreen(examResultData: ExamResultData)
    case fanQuizResultScreen(examId: String?, examResultData: ExamResultData?)
    case multipleResultScreen
    case mockExamResultScreen(mockId: String, mockExamResult: MockExamResult?)
    case passageScreen(passage: String, passageImage: String?, passageBook: String?, passageVideo: String?, pdfFile: String)
    case reviewExamScreen(examId: String)
    case aiCbtScreen(content: String)
    case reviewExplanationScreen(liveExam: LiveExam, isViewSolution: Bool, examId: String)
    case youtubePlayerScreen(videoURLString: String)
    case pdfReaderScreen(fileUrl: URL)
    case pdfLoaderScreen(remoteURL: URL)
    case studyNoteScreen(title: String, passage: String, passageImage: String?, passageBook: String?, passageVideo: String?)
    case cbtPostScreen(examId: String, liveExam: LiveExam?)
    case commentScreen(post: Post?, postId: String, showKeyPad: Bool)
    case forumParentScreen(forumParent: ForumParent)
    case forumCategoryScreen(forumParent: ForumParent, forumCategory: ForumCategory)
    case replyScreen(comment: Comment?, commentId: String, showKeyPad: Bool)
    case webviewScreen(url: URL)
    case cbtHistoryScreen
    case userPaymentScreen
    case paymentDetailsScreen(payment: Payment)
    case aboutScreen
    case bundleCheckoutScreen
    case marketPlaceProductScreen(price: Int)
    case bundlePaymentScreen
    case updateAccountScreen
    case portalScreen
    case earningsCbtScreen
    case earningsAgencyScreen
    case paymentRecievedAgency
    case paymentRecievedCbt
    case createPostScreen(forumParent: ForumParent?, forumCategory: ForumCategory?)
    case reportScreen(reportType: ReportType)
    case editPostScreen(post: Post)
    case profileScreen
    case editPhoneNumberScreen(phoneNumber: String)
    case editCommentScreen(comment: Comment)
    case editReply(reply: Reply)
    case youtubePostScreen(youtubePost: YoutubePost)
}
