//
//  NoneChatViewController.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/31.
//

import Foundation
@objc public protocol NoneChatViewControllerDelegate {
    @objc(friendInfoChanged:) optional func friendInfoChanged(user: IOrayUser);
    @objc(groupChanged:) optional func groupChanged(group: IOrayGroup)
}

@objc public class NoneChatViewControllerCache: NSObject {
    private static var childViewControllerCache: Array<NoneChatViewControllerDelegate> = Array()
    private static var childViewControllerCacheLock: NSLock = NSLock()
    @objc(addChildViewController:) public static func addChildViewController(viewController: NoneChatViewControllerDelegate) {
        NoneChatViewControllerCache.withStaticLock(childViewControllerCacheLock, f: {
            childViewControllerCache.append(viewController)
        })
    }
    
    @objc(removeChildViewController:) public static func removeChildViewController(viewController: NoneChatViewControllerDelegate) {
        NoneChatViewControllerCache.withStaticLock(childViewControllerCacheLock, f: {
            childViewControllerCache.removeAll(where: { it in
                return it === viewController
            })
        })
    }
    
    @objc(friendInfoChanged:) public static func friendInfoChanged(user: IOrayUser) {
        NoneChatViewControllerCache.withStaticLock(childViewControllerCacheLock, f: {
            childViewControllerCache.forEach({it in
                it.friendInfoChanged?(user: user)
            })
        })
    }
    
    
}
