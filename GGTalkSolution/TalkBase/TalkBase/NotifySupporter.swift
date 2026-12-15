//
//  OrayNotifySupporter.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/30.
//

import Foundation

@objc public class NotifySupporter: NSObject, INotifySupporter {
    private var clientGlobalCache: ClientGlobalCache<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>?
    private var resourceCenter: ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>?
   
    @objc(initWithCache:withResourceCenter:) public init(clientGlobalCache: ClientGlobalCache<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>, resourceCenter: ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>) {
        self.clientGlobalCache = clientGlobalCache
        self.resourceCenter = resourceCenter
    }
    
    @objc(getFriendNameById:) public func getFriendNameById(friendId: String) -> String {
        let user: IOrayUser = clientGlobalCache!.getUserByID(friendId)!
        return user.name;
    }
    
    @objc(getGroupNameById:)public func getGroupNameById(groupId: String) -> String {
        let group: IOrayGroup = clientGlobalCache!.getGroupByID(groupId)!
        return group.name;
    }
    
    @objc(getOrgNameById:)public func getOrgNameById(orgId: String) -> String {
        return clientGlobalCache!.organizationManager.getOrgName(byID: orgId)
    }
    
    @objc(playAudioAsyn)public func playAudioAsyn() {
        GlobalResourceManager.playNotificationAsync()
    }
    
    @objc(needShowChat4User:)public func needShowChat4User(userId: String) -> Bool {
        return resourceCenter!.chatViewController.getExistedControllerByUnitID(unitId: userId) != nil
    }
    
    @objc(needTwinkle4Group:)public func needTwinkle4Group(groupId: String) -> Bool {
        
        return resourceCenter!.chatViewController.getExistedControllerByUnitID(unitId: groupId) != nil
    }
    
    @objc(needTwinkle4Org:)public func needTwinkle4Org(orgId: String) -> Bool {
        return resourceCenter!.chatViewController.getExistedControllerByUnitID(unitId: orgId) != nil
    }
    
    @objc(needTwinkle4AddFriend)public func needTwinkle4AddFriend() -> Bool {
        return resourceCenter!.chatViewController.getAddFriendRequestListViewController() != nil
    }
    
    @objc(needTwinkle4AddGroup)public func needTwinkle4AddGroup() -> Bool {
        return resourceCenter!.chatViewController.getAddGroupRequestListViewController() != nil
    }
    
    
}

