//
//  File.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/15.
//

import Foundation
import TalkBase
import RATreeView
@objc public class OrgView : OrayTalkTreeViewBaseComponent {
    private var currentUser: IOrayTalkUser?
    private var rootOrg: IOrayTalkOrgItem?
    private var orgNodeManage: ObjectManager<NSString, RATreeModel>?
    private var userNodeManage: ObjectManager<NSString, RATreeModel>?
    private var root: RATreeModel?
    public private(set) var inBatchLoad: Bool = false
    
    private let semophore: DispatchSemaphore = DispatchSemaphore(value: 1)
    
    @objc(unitCommentNameChanged:) public func unitCommentNameChanged(unit: IOrayTalkUnit) {
        semophore.wait()
        let node: RATreeModel? = userNodeManage?.get(unit.ID as NSString) as? RATreeModel
        if node != nil {
            DispatchQueue.asyncRunningInMainQueue {
                let cell: OTRATreeViewCell? = self.cell(forItem: node as Any) as? OTRATreeViewCell
                if cell != nil {
                    cell!.nameTextLabel.text = unit.displayName
                }
                self.semophore.signal()
            }
        }
        else {
            self.semophore.signal()
        }
    }
    
    @objc func treeView(_ treeView: RATreeView, didSelectRowForItem item: Any) {
        let model: RATreeModel = item as! RATreeModel
        if model.childrenCount == 0 {
            let modelUser: IOrayTalkUser = model.nodeItem as! IOrayTalkUser
            if modelUser.ID == currentUser!.ID {
                return
            }
            
            super.invokeTreeViewCellTouchedEvent(item: item as AnyObject, headerFlag: false)
        }
    }
    
    @objc(removeOrgById:) public func removeOrgById(orgId: String) {
        self.semophore.wait()
        let orgNode: RATreeModel? = orgNodeManage?.get(orgId as NSString) as? RATreeModel
        if orgNode == nil {
            self.semophore.signal()
            return
        }
        
        orgNodeManage?.remove(orgId as NSString)
        let index: Int = orgNode!.parentNode!.indexInChildren(childNode: orgNode!)
        orgNode?.parentNode?.removeChildNode(childNode: orgNode!)
        
        DispatchQueue.asyncRunningInMainQueue {
            if index != -1 {
                let set: IndexSet = IndexSet(integer: index)
                self.deleteItems(at: set, inParent: orgNode!.parentNode, with: RATreeViewRowAnimationTop)
            }
            self.semophore.signal()
        }
    }
    
    @objc(changeOrgNameById:name:) public func changeOrgNameById(orgId: String, orgName: String) {
        self.semophore.wait()
        let orgNode: RATreeModel? = orgNodeManage?.get(orgId as NSString) as? RATreeModel
        if orgNode != nil {
            (orgNode?.nodeItem as! IOrayTalkOrgItem).name = orgName
            (orgNode?.nodeItem as! IOrayTalkOrgItem).setNoSaveName(value: orgName)
            DispatchQueue.asyncRunningInMainQueue {
                self.reloadRows(forItems: [orgNode as Any], with: RATreeViewRowAnimationTop)
                self.semophore.signal()
            }
        }
        else {
            self.semophore.signal()
        }
    }
    
    @objc(addOrg:) public func addOrg(org: IOrayTalkOrgItem) {
        self.semophore.wait()
        let parent: RATreeModel? = orgNodeManage?.get(org.parentId as NSString) as? RATreeModel
        if parent != nil {
            let node: RATreeModel = RATreeModel(node: org, parent: parent!)
            parent?.addChildNode(childNode: node)
            orgNodeManage?.add(node as AnyObject, byKey: org.ID as NSString)
            
            let index: Int = parent!.indexInChildren(childNode: node)
            if index != -1 {
                DispatchQueue.asyncRunningInMainQueue {
                    let set: IndexSet = IndexSet(integer: index)
                    self.insertItems(at: set, inParent: parent, with: RATreeViewRowAnimationTop)
                    self.semophore.signal()
                }
            }
            else {
                self.semophore.signal()
            }
        }
        else {
            self.semophore.signal()
        }
    }
    required init?(coder: NSCoder) {
        super.init(frame: CGRect(), style: RATreeViewStylePlain)
    }
    
   
    private func initOrgView(orgItems:[IOrayTalkOrgItem]) {
        var dic: Dictionary<Int, [IOrayTalkOrgItem]> = Dictionary()
        let startOrgItem: IOrayTalkOrgItem = self.getStartOrgInViewWithUser(user: self.currentUser!, orglist: orgItems)!
        var maxLevel:Int32 = startOrgItem.orgLevel
        
        for org in orgItems {
            if Int(org.orgLevel) > maxLevel {
                maxLevel = org.orgLevel
            }
            
            if !dic.keys.contains(Int(org.orgLevel)) {
                dic[Int(org.orgLevel)] = Array<IOrayTalkOrgItem>()
            }
            
            dic[Int(org.orgLevel)]?.append(org)
        }
        
        rootOrg = startOrgItem
        root = RATreeModel(node: rootOrg!, parent: nil)
        orgNodeManage?.add(root, byKey: startOrgItem.orgId as NSString)
        for i in startOrgItem.orgLevel + 1 ... maxLevel {
            for org in dic[Int(i)]! {
                if !org.orgFullPath.hasPrefix(rootOrg!.orgFullPath) {
                    continue
                }
                
                let parent: RATreeModel? = orgNodeManage?.get(org.parentId as NSString) as? RATreeModel
                let node: RATreeModel? = RATreeModel(node: org, parent: parent)
                parent?.addChildNode(childNode: node!)
                orgNodeManage?.add(node, byKey: org.orgId as NSString)
            }
        }
    }
    private func getStartOrgInViewWithUser(user: IOrayTalkUser, orglist: [IOrayTalkOrgItem]) -> IOrayTalkOrgItem?{
        var userOrgItem: IOrayTalkOrgItem? = nil
        for it in orglist {
            if it.orgId == user.orgId {
                userOrgItem = it
                break;
            }
        }
        
        if userOrgItem != nil {
            var startOrgitem: IOrayTalkOrgItem? = userOrgItem
            if FunctionOptions.orgStartLevelInView > userOrgItem!.orgLevel {
                startOrgitem = userOrgItem!
            }
            else {
                let orgIds: [String] = userOrgItem!.orgFullPath.components(separatedBy: FunctionOptions.orgPathSeparator)
                
                let orgId = orgIds[Int(FunctionOptions.orgStartLevelInView)]
                for orgIt in orglist {
                    if orgIt.orgId == orgId {
                        startOrgitem = orgIt
                        break
                    }
                }
            }
            return startOrgitem
        }
        return nil
    }
    
    private func addUserWithPrivate(_ user: IOrayTalkUser) {
        if user.orgId == "" {
            return
        }
        let orgNode: RATreeModel? = orgNodeManage?.get(user.orgId as NSString) as? RATreeModel
        
        if orgNode == nil {
        
            return
        }
        var userNode: RATreeModel? = userNodeManage?.get(user.ID as NSString) as? RATreeModel
        if userNode != nil {
            userNode?.parentNode?.removeChildNode(childNode: userNode!)
            userNodeManage?.remove(user.ID as NSString)
        }
        
        userNode = RATreeModel(node: user, parent: orgNode)
        userNodeManage?.add(userNode!, byKey: user.ID as NSString)
        
        if !self.onlyShowOnlineUser || user.userStatus != .Offline {
            orgNode?.addChildNode(childNode: userNode!)
        }
        
        if !inBatchLoad {
            let index: Int = orgNode!.indexInChildren(childNode: userNode!)
            if index != -1 {
                DispatchQueue.syncRunningInMainQueue {
                    let set: IndexSet = IndexSet(integer: index)
                    self.insertItems(at: set, inParent: orgNode!, with: RATreeViewRowAnimationTop)
                    self.checkOnline()
                }
            }
            else {
            
            }
        }
    }
    
    @objc(addUser:) public func addUser(user: IOrayTalkUser) {
        self.semophore.wait()
        self.addUserWithPrivate(user)
        self.semophore.signal()
    }
    private func checkOnline() {
        if root == nil {
            return
        }
        
        var online: Int = 0
        
        online = userNodeManage!.getAllReadonly().filter({ (node: Any) -> Bool in
            let user: IOrayTalkUser? = (node as AnyObject).nodeItem as? IOrayTalkUser
            
            if user != nil {
                return user!.userStatus != .Offline && user!.userStatus != .Hide
            }
            else {
                return false
            }
        }).count
        let tmpRootOrg: IOrayTalkOrgItem = root?.nodeItem as! IOrayTalkOrgItem
        tmpRootOrg.setNoSaveName(value: "\(tmpRootOrg.name)[\(online)/\(userNodeManage!.count)]")
        
        DispatchQueue.asyncRunningInMainQueue {
            self.reloadRows()
        }
    }
    
    private var resourceCenter: ResourceCenter<NSObject & IOrayTalkUser, NSObject & IOrayTalkGroup, NSObject & IOrayTalkOrgItem>?
    @objc(initWithOrgList:currentUser:resourceCenter:) public init(orgList: [IOrayTalkOrgItem], currentUser: IOrayTalkUser, resourceCenter: ResourceCenter<NSObject & IOrayTalkUser, NSObject & IOrayTalkGroup, NSObject & IOrayTalkOrgItem>) {
        super.init(frame: CGRect(), style: RATreeViewStylePlain)
        self.semophore.wait()
        self.inBatchLoad = false
        orgNodeManage = ObjectManager()
        userNodeManage = ObjectManager()
        self.currentUser = currentUser
        self.resourceCenter = resourceCenter
        self.delegate = self
        self.dataSource = self
        self.initOrgView(orgItems: orgList)
        self.addUserWithPrivate(currentUser)
        let view: UIView = UIView()
        view.backgroundColor = .clear
        self.treeFooterView = view
        self.separatorStyle = RATreeViewCellSeparatorStyleNone
        self.semophore.signal()
    }
    
    @objc public func loadUserData() {
        DispatchQueue.global(qos: .default).async {
            self.semophore.wait()
            for userItem: IOrayTalkUser in self.resourceCenter!.clientGlobalCache.getAllUser() {
                if userItem.ID == self.resourceCenter!.currentUserID {
                    continue
                }
                                
                self.addUserWithPrivate(userItem)
            }
            self.inBatchLoad = true
            DispatchQueue.asyncRunningInMainQueue {
                self.reloadData()
                self.expandRoot()
                self.semophore.signal()
            }
            
        }
    }
    /*
    @objc public func startBatchLoad() {
        self.semophore.wait()
        self.inBatchLoad = true
    }
    
    @objc public func finishBatchLoad() {
        self.inBatchLoad = false
        self.checkOnline()
        //self.semophore.signal()
    }*/
    
    @objc(updateUser:) public func updateUser(user: IOrayTalkUser) {
        self.semophore.wait()
        DispatchQueue.asyncRunningInMainQueue {
            let searchResult: RATreeModel? = self.userNodeManage?.get(user.ID as NSString) as? RATreeModel
            if searchResult != nil {
                self.reloadRows(forItems: [searchResult!], with: RATreeViewRowAnimationTop)
            }
            else {
                self.addUserWithPrivate(user)
            }
            self.semophore.signal()
        }
    }
    
    @objc(removeUserById:) public func removeUserById(userId: String) {
        self.semophore.wait()
        let userNode: RATreeModel? = userNodeManage?.get(userId as NSString) as? RATreeModel
        if userNode == nil {
            self.semophore.signal()
            return
        }
        
        let index: Int = userNode!.parentNode!.indexInChildren(childNode: userNode!)
        userNode?.parentNode?.removeChildNode(childNode: userNode!)
        DispatchQueue.asyncRunningInMainQueue {
            if index != -1 {
                let set: IndexSet = IndexSet(integer: index)
                self.deleteItems(at: set, inParent: userNode!.parentNode, with: RATreeViewRowAnimationTop)
            }
            self.checkOnline()
            self.semophore.signal()
        }
    }
    
    @objc public func expandRoot() {
        let cell: OTRATreeViewCell = self.cell(forItem: root!) as! OTRATreeViewCell
        root?.isExpand = true
        self.expandRow(forItem: root)
        cell.expandIndicatorImg.image = UIImage(named: "Minus-50")
    }
    
    private var _onlyShowOnlineUser = false
    public var onlyShowOnlineUser: Bool {
        get {
            return _onlyShowOnlineUser
        }
        set {
            if newValue == self._onlyShowOnlineUser {
                return
            }
            self._onlyShowOnlineUser = newValue
            self.resetUserNodeVisiable()
        }
    }
   
    private func resetUserNodeVisiable() {
        if _onlyShowOnlineUser {
            for case let node as RATreeModel  in userNodeManage!.getAllReadonly()! {
                let user: IOrayTalkUser = node.nodeItem as! IOrayTalkUser
                if user.userStatus == .Offline {
                    let orgNode: RATreeModel? = orgNodeManage?.get(user.orgId as NSString) as? RATreeModel
                    if orgNode != nil {
                        orgNode?.removeChildNode(childNode: node)
                    }
                }
            }
            DispatchQueue.asyncRunningInMainQueue {
                self.reloadRows()
            }
            
            return
        }
        
        for case let node as RATreeModel in userNodeManage!.getAllReadonly()! {
            let user: IOrayTalkUser = node.nodeItem as! IOrayTalkUser
            let orgNode: RATreeModel? = orgNodeManage?.get(user.ID as NSString) as? RATreeModel
            if orgNode != nil && !orgNode!.containsChild(childNode: node) {
                orgNode?.addChildNode(childNode: node)
            }
        }
        
        DispatchQueue.asyncRunningInMainQueue {
            self.reloadRows()
        }
        
    }
    
    @objc(userStatusChangedWithId:status:) public func userStatusChanged(userId: String, status: OrayTalkUserStatus) {
        self.semophore.wait()
        let node: RATreeModel? = userNodeManage?.get(userId as NSString) as? RATreeModel
        if node != nil {
            DispatchQueue.asyncRunningInMainQueue {
              
                let cell: OTRATreeViewCell? = self.cell(forItem: node as Any) as? OTRATreeViewCell
                if cell == nil {
                    self.semophore.signal()
                    return
                }
                if status == .Offline {
                    cell!.headImage.image = UIImage(named: "contact")
                }
                else {
                    cell!.headImage.image = UIImage(named: "contact")
                }
                if self.onlyShowOnlineUser {
                    let user: IOrayTalkUser = node!.nodeItem as! IOrayTalkUser
                    let orgNode: RATreeModel? = self.orgNodeManage!.get(user.orgId as NSString) as? RATreeModel
                    //var index: Int = 0
                    if status == .Offline {
                        orgNode!.indexInChildren(childNode: node!)
                        orgNode!.removeChildNode(childNode: node!)
                    }
                    else {
                        if !orgNode!.containsChild(childNode: node!) {
                            orgNode!.addChildNode(childNode: node!)
                        }
                        orgNode!.indexInChildren(childNode: node!)
                    }
                }
                else {
                    let user: IOrayTalkUser = node!.nodeItem as! IOrayTalkUser
                    let orgNode: RATreeModel? = self.orgNodeManage?.get(user.orgId as NSString) as? RATreeModel
                    let index: Int = 0
                    if status == .Offline {
                        if index != -1 {
                            let set: IndexSet = IndexSet(integer: index)
                            self.deleteItems(at: set, inParent: orgNode, with: RATreeViewRowAnimationTop)
                        }
                    }
                    else {
                        if index > -1 {
                            let set: IndexSet = IndexSet(integer: index)
                            self.insertItems(at: set, inParent: orgNode, with: RATreeViewRowAnimationTop)
                        }
                    }
                }
                self.semophore.signal()
            }
        }
        else {
            self.semophore.signal()
        }
        
    }
    
    @objc public func treeView(_ treeView: RATreeView, willExpandRowForItem item: Any) {
        let cell: OTRATreeViewCell = treeView.cell(forItem: item) as! OTRATreeViewCell
        cell.expandIndicatorImg.image = UIImage(named: "Minus-50")
        (item as! RATreeModel).isExpand = true
    }
    
    @objc public func treeView(_ treeView: RATreeView, willCollapseRowForItem item: Any) {
        let cell: OTRATreeViewCell = treeView.cell(forItem: item) as! OTRATreeViewCell
        cell.expandIndicatorImg.image = UIImage(named: "Plus-50")
        (item as! RATreeModel).isExpand = false
    }

    @objc public override func treeView(_ treeView: RATreeView, numberOfChildrenOfItem item: Any?) -> Int {
        if item == nil {
            return 1
        }
        
        return Int((item as! RATreeModel).childrenCount)
    }
    
    @objc public func treeView(_ treeView: RATreeView, heightForRowForItem item: Any) -> CGFloat {
        return 44
    }
    
    @objc public func treeView(_ treeView: RATreeView, shouldExpandRowForItem item: Any) -> Bool {
        return true
    }
    
    @objc public override func treeView(_ treeView: RATreeView, cellForItem item: Any?) -> UITableViewCell {
        let cellName: String = "OrgRATreeViewCell"
        let cell: OTRATreeViewCell = OTRATreeViewCell.treeViewCellWith(treeView: treeView, identifier: cellName)!
        let model: RATreeModel = item as! RATreeModel
        if model.nodeItem is IOrayTalkOrgItem {
            let level: Int = Int((model.nodeItem as! IOrayTalkOrgItem).orgLevel)
            var imageName: String? = nil
            if level == 0 {
                imageName = "company.png"
            } else {
                imageName = "org.png"
            }
            cell.setCellInfo(titleName: (model.nodeItem as! IOrayTalkOrgItem).getNoSaveName(), level: level, childrenCount: Int(model.childrenCount), imagePath: imageName!)
            let expandImageName: String = (item as! RATreeModel).isExpand ? "Minus-50" : "Plus-50"
            cell.expandIndicatorImg.image = UIImage(named: expandImageName)
        }
        else if model.nodeItem is IOrayTalkUser {
            let userItem: IOrayTalkUser = model.nodeItem as! IOrayTalkUser
            if userItem.userStatus == .Offline || userItem.userStatus == .Hide {
                cell.setCellInfo(titleName: (userItem.commentName == nil ? userItem.name : userItem.commentName)!, level: Int((model.parentNode!.nodeItem as! IOrayTalkOrgItem).orgLevel) + 1, childrenCount: 0, imagePath: "contact")
            }
            else  {
                cell.setCellInfo(titleName: (userItem.commentName == nil ? userItem.name : userItem.commentName)!, level: Int((model.parentNode!.nodeItem as! IOrayTalkOrgItem).orgLevel) + 1 , childrenCount: 0, imagePath: "contact")
            }
        }
        return cell
    }
    
    @objc public override func treeView(_ treeView: RATreeView, child index: Int, ofItem item: Any?) -> Any {
        let model: RATreeModel? = item as? RATreeModel
        if model == nil {
            return root as Any
        }
        else if model!.childrenCount == 0 {
            return  Optional<RATreeModel>.none as Any
        }
        
        return model!.objectAtIndex(index: UInt(index))!
    }
}
