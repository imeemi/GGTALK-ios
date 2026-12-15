//
//  RecentListBox.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/21.
//

import Foundation
import TalkBase
import RATreeView
@objc public protocol RecentListBoxDelegate {
    @objc(rowOfUnitTouchedWithItemForRecentBoxList:unread:) optional func rowOfUnitTouchedWithItemForRecentBoxList(unit: IOrayTalkUnit, unreadOfUnit: UInt)
}
@objc public protocol RecentListBoxOperationDelegate {
    @objc(deleteRecentChatItem:) optional func deleteRecentChatItem(chatItem: ChatListSubItem)
}
@objc public class RecentListBox: OrayTalkTreeViewBaseComponent {
    @objc public weak var recentListBoxDelegate: RecentListBoxDelegate?
    @objc public weak var recentListBoxOperationDelegate: RecentListBoxOperationDelegate?
    private let semaphore: DispatchSemaphore = DispatchSemaphore(value: 1)
    private let chatListBox: ChatListBox = ChatListBox()
    private var currentUser: IOrayTalkUser?
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    public func treeView(_ treeView: RATreeView, titleForDeleteConfirmationButtonForRowForItem item: Any) -> String {
        return "删除"
    }
    
    @objc(winitWithCurrentUser:) public init(currentUser: IOrayTalkUser) {
        super.init(frame: CGRect(), style: RATreeViewStylePlain)
        self.currentUser = currentUser
        self.chatListBox.items!.add(item: ChatListItem(currentUserId: self.currentUser!.ID))
        self.dataSource = self
        self.delegate = self
        let view: UIView = UIView()
        view.backgroundColor = .clear
        self.treeHeaderView = view
    }
    public func treeView(_ treeView: RATreeView, commit editingStyle: UITableViewCell.EditingStyle, forRowForItem item: Any) {
        if editingStyle == .delete {
            self.recentListBoxOperationDelegate?.deleteRecentChatItem?(chatItem: item as! ChatListSubItem)
        }
    }
    private func getUnreadCountByUnit(_ unit: IOrayTalkUnit) ->UInt {
        let items: Array<ChatListSubItem> = self.chatListBox.getSubItemsById(unitId: unit.ID)
        if items.count > 0 {
            let subItem: ChatListSubItem = items[0]
            return subItem.unreadCount
        }
        return 0
    }
    public func treeView(_ treeView: RATreeView, didSelectRowForItem item: Any) {
        let listItem: ChatListSubItem = item as! ChatListSubItem
        let unit: IOrayTalkUnit = listItem.tag as! IOrayTalkUnit
        DispatchQueue.global(qos: .default).async {
            self.recentListBoxDelegate?.rowOfUnitTouchedWithItemForRecentBoxList?(unit: unit, unreadOfUnit: self.getUnreadCountByUnit(unit))
        }
    }
    public func treeView(_ treeView: RATreeView, heightForRowForItem item: Any) -> CGFloat {
        return 68
    }
    
    public override func treeView(_ treeView: RATreeView, cellForItem item: Any?) -> UITableViewCell {
        if item != nil {
            let cellName: String = "recentChatCell"
            let cell:RecentChatCell = RecentChatCell.treeViewCellWith(treeView: treeView, identifier: cellName)!
            cell.selectionStyle = .none
           
            cell.setWithItem(item: item as! ChatListSubItem)
            return cell
        }
        else {
            return UITableViewCell()
        }
    }
    
    public override func treeView(_ treeView: RATreeView, numberOfChildrenOfItem item: Any?) -> Int {
        return item == nil ? Int(self.chatListBox.items!.objectAtIndex(index: 0)!.subItems!.count) : 0
    }
    public override func treeView(_ treeView: RATreeView, child index: Int, ofItem item: Any?) -> Any {
        let item: Any =  self.chatListBox.items!.objectAtIndex(index: 0)!.subItems!.objectAtIndex(index: UInt(index)) as Any
    
        return item
    }
    
    public func treeView(_ treeView: RATreeView, shouldExpandRowForItem item: Any) -> Bool {
        return false
    }
    
    @objc public func clear() {
        self.chatListBox.items!.objectAtIndex(index: 0)!.subItems!.clear()
    }
    private func convertUserStatus(status: OrayTalkUserStatus) -> ChatItemUserStatus {
        if status == .Hide {
            return .OffLine
        }
        
        return ChatItemUserStatus(rawValue: status.rawValue)!
    }
    @objc(addRecentUnit:index:lastWords:chatTime:unreadCount:) public func addRecentUnit(_ unit: IOrayTalkUnit, insertIndex: Int, lastWords: String, latestChatTime: Date, unreadCount:UInt) {
        self.semaphore.wait()
        let items: Array<ChatListSubItem> = self.chatListBox.getSubItemsById(unitId: unit.ID)
        if items.count == 0 {
            let status: OrayTalkUserStatus = !unit.isUser ? .Online : (unit as! IOrayTalkUser).userStatus
            let img: UIImage? = GlobalResourceManager.getHeadImageByUnit(unit: unit)
            let subItem: ChatListSubItem = ChatListSubItem(nickname: unit.name, displayName: unit.displayName, personalMsg: unit.commentName == nil ? "" : unit.commentName!, chatStatus:self.convertUserStatus(status: status) , headImage: img, unitId: unit.ID)
            subItem.latestChatTime = latestChatTime
            subItem.tag = unit
            subItem.lastWords = lastWords
            subItem.unreadCount = unreadCount
            self.chatListBox.items!.objectAtIndex(index: 0)?.subItems!.insertItem(subItem: subItem, index: UInt(insertIndex))
            DispatchQueue.asyncRunningInMainQueue {
//                if insertIndex <=   self.chatListBox.items!.objectAtIndex(index: 0)!.subItems!.count - 1 {
//                    let indexSet: IndexSet = IndexSet(integer: insertIndex)
//                    self.insertItems(at: indexSet, inParent: nil, with: RATreeViewRowAnimationTop)
//                }
                self.reloadData()
                self.semaphore.signal()
            }
        } else {
            let status: OrayTalkUserStatus = !unit.isUser ? .Online : (unit as! IOrayTalkUser).userStatus
            let img: UIImage? = GlobalResourceManager.getHeadImageByUnit(unit: unit)
            let item: ChatListSubItem = items[0]
            item.ownerListItem!.subItems!.removeItem(subItem: item)
            item.lastWords = lastWords
            item.displayName = unit.displayName
            item.personalMsg = unit.commentName
            item.nickname = unit.name
            item.chatStatus = self.convertUserStatus(status: status)
            item.headImage = img
            item.latestChatTime = latestChatTime
            item.tag = unit
            item.unreadCount = unreadCount
            
            item.ownerListItem!.subItems!.insertItem(subItem: item, index: UInt(insertIndex))
            DispatchQueue.asyncRunningInMainQueue {
                
                //self.reloadRows(forItems: items, with: RATreeViewRowAnimationTop)
                self.reloadData()
                self.semaphore.signal()
            }
        }
    }
    
    @objc(unitCommentNameChanged:) public func unitCommentNameChanged(_ unit: IOrayTalkUnit) {
        self.semaphore.wait()
        let items: Array<ChatListSubItem> = self.chatListBox.getSubItemsById(unitId: unit.ID)
        if items.count == 0 {
            return
        }
        
        items[0].displayName = unit.commentName == nil ? unit.name : unit.commentName
        DispatchQueue.asyncRunningInMainQueue {
            self.reloadRows(forItems: items, with: RATreeViewRowAnimationTop)
            self.semaphore.signal()
        }
    }
    
    @objc(unitInfoChanged:) public func unitInfoChanged(_ unit: IOrayTalkUnit) {
        self.semaphore.wait()
        let items: Array<ChatListSubItem> = self.chatListBox.getSubItemsById(unitId: unit.ID)
        if items.count == 0{
            self.semaphore.signal()
            return
        }
        
        items[0].displayName = unit.displayName
        items[0].headImage = GlobalResourceManager.getHeadImageByUnit(unit: unit)
        if unit.isUser {
            items[0].chatStatus = self.convertUserStatus(status: (unit as! IOrayTalkUser).userStatus)
        } else {
            items[0].chatStatus = .Online
        }
        
        DispatchQueue.asyncRunningInMainQueue {
            self.reloadRows(forItems: items, with: RATreeViewRowAnimationTop)
            self.semaphore.signal()
        }
    }
    
    private func compareWithLastChatTime(x: ChatListSubItem?, y: ChatListSubItem?) -> ComparisonResult {
        if x == nil || y == nil {
            return.orderedSame
        }
        
        if x!.latestChatTime == nil || y!.latestChatTime == nil {
            return .orderedSame
        }
        
        if x!.latestChatTime!.compare(y!.latestChatTime!) == .orderedAscending {
            return .orderedDescending
        }
        else if x!.latestChatTime!.compare(y!.latestChatTime!) == .orderedSame {
            return .orderedSame
        }
        else {
            return .orderedAscending
        }
    }
    private func compare(x: ChatListSubItem?, y: ChatListSubItem?) -> ComparisonResult {
        if x == y {
            return .orderedSame
        }
        
        if x == nil {
            return .orderedAscending
        }
        if y == nil {
            return .orderedDescending
        }
        
        if x!.chatStatus == .OffLine && y!.chatStatus == .OffLine {
            return x!.displayName!.compare(y!.displayName!)
        }
        
        if x!.chatStatus != .OffLine && y!.chatStatus != .OffLine {
            return x!.displayName!.compare(y!.displayName!)
        }
        
        if x!.chatStatus != .OffLine {
            return .orderedAscending
        }
        return .orderedDescending
    }
    
    @objc(userStatusChanged:)public func userStatusChanged(_ unit: IOrayTalkUnit) {
        if !unit.isUser {
            return
        }
        
        let user: IOrayTalkUser = unit as! IOrayTalkUser
        self.semaphore.wait()
        let items: Array<ChatListSubItem> = self.chatListBox.getSubItemsById(unitId: user.ID)
        if items.count == 0{
            self.semaphore.signal()
            return
        }
        
        items[0].headImage = GlobalResourceManager.getHeadImageByUser(user: user)
        items[0].chatStatus = self.convertUserStatus(status: user.userStatus)
//        let item: ChatListItem? = items[0].ownerListItem
//        if item != nil {
//            item!.subItems!.sortUsingComparator(cmptr: { x, y -> Bool in
//                let result: ComparisonResult = self.compare(x: x, y: y)
//                return result == .orderedSame || result == .orderedAscending
//            })
//        }
        
        DispatchQueue.asyncRunningInMainQueue {
            self.reloadRows(forItems: items, with: RATreeViewRowAnimationTop)
            self.semaphore.signal()
        }
    }
    
   
    @objc(removeUnitById:)public func removeUnitById(_ unitId: String) {
        self.semaphore.wait()
        DispatchQueue.asyncRunningInMainQueue {
            let result: Array<Int> = self.chatListBox.removeSubItemsById(unitId: unitId)
            if result.count > 0 {
                for it: Int in result {
                    let indexset: IndexSet = IndexSet(integer: it)
                    self.deleteItems(at: indexset, inParent: nil, with: RATreeViewRowAnimationTop)
                }
            }
            
            self.semaphore.signal()
        }
    }
    
    @objc(setLastWordsToUnit:lastWords:unreadCount:chatTime:)public func setLastWordsToUnit(_ unit: IOrayTalkUnit, lastwords: String, unreadCount: UInt, chatTime: Date) {
        self.addRecentUnit(unit, insertIndex: 0, lastWords: lastwords, latestChatTime: chatTime, unreadCount: unreadCount)
    }
}

