//
//  ListViewNotifyDelegate.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/30.
//

import Foundation
import TalkCommon
@objc public protocol ListViewNotifyDelegate {
    @objc(unhandleMessageOccuredWithUnit:speaker:chatRecordMsg:unreadCount:) optional func unhandleMessageOccuredWithUnit(unit:IOrayUnit, speaker:IOrayUser, chatRecordMsg:ChatBoxContent, unreadCount:UInt)
    //@objc(unhandleMessageOccuredWithID:speakerId:unitType:snapchatRecordMsg:unreadCount:) optional func unhandleMessageOccuredWithID(unitID: String, speakerId:String, unitType:OrayUnitType, snapchatRecordMsg:SnapChatMessageBoxContent, unreadCount:UInt)
    @objc(unhandleAddFriendRequestOccuredWithId:unreadCount:) optional func unhandleAddFriendRequestOccuredWithId(requesterId: String, unreadCount:UInt)
    @objc(unhandleFriendAddNotify:addedFriend:totalUnread:) optional func unhandleFriendAddNotify(friendId: String, addedFriend:IOrayUser, totalUnread:UInt)
    @objc(unhandleGroupAddNotify:group:totalUnread:) optional func unhandleGroupAddNotify(requesterId: String, groupId:String, totalUnread:UInt)
    @objc(unhandleMessagePickedOutWithUserID:unitType:) optional func unhandleMessagePickedOutWithUserID(userID:String, unitType:OrayUnitType)
    @objc(lastwordChangedWithSpeaker:audience:withLastWords:) optional func lastwordChangedWithSpeaker(speaker:IOrayUser, audience:IOrayUnit, lastWordsRecord: LastWordsRecord)
    @objc(addFriendRequestPageResponsedWithList:total:) optional func addFriendRequestPageResponsedWithList(requestList: Array<AddFriendRequest>, totalCount: UInt)
    @objc(addGroupRequestPageResponseWithList:total:) optional func addGroupRequestPageResponseWithList(requestList:Array<AddGroupRequest>, totalCount: UInt)
    
}


