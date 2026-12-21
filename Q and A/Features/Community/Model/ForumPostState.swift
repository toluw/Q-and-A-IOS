//
//  ForumPostState.swift
//  Q and A
//
//  Created by GIGL-PC on 07/12/2026.
//

import Foundation

struct ForumPostState{
    
    var showOptionSheet = false
       
       var showBlockedLoader = false
       
       var requestFocus = false
       
       var items: [ForumPost] = []

       var currentPage: Int = 0
       var totalPages: Int = 1

       // Initial load / pull-to-refresh
       var isLoading: Bool = false
       var hasLoadedPosts: Bool = false
       var errorMessage: String? = nil
       
       var isEdit: Bool = false
       var content:String = ""
       
       var responseMessage: ToastData? = nil

       // Load-more (next page) — kept separate so a load-more failure
       // never blanks out the list the user already sees.
       var isLoadingMore: Bool = false
       var loadMoreErrorMessage: String? = nil

       var hasMorePages: Bool {
           currentPage < totalPages
       }
    
       var forumParentList: [ForumParent] = []
      var forumCategoryList: [ForumCategory] = []

       var isEmpty: Bool {
           items.isEmpty && !isLoading && errorMessage == nil
       }

    
}
