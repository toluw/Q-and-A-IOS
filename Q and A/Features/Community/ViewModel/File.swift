//
//  File.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//


 private let service: CommunityServiceProtocol
    
    var forumPost: ForumPost? = nil
    
    
    init(service: CommunityServiceProtocol = CommunityService()) {
        self.service = service
    }
    