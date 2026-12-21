//
//  NotificationPrimerReason.swift
//  Q and A
//
//  Created by GIGL-PC on 01/09/2026.
//

import Foundation

/// Each case represents one place in the app where we ask a user to opt in to
/// push notifications, right after an action that makes the value obvious.
/// Add new cases here as new scenarios come up — everything else (dialog,
/// request flow) is driven off this.
enum NotificationPrimerReason: String, Identifiable {
    case newPost
    case newComment
    case portal
    case community

    var id: String { rawValue }

    var title: String {
        switch self {
        case .newPost:
            return "Get notified about comments"
        case .newComment:
            return "Get notified about replies"
        case .portal:
            return "Get notified about earnings"
        case .community:
            return "Get notified about community updates"
        }
    }

    var message: String {
        switch self {
        case .newPost:
            return "Turn on notifications to know as soon as someone comments on your post."
        case .newComment:
            return "Turn on notifications to know as soon as someone replies to your comment."
        case .portal:
            return "Turn on notifications to know as soon as you receive a new payment."
        case .community:
            return "Turn on notifications to stay updated on new posts, discussions, and replies in the community."
        }
    }

    /// Button label offering to enable — kept per-case in case copy needs to diverge later.
    var confirmActionTitle: String {
        "Turn On"
    }
}
