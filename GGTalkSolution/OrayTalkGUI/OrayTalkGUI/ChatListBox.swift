//
//  ChatListBox.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/7/25.
//

import Foundation
@objc public class ChatListBox: NSObject {
    
    @objc public private(set) var items: ChatListItemCollection?
    @objc public var friendsMobile: Bool = false
    @objc public var showNicename: Bool = false
    @objc public var tag: AnyObject? = nil
    @objc public var selectSubItem: ChatListSubItem?
    private let lock: NSLock = NSLock()
    @objc public override init() {
        super.init()
        items = ChatListItemCollection(owner: self)
    }
    
    @objc(removeSubItemsByID:) @discardableResult public func removeSubItemsById(unitId: String) -> Array<Int> {
        var list: Array<Int> = Array()
        self.withLock(lock, f: {
           // let predicate: NSPredicate = NSPredicate(format: "%K == %@", ChatListSubItem.FIELD_NAME_ID, unitId)
            for it in items! {
                let convertIt: ChatListItem = it as! ChatListItem
                
                let result: ChatListSubItem? = convertIt.subItems!.subItemsList!.first(where: {ii in
                    return ii.ID == unitId
                })
                
                if result != nil  {
                    list.append(convertIt.subItems!.indexOfWithItem(subItem: result!))
                    convertIt.subItems!.removeItem(subItem: result!)
                }
            }
        })
        return list
    }
    
    @objc(getSubItemsByText:) public func getSubItemsByText(text: String)-> Array<ChatListSubItem> {
        var result: Array<ChatListSubItem> = Array()
        self.withLock(lock, f: {
            for it in self.items! {
                let convertIt: ChatListItem = it as! ChatListItem
                let query: Array<ChatListSubItem> = convertIt.subItems!.subItemsList!.filter({param in
                    return param.personalMsg!.contains(text) || text.contains(param.personalMsg!)
                })
                result.append(contentsOf: query)
            }
        })
        return result
    }
    @objc(getSubItemsByNicName:)public func getSubItemsByNicName(nickname: String) -> Array<ChatListSubItem> {
        var result: Array<ChatListSubItem> = Array()
        self.withLock(lock, f: {
            for case let it as ChatListItem in self.items! {
                let query: Array<ChatListSubItem> = it.subItems!.subItemsList!.filter({param in
                    return param.nickname!.contains(nickname) || nickname.contains(param.nickname!)
                })
                result.append(contentsOf:query)
            }
        })
        return result
    }
    
    @objc(getSubItemsByIP:)public func getSubItemsByIP(ipAddress: String)->Array<ChatListSubItem> {
        var result: Array<ChatListSubItem> = Array()
        
        self.withLock(lock, f: {
            for case let it as ChatListItem in self.items!{
                let query: Array<ChatListSubItem> = it.subItems!.subItemsList!.filter({param in
                    return param.IPAddress!.contains(ipAddress) || ipAddress.contains(param.IPAddress!)
                })
                result.append(contentsOf: query)
            }
        })
        
        return result
    }
    @objc(getSubItemsById:)public func getSubItemsById(unitId: String)->Array<ChatListSubItem>  {
        var result: Array<ChatListSubItem> = Array()
        
        self.withLock(lock, f: {
            for case let it as ChatListItem in self.items!{
                let query: Array<ChatListSubItem> = it.subItems!.subItemsList!.filter({param in
                    return param.ID! == unitId
                    
                })
                result.append(contentsOf: query)
            }
        })
        
        return result
    }
    @objc(getSubItemsByDisplayName:)public func getSubItemsByDisplayName(displayName: String)->Array<ChatListSubItem> {
        var result: Array<ChatListSubItem> = Array()
        
        self.withLock(lock, f: {
            for case let it as ChatListItem in self.items!{
                let query: Array<ChatListSubItem> = it.subItems!.subItemsList!.filter({param in
                    return param.displayName!.contains(displayName) || displayName.contains(param.displayName!)
                })
                result.append(contentsOf: query)
            }
        })
        
        return result
    }
}
