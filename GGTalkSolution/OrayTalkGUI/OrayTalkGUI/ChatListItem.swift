//
//  ChatListItem.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/7/25.
//

import Foundation
public typealias compareDelegate = (_ item: ChatListItem)-> ComparisonResult
public typealias compareChatListItemDelegate = (_ item1: ChatListItem, _ item2: ChatListItem) -> Bool
public typealias compareChatListSubItemDelegate = (_ item1: ChatListSubItem, _ item2: ChatListSubItem) -> Bool


@objc public enum TabItemsOrders: Int {
    case RECENT_CHAT_TAB_INDEX = 0
    case ORGANIZATION_TAB_INDEX = 1
    case MY_FRIENDS_TAB_INDEX = 2
    case MY_GROUP_TAB_INDEX = 3
    case MY_SETTING_TAB_INDEX = 4
}

@objc public class ChatListItem: NSObject, NSCopying {
    @objc public var text: String?
    @objc public var isOpen: Bool = false
    @objc public var twinkleSubItemNumber: Int = 0
    @objc public var isTwinkleHide: Bool = false
    @objc public var subItems: ChatListSubItemCollection?
    @objc public var ownerChatListBox: ChatListBox?
    
    @objc public func compare(other: ChatListItem) -> ComparisonResult {
        return self.text!.compare(other.text!)
    }
    
    
    public func copy(with zone: NSZone? = nil) -> Any {
        let item: ChatListItem = type(of: self).init(currentUserId: self.subItems!.currentUserId!)
        item.isOpen = self.isOpen
        item.subItems = self.subItems?.copy() as? ChatListSubItemCollection
        item.isTwinkleHide = self.isTwinkleHide
        item.text = self.text
        item.twinkleSubItemNumber = self.twinkleSubItemNumber
        return item
    }
    
    @objc(initWithCurrentUserId:) public required init(currentUserId: String) {
        super.init()
        self.subItems = ChatListSubItemCollection(owner: self, currentUserId: currentUserId)
    }
    
    @objc(initWithText:openIndicator:withSubItemsList:currentUserId:) public init(text: String?, openFlag: Bool, subItemsList: Array<ChatListSubItem>?, currentUserId: String) {
        super.init()
        self.isOpen = openFlag
        self.text = text
        self.subItems = ChatListSubItemCollection(owner: self, currentUserId: currentUserId)
        if subItemsList != nil && subItemsList!.count > 0 {
            if subItemsList != nil && subItemsList!.count > 0 {
                self.subItems!.addRange(subItems: subItemsList!)
            }
        }
    }
    
    @objc(initWithText:withSubItemsList:currentUserId:) public convenience init(text: String?, subItemsList: Array<ChatListSubItem>?, currentUserId: String) {
        self.init(text: text, openFlag: false, subItemsList: subItemsList, currentUserId: currentUserId)
    }
    
    @objc(initWithText:openIndicator:currentUserId:) public convenience init(text: String?, openFlag: Bool, currentUserId: String) {
        self.init(text: text, openFlag: openFlag, subItemsList: nil, currentUserId: currentUserId)
    }
    
    @objc(initWithSubItemsArray:currentUserId:) public convenience init(subItemsList: Array<ChatListSubItem>, currentUserId: String) {
        self.init(text: "", openFlag: false, subItemsList: subItemsList, currentUserId: currentUserId)
    }
    
    @objc(initWithText:currentUserId:) public convenience init(text: String, currentUserId: String) {
        self.init(text: text, openFlag: false, subItemsList: nil, currentUserId: currentUserId)
    }
   
}
