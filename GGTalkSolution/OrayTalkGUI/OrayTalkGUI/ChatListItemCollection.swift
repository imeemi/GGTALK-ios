//
//  ChatListItemCollection.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/7/25.
//

import Foundation
@objc public class ChatListItemCollection: NSEnumerator {
    @objc public private(set) var chatListItemArray: Array<ChatListItem>?
    private var tmpArray: Array<ChatListItem>?
    private var currentIndex: Int = -1
    private let listLock: NSLock = NSLock()
    private var owner: ChatListBox?
    @objc public init(owner: ChatListBox) {
        super.init()
        self.owner = owner
        chatListItemArray = Array()
    }
    
    @objc public var count: Int {
        get {
            var tmpCount = 0
            self.withLock(listLock, f: {
                tmpCount = chatListItemArray!.count
            })
            
            return tmpCount
        }
    }
    
    @objc(getChatListItemByName:) public func getChatListItemByName(catalogName: String) -> ChatListItem? {
        var result: ChatListItem? = nil
        
        self.withLock(listLock, f: {
            result = chatListItemArray!.first(where: {(it: ChatListItem) -> Bool in
                return it.text == catalogName
            })
        })
        
        return result
    }
    
    @objc override public var allObjects: [Any] {
        get {
            self.withLock(listLock, f: {
                tmpArray = Array(chatListItemArray!)
                //currentIndex = 0
            })
            
            return tmpArray!
        }
    }
    
    @objc override public func nextObject() -> Any? {
        var result: ChatListItem? = nil
        self.withLock(listLock, f: {
            if currentIndex == -1 {
                tmpArray = Array(chatListItemArray!)
                currentIndex += 1
                result = tmpArray![currentIndex]
            }
            else if currentIndex == tmpArray!.count - 1{
                currentIndex = -1
            }
            else {
                currentIndex += 1
                result = tmpArray![currentIndex]
            }
    
        })
        
        return result
    }
    
    public func copyTo(targetArray: inout Array<ChatListItem>, startIndex: UInt) {
        self.withLock(listLock, f: {
            if startIndex < chatListItemArray!.count - 1 {
                for i in startIndex ..< UInt(chatListItemArray!.count) {
                    targetArray.append(chatListItemArray![Int(i)])
                }
            }
        })
    }
    
    @objc(insertAtIndex:obj:) public func insertAtIndex(index: UInt, item: ChatListItem) {
        self.withLock(listLock, f: {
            
            if chatListItemArray!.contains(item) {
                chatListItemArray!.removeAll(where:{it in
                    return it == item
                })
            }
            
            item.ownerChatListBox = owner
            if index > self.chatListItemArray!.count - 1 {
                chatListItemArray!.append(item)
            }
            else {
                chatListItemArray!.insert(item, at: Int(index))
            }
            
        })
    }
    
    @objc(add:) public func add(item: ChatListItem) {
        self.withLock(listLock, f: {
            if !chatListItemArray!.contains(item) {
                item.ownerChatListBox = owner
                chatListItemArray!.append(item)
            }
        })
    }
    
    @objc(removeAtIndex:) public func removeAtIndex(index: UInt) {
        self.withLock(listLock, f: {
            if chatListItemArray!.count - 1 < index {
                return
            }
            
            chatListItemArray!.remove(at: Int(index))
        })
    }
    
    @objc(remove:) public func remove(item: ChatListItem) {
        self.withLock(listLock, f: {
            chatListItemArray!.removeAll(where: {it in
                return it == item
            })
        })
    }
    
    @objc(indexOf:) public func indexOf(item: ChatListItem) -> Int {
        var index: Int?
        self.withLock(listLock, f: {
            
            index = chatListItemArray!.firstIndex(where: {it in
                return it == item
            })
        })
        
        return index == nil ? -1 : index!
    }
    
    @objc(objectAtIndex:) public func objectAtIndex(index: Int) -> ChatListItem?{
        var result: ChatListItem? = nil
        self.withLock(listLock, f: {
            if index > -1 && index < chatListItemArray!.count {
                result = chatListItemArray![index]
            }
        })
        
        return result
    }
    @objc(sortUsingComparator:) public func sortUsingComparator(cmptr: compareChatListItemDelegate?) {
        self.withLock(listLock, f: {
            if cmptr != nil {
                chatListItemArray!.sort(by: cmptr!)
            }
            else {
                let sort = NSSortDescriptor(key: "self", ascending: false)
                chatListItemArray = ((chatListItemArray! as NSArray).sortedArray(using: [sort]) as! [ChatListItem])
            }
            
        })
    }
    
    @objc public func sort() {
        self.sortUsingComparator(cmptr: nil)
    }
    
    @objc(contains:) public func contains(item: ChatListItem) -> Bool {
        var result: Bool = false
        self.withLock(listLock, f: {
            result = chatListItemArray!.contains(item)
        })
        
        return result
    }
    
    @objc(addRange:) public func addRange(items: Array<ChatListItem>) {
        if items.count == 0 {
            return
        }
        
        self.withLock(listLock, f: {
            for it in items {
                if !chatListItemArray!.contains(it) {
                    it.ownerChatListBox = owner
                    chatListItemArray!.append(it)
                }
            }
        })
    }
    
    @objc public func clear() {
        self.withLock(listLock, f: {
            chatListItemArray!.removeAll()
        })
    }
}
