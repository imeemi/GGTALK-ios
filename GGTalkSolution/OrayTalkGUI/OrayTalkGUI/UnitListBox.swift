//
//  UnitListBox.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/18.
//

import Foundation
import TalkBase
import RATreeView
@objc public class UnitListBox: OrayTalkTreeViewBaseComponent, OrayTalkRATreeViewCellDelegate {
    @objc public var preLoadCatalog = false
    @objc public var friendsMobile = false
    @objc public var userContextMenuVisible = false
    @objc public var defaultGroupCatalogName: String?
    @objc public var defaultFriendCatalogName: String?
    @objc public private(set) var chatListBox: ChatListBox?
    @objc public private(set) var selectedUnit: IOrayTalkUnit?
    private var catalogManagr: ObjectManager<NSString, ChatListItem>?
    private var currentUser: IOrayTalkUser?
    private let semaphore: DispatchSemaphore = DispatchSemaphore(value: 1)
    private var comparion4ListItem: compareChatListItemDelegate?
    @objc(removeUnit:) public func removeUnit(unitId: String) {
        semaphore.wait()
        let result: Array<ChatListSubItem>? = chatListBox?.getSubItemsById(unitId: unitId)
        var  removeItem: ChatListSubItem? = nil
        if result != nil && result!.count > 0 {
            removeItem = result![0]
            let removeIndex: Int = removeItem!.ownerListItem!.subItems!.indexOfWithItem(subItem: removeItem!)
            chatListBox?.removeSubItemsById(unitId: unitId)
            DispatchQueue.asyncRunningInMainQueue {
                if removeIndex > -1 {
                    let oldSet: IndexSet = IndexSet(integer: removeIndex)
                    self.deleteItems(at: oldSet, inParent: removeItem!.ownerListItem, with: RATreeViewRowAnimationTop)
                }
                self.semaphore.signal()
            }
        } else {
            semaphore.signal()
        }
    }
    
    @objc(selectUnitById:sprintEvent:) public func selectUnitById(unitId: String, springTouchEvent: Bool) {
        let items: Array<ChatListSubItem>? = chatListBox?.getSubItemsById(unitId: unitId)
        if items == nil || items!.count == 0 {
            return
        }
        
        self.chatListBox?.selectSubItem = items![0]
        if springTouchEvent {
            //发送时间给选中的subitem.
            return
        }
    }
    
    @objc(getUnitCount:) public func getUnitCountByCatalog(catalog: String?) -> Int {
        if catalog == nil {
            var totalCount: Int = 0
            
            for case let it as ChatListItem in self.chatListBox!.items! {
                totalCount += Int(it.subItems!.count)
            }
            return totalCount
        }
        
        let target: ChatListItem? = catalogManagr?.get(catalog as NSString?) as? ChatListItem
        if target != nil {
            return Int(target!.subItems!.count)
        }
        return 0
    }
    
    public func treeView(_ treeView: RATreeView, editingStyleForRowForItem item: Any) -> UITableViewCell.EditingStyle {
        return .none
    }
    private func imageScaledToSize(size: CGSize, image: UIImage, statusImage: UIImage) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0);
        image.draw(in: CGRect(x: 0, y: 0, width: size.width, height: size.height))
        statusImage.draw(in: CGRect(x: 40 * 3 / 5, y: 40 * 3 / 5, width: 10, height: 10))
        let resultImage: UIImage? = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resultImage
    }
    
    private func imageScaledToFitSize(size: CGSize, image: UIImage, statusImage: UIImage) -> UIImage? {
        let aspect: CGFloat = image.size.width / image.size.width
        if size.width / aspect <= size.height {
            return self.imageScaledToSize(size: CGSize(width: size.width, height: size.width / aspect), image: image, statusImage: statusImage)
        } else {
            return self.imageScaledToSize(size: CGSize(width: size.height * aspect, height:size.height), image: image, statusImage: statusImage)
        }
    }
    
    private func mergeImage(headerImage: UIImage, statusImage: UIImage?) -> UIImage? {
        if statusImage == nil {
            return headerImage
        }
        
        return self.imageScaledToSize(size: CGSize(width: 40, height: 40), image: headerImage, statusImage: statusImage!)
    }
    
    private func setHeaderImage(item: ChatListSubItem) -> UIImage? {
        var statusImage: UIImage? = nil
        
        if item.chatStatus == .Busy {
            statusImage = UIImage(named: "busy")
        } else if item.chatStatus == .Away {
            statusImage = UIImage(named: "away")
        } else if item.chatStatus == .DontDisturb {
            statusImage = UIImage(named: "notDistribute")
        } else if item.chatStatus == .Online {
            statusImage = UIImage(named: "online_icon")
        }
        
        return self.mergeImage(headerImage: item.headImage!, statusImage: statusImage)
    }
    private func convertUserStatus(status: OrayTalkUserStatus) -> ChatItemUserStatus {
        if status == .Hide {
            return .OffLine
        }
        
        return ChatItemUserStatus(rawValue: status.rawValue)!
    }
    @objc public func compare(x: ChatListSubItem?, y: ChatListSubItem?) -> ComparisonResult {
        if x == y {
            return .orderedSame
        }
        
        if x == nil {
            return .orderedAscending
        }
        
        if y == nil {
            return .orderedDescending
        }
        
        let ux: IOrayTalkUnit = x!.tag as! IOrayTalkUnit
        let uy: IOrayTalkUnit = y!.tag as! IOrayTalkUnit
        
        if ux.ID == currentUser!.ID {
            return.orderedAscending
        }
        
        if uy.ID == currentUser!.ID {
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
    @objc(userStatusChanged:) public func userStatusChanged(unit: IOrayTalkUnit) {
        if !unit.isUser {
            return
        }
        
        let user: IOrayTalkUser = unit as! IOrayTalkUser
        semaphore.wait()
        let items: Array<ChatListSubItem> = self.chatListBox!.getSubItemsById(unitId: user.ID)
        if items.count == 0 {
            semaphore.signal()
            return
        }
        
        items[0].chatStatus = self.convertUserStatus(status: user.userStatus)
        items[0].headImage = GlobalResourceManager.getHeadImageByUser(user: user)
        items[0].headImage = self.setHeaderImage(item: items[0])
        
        let item: ChatListItem? = items[0].ownerListItem
        let oldIndex: Int = item!.subItems!.indexOfWithItem(subItem: items[0])
        if item != nil {
            item!.subItems!.sortUsingComparator(cmptr: { (_ item1: ChatListSubItem, _ item2: ChatListSubItem) -> Bool in
                let result: ComparisonResult = self.compare(x: item1, y: item2)
                return result == .orderedSame || result == .orderedAscending
            })
        }
        let newIndex: Int = item!.subItems!.indexOfWithItem(subItem: items[0])
        DispatchQueue.asyncRunningInMainQueue {
            if oldIndex > -1 {
                let oldSet: IndexSet = IndexSet(integer: oldIndex)
                self.deleteItems(at: oldSet, inParent: item, with: RATreeViewRowAnimationTop)
            }
            
            if newIndex > -1 {
                let newSet: IndexSet = IndexSet(integer: newIndex)
                self.insertItems(at: newSet, inParent: item, with: RATreeViewRowAnimationTop)
            }
            
            self.semaphore.signal()
        }
    }
    
    @objc(searchChatListSubItem:) public func searchChatListSubItem(idOrName: String) -> Array<ChatListSubItem>{
        let items: Array<ChatListSubItem>? = self.chatListBox?.getSubItemsByText(text: idOrName)
        var list: Array<ChatListSubItem> = Array()
        if items != nil {
            for item: ChatListSubItem in items! {
                if item.ID != currentUser!.ID {
                    list.append(item)
                }
            }
        }
        
        return list
    }
   
    @objc(unitCommentNameChanged:) public func unitCommentNameChanged(unit: IOrayTalkUnit) {
        self.semaphore.wait()
        let items: Array<ChatListSubItem>? = self.chatListBox?.getSubItemsById(unitId: unit.ID)
        if items != nil && items!.count > 0 {
            items![0].displayName = unit.displayName
            let ownerItem: ChatListItem = items![0].ownerListItem!
            let index: Int = ownerItem.subItems!.indexOfWithItem(subItem: items![0])
            DispatchQueue.asyncRunningInMainQueue {
                if index > -1 {
                    self.reloadRows(forItems: items!, with: RATreeViewRowAnimationTop)
                }
                self.semaphore.signal()
            }
        } else {
            self.semaphore.signal()
        }
    }
    
    @objc(unitInfoChanged:) public func unitInfoChanged(unit: IOrayTalkUnit) {
        self.semaphore.wait()
        let items: Array<ChatListSubItem>? = self.chatListBox?.getSubItemsById(unitId: unit.ID)
        if items != nil && items!.count > 0 {
            let user: IOrayTalkUser = items![0].tag as! IOrayTalkUser
            items![0].displayName = user.displayName
            items![0].nickname = user.name
            items![0].personalMsg = user.signature
            DispatchQueue.asyncRunningInMainQueue {
                self.reloadRows(forItems: items!, with: RATreeViewRowAnimationTop)
                self.semaphore.signal()
            }
        } else {
            self.semaphore.signal()
        }
    }
    
    @objc(containUser:)public func containUser(userId: String) -> Bool {
        let items: Array<ChatListSubItem>? = self.chatListBox?.getSubItemsById(unitId: userId)
        return items != nil && items!.count > 0
    }
    
    @objc public func expandAllCatalog() {
        for case let item as ChatListItem in self.chatListBox!.items! {
            item.isOpen = true
            self.expandRow(forItem: item)
            let cell: CategoryViewCell = self.cell(forItem: item) as! CategoryViewCell
            cell.expandedChild(expandIndicator: true)
        }
    }
    
    @objc(expandCatalog:) public func expandCatalog(catalog: String) {
        let item: ChatListItem? = self.catalogManagr!.get(catalog as NSString) as? ChatListItem
        if item != nil {
            item!.isOpen = true
            self.expandRow(forItem: item!)
            let cell: CategoryViewCell = self.cell(forItem: item!) as! CategoryViewCell
            cell.expandedChild(expandIndicator: true)
        }
    }
    @objc public func restoreExpandCatalog() {
        for case let it as ChatListItem in self.catalogManagr!.getAll() {
            if it.isOpen {
                self.expandRow(forItem: it)
                let cell: CategoryViewCell = self.cell(forItem: it) as! CategoryViewCell
                cell.expandedChild(expandIndicator: true)
            }
        }
    }
    
    
    
    private func compareChatListSubItem(x: ChatListSubItem?, y: ChatListSubItem?) -> ComparisonResult {
        if x == y {
            return .orderedSame
        }
        
        if x == nil {
            return .orderedAscending
        }
        
        if y == nil {
            return .orderedDescending
        }
        
        let ux: IOrayTalkUnit = x!.tag as! IOrayTalkUnit
        let uy: IOrayTalkUnit = y!.tag as! IOrayTalkUnit
        if ux.ID == self.currentUser!.ID {
            return .orderedAscending
        }
        
        if uy.ID == self.currentUser!.ID {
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
        
        return .orderedSame
    }
    
    @objc public func sortAllUnit() {
        self.semaphore.wait()
        for case let it as ChatListItem in self.catalogManagr!.getAll() {
            if it.subItems!.count > 0 {
                it.subItems?.sortUsingComparator(cmptr: {(x: ChatListSubItem, y: ChatListSubItem) -> Bool in
                    let result: ComparisonResult = self.compareChatListSubItem(x: x, y: y)
                    
                    return result == .orderedSame && result == .orderedAscending
                })
            }
        }
        
        DispatchQueue.asyncRunningInMainQueue {
            self.reloadData()
            self.semaphore.signal()
        }
    }
    
    @objc(setAllUnitOfflineById:) public func setAllUnitOffline(unitId: String) {
        self.chatListBox?.removeSubItemsById(unitId: unitId)
    }
    
    @objc public func setAllUnitOffline() {
        for case let item as ChatListItem in self.chatListBox!.items! {
            for case let sub as ChatListSubItem in item.subItems! {
                sub.chatStatus = .OffLine
            }
        }
    }
    
    @objc public func closeAllCatalog() {
        for case let item as ChatListItem in self.chatListBox!.items! {
            item.isOpen = false
            self.collapseRow(forItem: item)
            let cell: CategoryViewCell = self.cell(forItem: item) as! CategoryViewCell
            cell.expandedChild(expandIndicator: false)
        }
    }
    
    @objc(closeCatalog:) public func closeCatalog(catalog: String) {
        let item: ChatListItem? = self.catalogManagr?.get(catalog as NSString) as? ChatListItem
        if item != nil {
            item!.isOpen = false
            self.collapseRow(forItem: item!)
            let cell: CategoryViewCell = self.cell(forItem: item!) as! CategoryViewCell
            cell.expandedChild(expandIndicator: false)
        }
    }
    @objc(assureCatalog:) public func assureCatalog(catalog: String) {
        if !catalogManagr!.contains(catalog as NSString) {
            let item: ChatListItem = ChatListItem(text: catalog, currentUserId: self.currentUser!.ID)
            self.catalogManagr?.add(item, byKey: catalog as NSString)
            self.chatListBox!.items?.add(item: item)
            self.chatListBox!.items?.sortUsingComparator(cmptr: self.comparion4ListItem)
            
            DispatchQueue.syncRunningInMainQueue {
                self.reloadData()
            }
        }
    }
    private func getCatalog(unit: IOrayTalkUnit) -> String? {
        if unit.unitType == .Group {
            let group: IOrayTalkGroup = unit as! IOrayTalkGroup
            if group.groupType == .Common {
                return "我的群"
            }
            if group.groupType == .Discuss {
                return "讨论组"
            }
            return ""
        }
        
        return nil
    }
    private func getCatalogChatListItemByUnit(unit: IOrayTalkUnit) -> ChatListItem {
        if unit.ID == self.currentUser!.ID {
            self.assureCatalog(catalog: self.defaultFriendCatalogName!)
            return self.catalogManagr!.get(self.defaultFriendCatalogName! as NSString) as! ChatListItem
        }
        
        let theCatalog = self.getCatalog(unit: unit)
        if theCatalog != nil {
            self.assureCatalog(catalog: theCatalog!)
            return self.catalogManagr!.get(theCatalog! as NSString) as! ChatListItem
        }
        
        if !unit.isUser {
            self.assureCatalog(catalog: self.defaultGroupCatalogName!)
            return self.catalogManagr!.get(self.defaultGroupCatalogName! as NSString) as! ChatListItem
        }
        var catalog: String? = self.currentUser!.getFriendCatalogWithFriend(friendId: unit.ID)
        
        if catalog == nil {
            catalog = self.defaultFriendCatalogName
        }
        
        self.assureCatalog(catalog: catalog!)
        return self.catalogManagr!.get(catalog! as NSString) as! ChatListItem
    }
    
    
    @discardableResult @objc(addUnit:) public func addUnit(unit: IOrayTalkUnit) -> ChatListSubItem {
        self.semaphore.wait()
        let items: Array<ChatListSubItem>? = self.chatListBox?.getSubItemsById(unitId: unit.ID)
        if items != nil && items!.count > 0 {
            self.semaphore.signal()
            return items![0]
        }
        
        let signature: String = !unit.isUser ? "" : (unit as! IOrayTalkUser).signature
        let status: OrayTalkUserStatus = !unit.isUser ? .Online : (unit as! IOrayTalkUser).userStatus
        let headerImage: UIImage? = GlobalResourceManager.getHeadImageByUnit(unit: unit)
        let subItem: ChatListSubItem = ChatListSubItem(nickname: unit.name, displayName: unit.displayName, personalMsg: signature, chatStatus: self.convertUserStatus(status: status), headImage: headerImage, unitId: unit.ID)
        subItem.tag = unit
        let index: UInt = self.getCatalogChatListItemByUnit(unit: unit).subItems!.addAccordingToStatus(subItem: subItem)
        DispatchQueue.asyncRunningInMainQueue {
            let indexSet: IndexSet = IndexSet(integer: Int(index))
            self.insertItems(at:indexSet, inParent: subItem.ownerListItem, with: RATreeViewRowAnimationTop)
            self.semaphore.signal()
        }
        
        return subItem
    }
    
    @objc(moveFriend:fromCatalog:toCatalog:) public func moveFriend(friendId: String, oldCatalog: String, newCatalog: String) {
        if self.catalogManagr!.contains(oldCatalog as NSString) && self.catalogManagr!.contains(newCatalog as NSString) {
            self.semaphore.wait()
            let oldCatalogItem: ChatListItem? = self.chatListBox?.items?.getChatListItemByName(catalogName: oldCatalog)
            let newCatalogItem: ChatListItem? = self.chatListBox?.items?.getChatListItemByName(catalogName: newCatalog)
            let result:Array<ChatListSubItem> = self.chatListBox!.getSubItemsById(unitId: friendId)
            self.chatListBox!.removeSubItemsById(unitId: friendId)
            
            if oldCatalogItem != nil && newCatalogItem != nil && result.count > 0 {
                newCatalogItem!.subItems!.add(subItem: result[0])
                DispatchQueue.asyncRunningInMainQueue {
                    self.reloadData()
                    if newCatalogItem!.subItems!.count > 0 {
                        self.expandCatalog(catalog: newCatalog)
                    }
                    if oldCatalogItem!.subItems!.count > 0 {
                        self.expandCatalog(catalog: oldCatalog)
                    }
                    self.semaphore.signal()
                }
            } else {
                self.semaphore.signal()
            }
        }
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    private func compareListItem(item1: ChatListItem, item2: ChatListItem) -> ComparisonResult {
        if item1 == item2 {
            return .orderedSame
        }
        
        if item1.text == FunctionOptions.defaultFriendCatalog {
            return .orderedAscending
        }
        if item2.text == FunctionOptions.defaultFriendCatalog {
            return .orderedDescending
        }
        if item1.text == FunctionOptions.blackListCatalogName {
            return .orderedDescending
        }
        if item2.text == FunctionOptions.blackListCatalogName {
            return .orderedAscending
        }
        
        return item1.text!.compare(item2.text!)
    }
    
    @objc(initByCurrentUser:) public init(currentUser: IOrayTalkUser) {
        super.init(frame: CGRect(), style: RATreeViewStylePlain)
        ContactRATreeViewCell.currentUser = currentUser
        self.catalogManagr = ObjectManager()
        self.currentUser = currentUser
        self.comparion4ListItem = { (item1: ChatListItem, item2: ChatListItem)->Bool in
            let result: ComparisonResult = self.compareListItem(item1: item1, item2: item2)
            return result == .orderedAscending || result == .orderedSame
        }
        self.preLoadCatalog = true
        self.defaultGroupCatalogName = "我的群"
        self.defaultFriendCatalogName = "我的好友"
        self.chatListBox = ChatListBox()
        if self.preLoadCatalog {
            self.assureCatalog(catalog: FunctionOptions.defaultFriendCatalog)
            for catalog: String in currentUser.getFriendCatalogList() {
                self.assureCatalog(catalog: catalog)
            }
            if FunctionOptions.blackList {
                self.assureCatalog(catalog: FunctionOptions.blackListCatalogName)
            }
        }
        self.dataSource = self
        self.delegate = self
        let view: UIView = UIView()
        view.backgroundColor = .clear
        self.treeFooterView = view
    }
    
    @objc public func treeView(_ treeView: RATreeView, heightForRowForItem item: Any) -> CGFloat {
        if type(of: item) == ChatListItem.self {
            return 36
        }
        
        return 60
    }
    
    public func headImageOnTouchedWithItem(it: ChatListSubItem?) {
        if type(of: it) == ChatListItem.self {
            return
        }
        
        if it!.ID == currentUser!.ID {
            return
        }
        it!.latestChatTime = Date()
        super.invokeTreeViewCellTouchedEvent(item: it!, headerFlag: true)
    }
   
    
    public func treeView(_ treeView: RATreeView, didSelectRowForItem item: Any) {
        if type(of: item) == ChatListItem.self {
            return
        }
        
        let subItem: ChatListSubItem = item as! ChatListSubItem
        subItem.latestChatTime = Date()
        super.invokeTreeViewCellTouchedEvent(item: subItem, headerFlag: false)
    }
    
    public override func treeView(_ treeView: RATreeView, cellForItem item: Any?) -> UITableViewCell {
        let cellName: String = "ContactRATreeViewCell"
        let categoryCellName: String = "CategoryCell"
        
        if type(of: item!) == ChatListItem.self {
            let cateItem: ChatListItem = item as! ChatListItem
            let cateCell: CategoryViewCell = CategoryViewCell.treeViewCellWith(treeView: self, identifier: categoryCellName)!
            cateCell.setWithTitle(title: cateItem.text!, onlineCount: cateItem.subItems!.getOnlineNumber(), totalCount: cateItem.subItems!.count)
            return cateCell
        }
        else {
            let contactCell: ContactRATreeViewCell = ContactRATreeViewCell.treeViewCellWith(treeView: self, identifier: cellName)!
            contactCell.delegate = self
            
            
            (item as! ChatListSubItem).headImage = self.setHeaderImage(item: item as! ChatListSubItem)
            contactCell.setCellByItem(item: item as! ChatListSubItem)
            return contactCell
        }
    }
    
    public func treeView(_ treeView: RATreeView, shouldExpandRowForItem item: Any) -> Bool {
        if type(of: item) == ChatListItem.self {
            let listItem: ChatListItem = item as! ChatListItem
            if listItem.subItems!.count > 0 {
                return true
            }
        }
        
        return false
    }
    
    public func treeView(_ treeView: RATreeView, willExpandRowForItem item: Any) {
        if type(of: item) == ChatListItem.self {
            let cateCell: CategoryViewCell = treeView.cell(forItem: item) as! CategoryViewCell
            cateCell.expandedChild(expandIndicator: true)
        }
    }
    public func treeView(_ treeView: RATreeView, willCollapseRowForItem item: Any) {
        if type(of: item) == ChatListItem.self {
            let cateCell: CategoryViewCell = treeView.cell(forItem: item) as! CategoryViewCell
            cateCell.expandedChild(expandIndicator: false)
        }
    }
    
    public override func treeView(_ treeView: RATreeView, child index: Int, ofItem item: Any?) -> Any {
        if item == nil {
            return self.chatListBox!.items!.objectAtIndex(index: index) as Any
        } else {
            let list: ChatListItem = item as! ChatListItem
            return list.subItems!.objectAtIndex(index: UInt(index)) as Any
        }
    }
    
    public override func treeView(_ treeView: RATreeView, numberOfChildrenOfItem item: Any?) -> Int {
        if item == nil {
            return self.chatListBox!.items!.count
        }
        
        return Int((item as! ChatListItem).subItems!.count)
    }
}
