//
//  GroupListBox.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/21.
//

import Foundation
import TalkBase
import RATreeView
@objc public class GroupListBox: OrayTalkTreeViewBaseComponent {
    public typealias groupFilterClosure = (_ group: IOrayTalkGroup) -> Bool
    //typedef BOOL(^groupFilter)(id<IOrayTalkGroup> group);
    private var currentUser: IOrayTalkUser?
    private var catalogManager: ObjectManager<NSString, ChatListItem>?
    private var dateFormat: DateFormatter?
    private var chatListBoxGroup: ChatListBox?
    private let semaphore: DispatchSemaphore = DispatchSemaphore(value: 1)
    private var groupFilter: groupFilterClosure?
    public var selectedUnit: IOrayTalkUnit? {
        get {
            if self.chatListBoxGroup!.selectSubItem != nil {
                return nil
            }
            
            return self.chatListBoxGroup!.selectSubItem?.tag as? IOrayTalkUnit
        }
    }
    
    public func treeView(_ treeView: RATreeView, didSelectRowForItem item: Any) {
        super.invokeTreeViewCellTouchedEvent(item: item as AnyObject, headerFlag: false)
    }
    
    @objc(removeGroupById:)public func removeGroupById(_ groupId: String) {
        self.semaphore.wait()
        let searchResult: Array<ChatListSubItem> = self.chatListBoxGroup!.getSubItemsById(unitId: groupId)
        if searchResult.count > 0 {
            DispatchQueue.asyncRunningInMainQueue {
                let subItem: ChatListSubItem = searchResult[0]
                let index: Int = subItem.ownerListItem!.subItems!.indexOfWithItem(subItem: subItem)
                subItem.ownerListItem?.subItems?.removeItem(subItem: subItem)
                self.deleteItems(at: IndexSet(integer: index), inParent: subItem.ownerListItem, with: RATreeViewRowAnimationTop)
                self.semaphore.signal()
            }
        } else {
            self.semaphore.signal()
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
    @discardableResult
    private func assureCatalog(catalog: String) -> ChatListItem {
        if !self.catalogManager!.contains(catalog as NSString) {
            let item: ChatListItem = ChatListItem(text: catalog, currentUserId: self.currentUser!.ID)
            self.catalogManager!.add(item, byKey: catalog as NSString)
            self.chatListBoxGroup!.items!.add(item: item)
            
            return item
        }
        
        return self.catalogManager!.get(catalog as NSString) as! ChatListItem
    }
    private func getCatalogChatListItemByGroup(_ group: IOrayTalkGroup) -> ChatListItem {
        var theCatalog: String? = self.getCatalog(unit: group)
        if theCatalog == nil {
            theCatalog = "未命名"
        }
        
        return self.assureCatalog(catalog: theCatalog!)
    }
    @objc public func expandRoot() {
        let root: ChatListItem = self.assureCatalog(catalog: FunctionOptions.defaultGroupCatalog)
        
        let cell: CategoryViewCell? = self.cell(forItem: root) as? CategoryViewCell
        if root.subItems!.count > 0 {
            if cell != nil {
                cell!.expandedChild(expandIndicator: true)
                self.expandRow(forItem: root)
            }
            
        }
    }
    @objc(addGroup:) public func addGroup(_ group: IOrayTalkGroup) {
        if self.groupFilter != nil {
            if !self.groupFilter!(group) {
                return
            }
        }
        DispatchQueue.global(qos: .default).async {
            self.semaphore.wait()
            let searchResult: Array<ChatListSubItem>? = self.chatListBoxGroup!.getSubItemsById(unitId: group.ID)
            
            if searchResult == nil || searchResult!.count == 0 {
                
                if self.currentUser!.groupList.contains(group.ID) {
                    var headImage: UIImage? = GlobalResourceManager.getHeadImageByUnit(unit: group)
                    if headImage == nil {
                        headImage = UIImage(named: "Group1")
                    }
                    let dateString: String = self.dateFormat!.string(from: group.createTime!)
                    let signature: String = "\(group.memberList.count)人 \(dateString)"
                    let subItem: ChatListSubItem = ChatListSubItem(nickname: "", displayName: group.displayName, personalMsg:signature , chatStatus: .Online, headImage: headImage, unitId: group.ID)
                    subItem.tag = group
                    
                    let ownerItem: ChatListItem = self.getCatalogChatListItemByGroup(group)
                    ownerItem.subItems!.add(subItem: subItem)
                    
                    DispatchQueue.asyncRunningInMainQueue {
                        self.insertItems(at: IndexSet(integer: Int(ownerItem.subItems!.count - 1)), inParent: ownerItem, with: RATreeViewRowAnimationTop)
                        self.expandRoot()
                        self.semaphore.signal()
                    }
                }
                else {
                    self.semaphore.signal()
                }
            }
            else {
                
                self.semaphore.signal()
            }
        }
        
    }
    @objc public var loadByController: Bool = false
    
    @objc(onGroupChanged:) public func onGroupChanged(_ changedGroup: IOrayTalkGroup) {
        let searchResult: Array<ChatListSubItem>? = self.chatListBoxGroup!.getSubItemsById(unitId: changedGroup.ID)
        if searchResult == nil || searchResult!.count == 0{
            if self.currentUser!.groupList.contains(changedGroup.ID) && self.loadByController {
                self.addGroup(changedGroup)
            }
            
            return
        }
        else {
            self.semaphore.wait()
            searchResult![0].tag = changedGroup
            searchResult![0].displayName = changedGroup.displayName
            let dateString: String = dateFormat!.string(from: changedGroup.createTime!)
            let signature: String = "\(changedGroup.memberList.count)人 \(dateString)"
            searchResult![0].personalMsg = signature
            if searchResult!.count > 0 {
                DispatchQueue.asyncRunningInMainQueue {
                    self.reloadRows(forItems: searchResult!, with: RATreeViewRowAnimationTop)
                    self.semaphore.signal()
                }
            } else {
                self.semaphore.signal()
            }
        }
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc(initByCurrentUser:withFilter:) public init(currentUser: IOrayTalkUser, filter: groupFilterClosure?) {
        super.init(frame: CGRect(), style: RATreeViewStylePlain)
        self.currentUser = currentUser
        self.groupFilter = filter
        self.catalogManager = ObjectManager()
        self.dateFormat = DateFormatter()
        self.dateFormat!.dateFormat = "yyyy-MM-dd"
        self.chatListBoxGroup = ChatListBox()
        self.assureCatalog(catalog: FunctionOptions.defaultGroupCatalog)
        self.dataSource = self
        self.delegate = self
        let view: UIView = UIView()
        view.backgroundColor = .clear
        self.treeFooterView = view
    }
    
    @objc(getSubItemsByGroupId:) public func getSubItemsByGroupId(_ groupId: String) -> Array<ChatListSubItem> {
        var result: Array<ChatListSubItem> = Array()
        for case let ownerCatalog as ChatListItem in self.catalogManager!.getAll() {
            for groupItem in ownerCatalog.subItems!.subItemsList! {
                if groupItem.ID == groupId {
                    result.append(groupItem)
                }
            }
        }
        return result
    }
    
    public func treeView(_ treeView: RATreeView, heightForRowForItem item: Any) -> CGFloat {
        if type(of: item) == ChatListItem.self {
            return 0
        }
        return 60
    }
    
    public override func treeView(_ treeView: RATreeView, cellForItem item: Any?) -> UITableViewCell {
        let cellName: String = "GroupRATreeViewCell"
        let categoryCellName: String = "CategoryCellForGroup"
        if type(of: item!) == ChatListItem.self {
            let cateItem: ChatListItem = item as! ChatListItem
            let cateCell: CategoryViewCell = CategoryViewCell.treeViewCellWith(treeView: treeView, identifier: categoryCellName)!
            cateCell.setWithTitle(title: cateItem.text!, onlineCount: cateItem.subItems!.count, totalCount: cateItem.subItems!.count)
            return cateCell
        } else {
            let groupCell: GroupRATreeViewCell = GroupRATreeViewCell.treeViewCellWith(treeVieiw: treeView, identifier: cellName)!
            groupCell.setCellByItem(item: item as! ChatListSubItem)
            return groupCell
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
            return self.chatListBoxGroup!.items!.objectAtIndex(index: index) as Any
        } else {
            let list: ChatListItem = item as! ChatListItem
            return list.subItems!.objectAtIndex(index: UInt(index)) as Any
        }
    }
    
    public override func treeView(_ treeView: RATreeView, numberOfChildrenOfItem item: Any?) -> Int {
        if item == nil {
            return self.chatListBoxGroup!.items!.count
        }
        
        return Int((item as! ChatListItem).subItems!.count)
    }
}


