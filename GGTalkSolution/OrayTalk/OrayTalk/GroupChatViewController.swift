//
//  GroupChatViewController.swift
//  OrayTalk
//
//  Created by Lawrence Zhang on 2021/9/26.
//  Copyright © 2021 Ping Zhang. All rights reserved.
//

import Foundation
import TalkBase
import OrayTalkGUI
import UIKit
import OMCSFramework
@objc public class GroupChatViewController: UIViewController, IGroupChatForm, GroupInfoViewControllerDelegate, ChatPanelDelegate, GroupMemberVideoChatSelectionViewControllerDelegate {
    
    private var resourceCenter: ResourceCenter<NSObject & IOrayTalkUser, NSObject & IOrayTalkGroup, NSObject & IOrayTalkOrgItem>?
    private var currentGroup: IOrayTalkGroup?
    private var groupInfoViewController: GroupInfoViewController?
    private var chatPanel: ChatPanel?
    private var banGroupStatus: Bool = false
    private var firstLoad: Bool = true
    private var notify: RecentListViewControllerNotify?
    private var recordingIndView: UIView?
    private var animationView: UIImageView?
    public func chatCellHeadImageTouchedForUserChat(user: IOrayTalkUser?) {
        if !resourceCenter!.clientGlobalCache.currentUser.isFriend(userId: user!.ID) {
            let vc: ApplyFriendViewController = ApplyFriendViewController()
            vc.selectedUser = user!
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @objc(initWithResourceCenter:groupId:notify:) public init(center: ResourceCenter<NSObject & IOrayTalkUser, NSObject & IOrayTalkGroup, NSObject & IOrayTalkOrgItem>, groupId: String, notify: RecentListViewControllerNotify) {
        super.init(nibName: nil, bundle: nil)
        self.resourceCenter = center
        self.currentGroup = self.resourceCenter!.clientGlobalCache.getGroupByID(groupId)
        self.notify = notify
        
    }
   

    
    @objc public func handleGroupDataChatMessage(broadcasterId: String, content: NSData) {
        
    }
    
    
    public func startRecordOnTalkback() {
        DispatchQueue.asyncRunningInMainQueue {
            self.recordingIndView?.isHidden = false
            self.view.bringSubviewToFront(self.recordingIndView!)
            self.animationView?.startAnimating()
        }
    }
    
    
    public func stopRecordOnTalkback() {
        DispatchQueue.asyncRunningInMainQueue {
            self.recordingIndView?.isHidden = true
            self.animationView?.stopAnimating()
        }
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    @objc public var unitId: String {
        get {
            return self.currentGroup!.ID
        }
    }
    
    public func requestMultimediaChatWithMeidaType(mediaType: OrayTalkCommunicateMediaType, communicateType: OrayTalkCommunicateType, destUnit: IOrayTalkUnit?) {
        let vc: GroupMemberVideoChatSelectionViewController = GroupMemberVideoChatSelectionViewController()
        vc.selectedGroup = self.currentGroup!
        vc.delegate = self
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    public func groupMemebersSeleted(_ selectedMemberIds: [String]) {
        if selectedMemberIds.count > 0 {
            let dateFormat: DateFormatter = DateFormatter()
            dateFormat.dateFormat = "YYYY-MM-dd\'T\'HH:mm:ss"
            dateFormat.timeZone = TimeZone(identifier: "UTC")
            let dte: Date = dateFormat.date(from: "0001-01-01T00:00:00")!
            let videoGroupId: String = String(format: "%@_%@%lld", self.currentGroup!.ID, self.resourceCenter!.currentUserID, -dte.timeIntervalSinceNow * 1000000)
            print("send videoGroupId:\(videoGroupId)")
            let mediaController: IGroupChatForm = (resourceCenter!.chatViewController.getMediaCommunicateGroupChatViewController?(mediaGroupId: videoGroupId, chatHostId: self.resourceCenter!.currentUserID, attendees: selectedMemberIds, createGroupMediaVCInd: true))!
            (mediaController as! UIViewController).modalPresentationStyle = .fullScreen
            (mediaController as! GroupMediaCommunicationViewController).ownerVC = self
            self.navigationController?.topViewController?.present(mediaController as! UIViewController, animated: true, completion: nil)
            (mediaController as! GroupMediaCommunicationViewController).requestGroupVideoChat(attendees: selectedMemberIds)
        }
    }
    
    public override func willMove(toParent parent: UIViewController?) {
        let attributes: Dictionary = [NSAttributedString.Key.foregroundColor: UIColor.white]
        self.navigationController?.navigationBar.titleTextAttributes = attributes
    }
    
    public func handleGroupChatMessage(broadcasterId: String, content: ChatBoxContent) {
        let ctxObj: TextChatBoxContent = content as! TextChatBoxContent
        self.chatPanel!.handleChatMessageFromBoradcasterID(broadcasterID: broadcasterId, content: ctxObj)
    }
    public func handleOfflineGroupChatMessage(broadcasterId: String, content: ChatBoxContent) {
        let ctxObj: TextChatBoxContent = content as! TextChatBoxContent
        self.chatPanel!.handleChatMessageFromBoradcasterID(broadcasterID: broadcasterId, content: ctxObj)
    }
    
    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationItem.title = self.currentGroup?.name
        self.navigationController?.navigationBar.barTintColor = UIColor(displayP3Red: 0, green: 181/255.0, blue: 251/255.0, alpha: 1)
        let attributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        self.navigationController?.navigationBar.titleTextAttributes = attributes
        if firstLoad {
            firstLoad = false
            DispatchQueue.global(qos: .default).async {
                self.chatPanel?.loadLastWordsData()
                self.notify?.pickoutGroupMessageByGroupID(groupId: self.currentGroup!.ID)
            }
        }
    }
    
    override public func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.navigationBar.barTintColor = UIColor(red: 0, green: 181/255.0, blue: 251/255.0, alpha: 1)
    }
    
    private func doJoinGroupFromUser(userId: String, activeFlag: Bool) {
        let user: OrayTalkUserEntity = self.resourceCenter!.clientGlobalCache.getUserByID(userId) as! OrayTalkUserEntity
        let msg: String = activeFlag ? "\(user.name)(\(user.ID)加入了该讨论组！" : "\(user.name)(\(user.ID)被邀请加入了该讨论组"
        chatPanel?.appendSysMessage(msg: msg)
        
        self.groupInfoViewController?.tableViewReloadDataWithOriginalPosition()
    }
    
    public func friendStateChangedByID(friendId: String, newStatus: OrayTalkUserStatus) {
        
    }
    
    public func friendInfoChanged(user: IOrayTalkUser) {
        NoneChatViewControllerCache.friendInfoChanged(user: user as! OrayTalkUserEntity)
    }
    
    public func onGroupChangedToType(type: OrayTalkGroupChangedType, operatorId: String, userId: String) {
        if type == .MemberInfoChanged {
            if userId == "" {
                return
            }
            
            let user: OrayTalkUserEntity = self.resourceCenter!.clientGlobalCache.getUserByID(userId) as! OrayTalkUserEntity
            self.friendInfoChanged(user: user)
            return
        }
        
        if type == .MyselfBeRemovedFromGroup {
            OrayTalkLoginUtility.execute(toUpdateUI: {
                self.view.makeToast("你已经被移除\(self.currentGroup!.name)组", duration: 3, position: CSToastPositionCenter, title: nil, image: nil, style: nil, completion: {_ in
                    self.navigationController?.popViewController(animated: true);
                })

            });
            
            return;
        }
        
        if type == .SomeoneJoin {
            self.doJoinGroupFromUser(userId: userId, activeFlag: true)
            return
        }
        
        if type == .SomeoneQuit {
            return
        }
        
        if type == .InfoChanged {
            DispatchQueue.asyncRunningInMainQueue {
                self.title = self.currentGroup!.name
            }
            
            return
        }
        
        if type == .OtherBeRemovedFromGroup {
            return
        }
    }
    
    public func atOperationTriggered() {
        let vc: GroupMembersForAtViewController = GroupMembersForAtViewController()
        vc.currentGroup = self.currentGroup!
        vc.atMemberSelectedBlock = {(selectedAtMemeberList: Array<String>) in
            var userList: Array<IOrayTalkUser> = Array()
            for memberId in selectedAtMemeberList {
                let tmpUser: IOrayTalkUser = self.resourceCenter!.clientGlobalCache.getUserByID(memberId)
                userList.append(tmpUser)
            }
            
            self.chatPanel?.setTextAtMemberList(atMemberList: userList)
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    override public func viewDidLoad() {
        super.viewDidLoad()
        self.recordingIndView = UIView()
        let backgroudView: UIImageView = UIImageView(image: UIImage(named: "sound_volume_default_bk"))
        recordingIndView?.addSubview(backgroudView)
        backgroudView.snp.remakeConstraints({maker in
            maker.left.right.top.bottom.equalTo(recordingIndView!)
        })
        
        self.view.addSubview(recordingIndView!)
        recordingIndView!.snp.remakeConstraints({maker in
            maker.centerX.centerY.equalTo(self.view)
            maker.width.equalTo(127)
            maker.height.equalTo(130)
        })
        recordingIndView?.isHidden = true
        animationView = UIImageView()
        let animationImageArray: Array<UIImage> = [UIImage(named: "sound_volume_01")!, UIImage(named: "sound_volume_02")!, UIImage(named: "sound_volume_03")!,
                                   UIImage(named: "sound_volume_04")!, UIImage(named: "sound_volume_05")!, UIImage(named: "sound_volume_06")!,
                                   UIImage(named: "sound_volume_07")!]
        animationView?.image = UIImage(named: "sound_volume_07")
        animationView?.animationImages = animationImageArray
        animationView?.animationDuration = 2
        animationView?.animationRepeatCount = 0
        animationView?.contentMode = .scaleAspectFit
        
        recordingIndView?.addSubview(animationView!)
        animationView?.snp.remakeConstraints({maker in
            maker.right.equalTo(recordingIndView!).offset(-20)
            maker.centerY.equalTo(recordingIndView!)
            maker.width.equalTo(13)
            maker.height.equalTo(29)
        })
        
        self.chatPanel = ChatPanel(frame: self.view.frame)
        self.chatPanel?.initWithResourceCenter(center: self.resourceCenter!, destUnit: self.currentGroup!, multimediaManager: MultimediaManager.multimediaManager)
        self.view.addSubview(self.chatPanel!)
        self.chatPanel!.snp.remakeConstraints({maker in
            maker.top.equalTo(self.view.safeAreaLayoutGuide.snp.top)
            maker.bottom.equalTo(self.view.safeAreaLayoutGuide)
            maker.left.right.equalTo(self.view)
        })
        let rightButton: UIButton = UIButton(frame: CGRect(x: 0, y: 0, width: 15, height: 15))
        rightButton.setImage(UIImage(named: "see_btn"), for: .normal)
        rightButton.addTarget(self, action: #selector(rightBarButtonTouched(_:)), for: .touchUpInside)
        let rightItem: UIBarButtonItem = UIBarButtonItem(customView: rightButton)
        self.navigationItem.rightBarButtonItem = rightItem
        self.chatPanel?.chatPanelDelegate = self
        
        DispatchQueue.global(qos: .default).async {
            self.resourceCenter?.clientOutter.checkBan4CurrentUserInGroup(groupId: self.currentGroup!.ID)
            self.banGroupStatus = self.resourceCenter!.clientOutter.checkGroupBanStatusInGroup(groupId: self.currentGroup!.ID)
            if self.banGroupStatus {
                DispatchQueue.asyncRunningInMainQueue({
                    self.chatPanel?.appendSysMessage(msg: "全体被禁言")
                })
            }
        }
    }
    
    public func groupInfoViewControllerPopup() {
        NoneChatViewControllerCache.removeChildViewController(viewController: self.groupInfoViewController!)
        self.groupInfoViewController = nil
    }
    
    @objc private func rightBarButtonTouched(_ sender: UIButton) {
        let vc: GroupDetailViewController = GroupDetailViewController()
        vc.groupModel = self.currentGroup!
        NoneChatViewControllerCache.addChildViewController(viewController: vc as! NoneChatViewControllerDelegate)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    public func handleBan4UserInGroupBy(operatorId: String, banTimeMins: Double, comment: String) {
        let oper: IOrayTalkUser = self.resourceCenter!.clientGlobalCache.getUserByID(operatorId)
        let msg: String = String(format: "我被%@禁言%.0f分钟", oper.name, banTimeMins)
        DispatchQueue.asyncRunningInMainQueue({
            self.chatPanel?.appendSysMessage(msg: msg)
        })
    }
    
    public func handleGroupBanAllUsersInGroupWithComment(comment: String) {
        let msg: String = "全体被禁言"
        DispatchQueue.asyncRunningInMainQueue({
            self.chatPanel?.appendSysMessage(msg: msg)
        })
    }
    public func handleRemoveBan4UserInGroup() {
        DispatchQueue.asyncRunningInMainQueue({
            self.chatPanel?.appendSysMessage(msg: "我被解除禁言")
        })
    }
    
    public func handleRemoveGroupBanAllUsersInGroup() {
        DispatchQueue.asyncRunningInMainQueue({
            self.chatPanel?.appendSysMessage(msg: "全体被解除禁言")
        })
    }
}
