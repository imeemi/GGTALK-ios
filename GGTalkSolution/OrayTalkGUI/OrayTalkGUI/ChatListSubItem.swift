//
//  ChatListSubItem.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/7/23.
//

import Foundation
import TalkBase

@objc public class ChatListSubItem: NSObject {
    @objc public static let FIELD_NAME_NICKNAME: String = "nickName"
    @objc public static let FIELD_NAME_IPADDRESS: String = "IPAddress"
    @objc public static let FIELD_NAME_DISPLAYNAME: String = "displayName"
    @objc public static let FIELD_NAME_ID: String = "ID"
    @objc public static let FIELD_NAME_PERSONALMSG = "personalMsg"
    @objc public var nickname: String? = ""
    @objc public var isTwinkle: Bool = false
    @objc public var isVip: Bool = false
    @objc public var chatStatus: ChatItemUserStatus = .Online
    @objc public var headImage: UIImage?
    @objc public var IPAddress: String? = ""
    @objc public var tag: AnyObject?
    @objc public var displayName: String? = ""
    @objc public var ownerListItem: ChatListItem?
    @objc public var platformType: PlatformType = .iPhone
    @objc public var isTwinkleHide: Bool = false
    @objc public var ID: String? = ""
    @objc public var lastWords: String?
    @objc public var personalMsg: String? = ""
    @objc public var latestChatTime: Date?
    @objc public var unreadCount: UInt = 0
    @objc(initByNickname:withDisplayName:withPersonalMsg:withChatStatus:onPlatform:withHeadImage:withVipIndicator:withID:) public init(nickname: String?, displayName: String?, personalMsg: String?, chatStatus:ChatItemUserStatus, platformType: PlatformType, headImage: UIImage?, vipFlg: Bool, unitId: String?) {
        super.init()
        self.nickname = nickname
        self.displayName = displayName
        self.personalMsg = personalMsg
        self.chatStatus = chatStatus
        self.platformType = platformType
        self.headImage = headImage
        self.isVip = vipFlg
        self.ID = unitId
    }
    
    @objc(initByNickname:withDisplayName:withPersonalMsg:withChatStatus:withHeadImage:withID:) public convenience init(nickname: String?, displayName: String, personalMsg: String, chatStatus: ChatItemUserStatus, headImage: UIImage?, unitId: String?) {
        self.init(nickname: nickname, displayName: displayName, personalMsg: personalMsg, chatStatus: chatStatus, platformType: .iPhone, headImage: headImage, vipFlg: false, unitId: unitId)
    }
    
    @objc(initByNickname:withDisplayName:withPersonalMsg:withChatStatus:onPlatform:withHeadImage:withID:) public convenience init(nickname: String?, displayName: String?, personalMsg: String?, chatStatus: ChatItemUserStatus, platformType: PlatformType, headImage: UIImage?, unitId: String?) {
        self.init(nickname: nickname, displayName: displayName, personalMsg: personalMsg, chatStatus: chatStatus, platformType: platformType, headImage: headImage, vipFlg: false, unitId: unitId)
    }
    
    @objc(initByNickname:withDisplayName:withPersonalMsg:withChatStatus:onPlatform:withHeadImage:withVipIndicator:) public convenience init(nickname: String?, displayName: String?, personalMsg: String?, chatStatus: ChatItemUserStatus, platformType: PlatformType, headImage: UIImage?, vipFlg: Bool) {
        self.init(nickname: nickname, displayName: displayName, personalMsg: personalMsg, chatStatus: chatStatus, platformType: platformType, headImage: nil, vipFlg: vipFlg, unitId: "")
    }
    @objc(initByNickname:withDisplayName:withPersonalMsg:withChatStatus:withHeadImage:) public convenience init(nickname: String?, displayName: String?, personalMsg: String?, chatStatus: ChatItemUserStatus, headImage: UIImage?) {
        self.init(nickname: nickname, displayName: displayName, personalMsg: personalMsg, chatStatus: chatStatus, platformType: .iPhone, headImage: headImage, vipFlg: false)
    }
    @objc(initByNickname:withDisplayName:withPersonalMsg:) public convenience init(nickname: String?, displayName: String?, personalMsg: String?) {
        self.init(nickname: nickname, displayName: displayName, personalMsg: personalMsg, chatStatus: .QMe, platformType: .iPhone, headImage: nil, unitId: "")
    }
    @objc(initByNickname:withDisplayName:withPersonalMsg:withChatStatus:) public convenience init(nickname: String?, displayName: String?, personalMsg: String?, chatStatus: ChatItemUserStatus) {
        self.init(nickname: nickname, displayName: displayName, personalMsg: personalMsg, chatStatus: chatStatus, headImage: nil)
    }
    @objc(initByNickname:withChatStatus:) public convenience init(nickname: String?, chatStatus: ChatItemUserStatus) {
        self.init(nickname: nickname, displayName: "", personalMsg: "", chatStatus: chatStatus, headImage: nil)
    }
    
    @objc(initByNickname:withDisplayName:) public convenience init(nickname: String?, displayName: String?) {
        self.init(nickname: nickname, displayName: displayName, personalMsg: "")
    }
    
    @objc(initByNickname:) public convenience init(nickname: String?) {
        self.init(nickname: nickname, chatStatus: .QMe)
    }
    @objc public convenience override init() {
        self.init(nickname: "")
    }
    
    @objc(compare:) public func compare(obj: ChatListSubItem) -> ComparisonResult {
        return NSNumber(value: self.chatStatus.rawValue).compare(NSNumber(value: obj.chatStatus.rawValue))
    }
}
