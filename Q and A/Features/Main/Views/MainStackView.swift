//
//  MainStackView.swift
//  Q and A
//
//  Created by GIGL-PC on 29/01/2026.
//

import SwiftUI

struct MainStackView: View {
    
    @StateObject private var navVM = MainNavViewModel()
    @StateObject private var cbtViewModel = CbtViewModel()
    @StateObject private var paymentViewModel = PaymentViewModel()
    @EnvironmentObject private var router: PushNotificationRouter
    @EnvironmentObject private var notificationManager: NotificationManager
    
    
    var body: some View {
        //  Text("Main Stack")
        Group {
            if #available(iOS 16.0, *), !AppCompatibility.forceIOS15 {
                NavigationStack(path: $navVM.path) {
                    MainScreen(navVm: navVM, cbtViewModel: cbtViewModel)
                        .navigationDestination(for: MainRoute.self) { route in
                            destinationView(for: route)
                        }
                }
            } else {
                NavigationView {
                    legacyNavigationLevel(depth: 0)
                }
                .navigationViewStyle(.stack)
            }
        }
        .environmentObject(navVM)
        .environmentObject(cbtViewModel)
        .onCompatibleChange(of: navVM.path) { _, newPath in
            navVM.updateActiveRoute()
        }
        .onCompatibleChange(of: router.pendingDestination, initial: true) { _, destination in
            guard destination != .none else { return }
            navVM.path.append(destination)
            router.consumeDestination()
        }
        .notificationPrimer()
    }
    
    
    // Each active link owns one level of the route array, so back gestures and
    // programmatic pops update the same model on iOS 15.
    private func legacyNavigationLevel(depth: Int) -> AnyView {
        AnyView(
            Group {
                if depth == 0 {
                    MainScreen(navVm: navVM, cbtViewModel: cbtViewModel)
                } else if navVM.path.indices.contains(depth - 1) {
                    destinationView(for: navVM.path[depth - 1])
                }
            }
            .background(
                NavigationLink(isActive: Binding(
                    get: { navVM.path.count > depth },
                    set: { active in
                        if !active && navVM.path.count > depth {
                            navVM.path.removeLast(navVM.path.count - depth)
                        }
                    }
                )) {
                    if navVM.path.count > depth {
                        legacyNavigationLevel(depth: depth + 1)
                    }
                } label: {
                    EmptyView()
                }
                .hidden()
            )
        )
    }

    @ViewBuilder
    private func destinationView(for route: MainRoute) -> some View{
        switch route{
        
        case .mainCommunityScreen : MainCommunityScreen(navVm: navVM)
            
            
        case .forgotPasswordScreen: ForgotPasswordScreen(navVm: navVM)
        
        case .confirmOtpScreen(otp: let otp, email: let email): ConfirmOtpScreen(otp: otp,email:email, navVm: navVM)
           
        case .changePassword(email: let email): ChangePasswordScreen(email: email, navVm: navVM)
        case .parentCatScreen(title: let title, cbcId: let cbcId, level: let level, isMock: let isMock, let hasOffer, let offerType, let offerId):
            ParentCatScreen(title: title, cbcId: cbcId, level: level, isMock: isMock, hasOffer: hasOffer, offerType: offerType, offerId: offerId ,navVm: navVM, cbtViewModel: cbtViewModel)
        case .examSubCatScreen:
             ExamSubCatScreen(navVm: navVM, cbtViewModel: cbtViewModel, paymentViewModel: paymentViewModel)
        case .examCatScreen:
             ExamCatScreen(navVm: navVM, cbtViewModel: cbtViewModel, paymentViewModel: paymentViewModel)
        case .mockDescriptionScreen:
             MockDescriptionScreen()
        case .examDescriptionScreen:
             ExamDescriptionScreen(navVm: navVM, cbtViewModel: cbtViewModel)
        case .cbtPaymentScreen:
            CbtPaymentScreen(navVm: navVM, cbtViewModel: cbtViewModel, paymentViewModel: paymentViewModel)
        case .examPracticeScreen:
            ExamPracticeScreen(navVm: navVM, cbtViewModel: cbtViewModel)
        case .cbtCartScreen:
            CbtCartScreen(navVm: navVM, cbtViewModel: cbtViewModel, paymentViewModel: paymentViewModel)
        case .paystackPaymentScreen(authorizationUrl: let authorizationUrl, accessCode: let accessCode, reference: let reference):
            PaystackPaymentScreen(authorizationUrl: authorizationUrl, reference: reference, paymentViewModel: paymentViewModel, navVm: navVM)
        case .examLoaderScreen:
            ExamLoaderScreen(navVm: navVM)
        case .examSceen:
            ExamScreen(navVm: navVM, cbtViewModel: cbtViewModel)
        case .resultScreen(examResultData: let examResultData):
            ResultScreen(navVm: navVM, cbtViewModel: cbtViewModel, examResultData: examResultData)
        case .fanQuizResultScreen(examId: let examId, examResultData: let examResultData):
            FanQuizResultScreen(navVm: navVM, cbtViewModel: cbtViewModel, examId: examId, examResultData: examResultData)
        case .multipleResultScreen:
            MultipleResultScreen(navVm: navVM, cbtViewModel: cbtViewModel)
        case .mockExamResultScreen(mockId: let mockId, mockExamResult: let mockExamResult):
            MockExamResultScreen(navVm: navVM, cbtViewModel: cbtViewModel, mockId: mockId, mockExamResult: mockExamResult)
        case .passageScreen(passage: let passage, passageImage: let passageImage, passageBook: let passageBook, passageVideo: let passageVideo, pdfFile: let pdfFile):
            PassageScreen(passage: passage, passageImage: passageImage, passageBook: passageBook, passageVideo: passageVideo, pdfFile: pdfFile, navVm: navVM)
        case .reviewExamScreen(examId: let examId):
            ReviewExamScreen(navVm: navVM, cbtViewModel: cbtViewModel, examId: examId)
        case .aiCbtScreen(content: let content):
            AiCbtScreen(content: content)
        case .reviewExplanationScreen(liveExam: let liveExam, isViewSolution: let isViewSolution, examId: let examId):
            ReviewExplanationScreen(liveExam: liveExam, isViewSolution: isViewSolution, examId: examId, navVm: navVM)
        case .youtubePlayerScreen(videoURLString: let videoURLString):
            YoutubePlayerScreen(videoURLString: videoURLString)
        case .pdfReaderScreen(fileUrl: let fileUrl):
            PdfReaderScreen(fileUrl: fileUrl)
        case .pdfLoaderScreen(remoteURL: let remoteURL):
            PdfLoaderScreen(remoteURL: remoteURL, navVm: navVM)
        case .studyNoteScreen(title: let title, passage: let passage, passageImage: let passageImage, passageBook: let passageBook, passageVideo: let passageVideo):
            StudyNoteScreen(title: title, passage: passage, passageImage: passageImage, passageBook: passageBook, passageVideo: passageVideo, navVm: navVM)
        case .cbtPostScreen(examId: let examId, liveExam: let liveExam):
            CbtPostScreen(navVm: navVM, examId: examId, liveExam: liveExam)
        case .commentScreen(post: let post, postId: let postId, showKeyPad: let showKeyPad):
            CommentScreen(post: post, postId: postId, showKeyPad: showKeyPad, navVm: navVM)
        case .replyScreen(comment: let comment, commentId: let commentId, showKeyPad: let showKeyPad):
            ReplyScreen(comment: comment, commentId: commentId, showKeyPad: showKeyPad, navVm: navVM)
        case .webviewScreen(url: let url):
            WebViewScreen(url: url)
        case .cbtHistoryScreen:
            CbtHistoryScreen(navVm: navVM)
        case .userPaymentScreen:
            UserPaymentScreen(navVm: navVM)
        case .paymentDetailsScreen(payment: let payment):
            PaymentDetailsScreen(payment: payment)
        case .aboutScreen:
            AboutScreen()
        case .marketPlaceProductScreen(price: let price):
            MarketplaceProductScreen(price: price, paymentViewModel: paymentViewModel, navVm: navVM)
        case .none:
            EmptyView()
        
        case .bundleCheckoutScreen:
            BundleCheckoutScreen(cbtViewModel: cbtViewModel, navVm: navVM, paymentViewModel: paymentViewModel)
        case .bundlePaymentScreen:
            BundlePaymentScreen(navVm: navVM, cbtViewModel: cbtViewModel, paymentViewModel: paymentViewModel)
        case .updateAccountScreen:
            UpdateAccountScreen()
        case .portalScreen:
            PortalScreen(navVm: navVM)
        case .earningsCbtScreen:
            EarningsCbtScreen(navVm: navVM)
        case .earningsAgencyScreen:
            EarningsAgencyScreen(navVm: navVM)
        case .paymentRecievedAgency:
            PaymentRecievedAgencyScreen(navVm: navVM)
        case .paymentRecievedCbt:
            PaymentReceivedCbtScreen(navVm: navVM)
        case .forumParentScreen(forumParent: let forumParent):
            ParentForumScreen(forumParent: forumParent, navVm: navVM)
        case .forumCategoryScreen(forumParent: let forumParent, forumCategory: let forumCategory):
            CategoryForumScreen(forumParent: forumParent, forumCategory: forumCategory, navVm: navVM)
            
        case .createPostScreen(forumParent: let forumParent, forumCategory: let forumCategory):
            CreatePostScreen(forumParent: forumParent, forumCategory: forumCategory, navVm: navVM)
        case .reportScreen(reportType: let reportType):
            ReportScreen(reportType: reportType, navVm: navVM)
        case .editPostScreen(post: let post):
            EditPostScreen(post: post, navVm: navVM)
        case .profileScreen:
            ProfileScreen(navVm: navVM)
        case .editPhoneNumberScreen(phoneNumber: let phoneNumber):
            EditPhoneNumberScreen(phoneNumber: phoneNumber, navVm: navVM)
        case .editCommentScreen(comment: let comment):
            EditCommentScreen(comment: comment, navVm: navVM)
        case .editReply(reply: let reply):
            EditReplyScreen(reply: reply, navVm: navVM)
        case .youtubePostScreen(youtubePost: let youtubePost):
            YoutubePostScreen(youtubePost: youtubePost)
        }
        
    }
    
}

#Preview {
    MainStackView()
}
