//
//  BaseGlobalCache.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/20.
//

import Foundation
import ESFrameworkBoots_M.ObjectManager
import TalkCommon
@objc public protocol BaseGlobalCacheDelegate {
    /// <summary>
    /// 自己的业务资料发生了变化（在触发此事件之前，已经更新了缓存中User的对应业务信息）。参数: key , info
    /// </summary>
    @objc(myBusinessInfoChanged:) optional func myBusinessInfoChanged(info: Dictionary<String, Data>) -> Void
    @objc optional func myBaseInfoChanged() -> Void
    @objc optional func myStatusChanged() -> Void
    
    /// <summary>
    /// 自己的业务资料发生了变化（在触发此事件之前，已经更新了缓存中User的对应业务信息）。参数: key , info
    /// </summary>
    @objc(myselfDeleted:) optional func myselfDeleted(operatorID: String) -> Void
    
    
    @objc(friendAdded:) optional func friendAdded(sourceUser:IOrayUser)
    @objc(addFriendSucceed:) optional func addFriendSucceed(sourceUser: IOrayUser)
    @objc(userRegistered:) optional func userRegistered(user: IOrayUser)
    @objc(userDeleted:) optional func userDeleted(user:IOrayUser)
    
    @objc(groupChanged:withChangeType:byOperator:targetUser:) optional func groupChanged(group: IOrayGroup, type: GroupChangedType, operatorId: String?, targetUserId: String?)
    
    /// <summary>
    /// 用户的业务资料发生了变化（在触发此事件之前，已经更新了缓存中User的对应业务信息）。
    /// </summary>
    @objc(userBusinessInfoChanged:changedInfo:) optional func userBusinessInfoChanged(userInfo:IOrayUser, changedInfo: Dictionary<String, Data>)
    
    @objc(userBaseInfoChanged:) optional func userBaseInfoChanged(user: IOrayUser)
    @objc(userStatusChanged:) optional func userStatusChanged(user:IOrayUser)
    @objc(friendRemoved:) optional func friendRemoved(friendUserId: String)
    
    @objc(unitCommentNameChanged:) optional func unitCommentNameChanged(unit:IOrayUnit)
    @objc(addFriendCatalog:) optional func addFriendCatalog(catalog:String)
    @objc(moveFriendCatalog:from:to:) optional func moveFriendCatalog(friendId: String, oldCatalog: String, newCatalog: String)
}

public class BaseGlobalCache_Swift<TUser: IOrayUser, TGroup: IOrayGroup> {
    //private var pageSize4LoadFriends?
    private var userManager: ObjectManager<NSString, TUser>? = nil
    private var groupManager: ObjectManager<NSString, TGroup>? = nil
    
    
}
