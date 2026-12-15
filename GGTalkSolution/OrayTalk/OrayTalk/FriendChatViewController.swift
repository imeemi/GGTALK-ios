//
//  FriendChatViewController.swift
//  OrayTalk
//
//  Created by Lawrence Zhang on 2021/9/21.
//  Copyright © 2021 Ping Zhang. All rights reserved.
//

import Foundation
import OMCSFramework
import TalkBase
import UIKit
import OrayTalkGUI
@objc protocol FriendInfoViewControllerDelegate {
    @objc optional func friendInfoViewControllerPopup()
}

@objc public class FriendChatViewController: UIViewController, ChatPanelDelegate, NoneChatViewControllerDelegate, FriendInfoViewControllerDelegate, IFriendChatForm {
    
    
    var resourceCenter: ResourceCenter<NSObject & IOrayTalkUser, NSObject & IOrayTalkGroup, NSObject & IOrayTalkOrgItem>?
    @objc public private(set) var currentFriend: IOrayTalkUser?
    var chatPanel: ChatPanel?
    var firstLoad: Bool = true
    var notify: RecentListViewControllerNotify?
    var recordingIndView: UIView?
    var animationView: UIImageView?
    
    override public func viewDidLoad() {
        super.viewDidLoad()
        recordingIndView = UIView()
        let backgroudView: UIImageView = UIImageView(image: UIImage(named: "sound_volume_default_bk"))
        recordingIndView!.addSubview(backgroudView)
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
        let animationImageArray: Array<UIImage> = [UIImage(named: "sound_volume_01")!, UIImage(named: "sound_volume_02")!, UIImage(named: "sound_volume_03")!, UIImage(named: "sound_volume_04")!, UIImage(named: "sound_volume_05")!, UIImage(named: "sound_volume_05")!, UIImage(named: "sound_volume_07")!]
        animationView?.image = UIImage(named: "sound_volume_07")
        animationView?.animationImages = animationImageArray
        animationView?.animationDuration = 2
        animationView?.animationRepeatCount = 0
        animationView?.contentMode = .scaleAspectFit
        recordingIndView!.addSubview(animationView!)
        
        animationView?.snp.remakeConstraints({maker in
            maker.right.equalTo(recordingIndView!).offset(-20)
            maker.centerY.equalTo(recordingIndView!)
            maker.width.equalTo(13)
            maker.height.equalTo(29)
        })
       
        chatPanel = ChatPanel(frame: self.view.frame)
        chatPanel?.chatPanelDelegate = self
        chatPanel?.initWithResourceCenter(center: self.resourceCenter!, destUnit: currentFriend!, multimediaManager: MultimediaManager.multimediaManager)
        self.view.addSubview(chatPanel!)
        
        chatPanel?.snp.remakeConstraints({maker in
            
            maker.top.equalTo(self.view.safeAreaLayoutGuide.snp.top)
            maker.bottom.equalTo(self.view.safeAreaLayoutGuide)
            maker.left.right.equalTo(self.view)
        })
        
        let rightButton: UIButton = UIButton(frame: CGRect(x: 0, y: 0, width: 15, height: 15))
        rightButton.setImage(UIImage(named: "see_btn"), for: .normal)
        rightButton.addTarget(self, action: #selector(rightBarButtonTouched(_:)), for: .touchUpInside)
        let rightItem: UIBarButtonItem = UIBarButtonItem(customView: rightButton)
        self.navigationItem.rightBarButtonItem = rightItem
        self.delegate = self
        firstLoad = true
    }
    
    public func requestMultimediaChatWithMeidaType(mediaType: OrayTalkCommunicateMediaType, communicateType: OrayTalkCommunicateType, destUnit: IOrayTalkUnit?) {
        if (OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == .Offline) {
            self.view.makeToast("当前还未重新登陆，请检查网络", duration: 3, position: CSToastPositionCenter)
            return;
        }
        
        let controller: IFriendChatForm = resourceCenter!.chatViewController.getMediaCommunicateChatViewController(unitId: destUnit!.ID, createInd: true)!
        (controller as! UIViewController).modalPresentationStyle = .fullScreen
        (controller as! MediaCommunicationChatViewController).ownerVC = self
        self.present(controller as! UIViewController, animated: true, completion: nil)
        if mediaType == .Video {
            (controller as! MediaCommunicationChatViewController).requestVideo()
        }
        else if mediaType == .Audio {
            (controller as! MediaCommunicationChatViewController).requestAudio()
        }
    }
   
    
    @objc(rightBarButtonTouched:)func rightBarButtonTouched(_ sender: UIButton) {
        self.chatPanel?.dismissKeyboardAndOperation()
        let vc: UserInformationViewController = UserInformationViewController()
        
        vc.parentTitleTextDic = [NSAttributedString.Key.foregroundColor: UIColor(displayP3Red: 34/255.0, green: 34/255.0, blue: 34/255.0, alpha: 1)]
        vc.selectedUser = currentFriend!
        vc.lastPageIsChatPage = true
        NoneChatViewControllerCache.addChildViewController(viewController: vc as! NoneChatViewControllerDelegate)
        self.navigationController?.pushViewController(vc, animated: true)
    }
   
    @objc(appendMessage2ChatPannel:msg:) public func appendMessage2ChatPannel(userName: String, msg: String) {
        self.chatPanel?.appendMessageFromUser(userName: userName, color: .black, msg: msg)
    }
    
    func friendInfoViewControllerPopup() {
        NoneChatViewControllerCache.removeChildViewController(viewController: self)
    }
    
    public func handleOnlineFileRequestFromUser(senderId: String, senderType: ClientTypeEnum, fileChatContent: FileChatBoxContent, echoFlag: Bool) {
        self.chatPanel?.appendFileSendReuqestFromUser(senderId: senderId, senderType: senderType, isEcho: echoFlag, fileChatContent: fileChatContent)
    }
   
    public func handleAudioMessageFromUser(senderId: String, senderType: ClientTypeEnum, audioChatContent: AudioChatBoxContent, echoFlag: Bool) {
        self.chatPanel?.appendAudioMessageFromUser(senderId: senderId, senderType: senderType, isEcho: echoFlag, audioChatContent: audioChatContent)
    }
    
    public func chatCellHeadImageTouchedForUserChat(user: IOrayTalkUser?) {
        let vc: UserInformationViewController = UserInformationViewController()
        vc.selectedUser = user!
        vc.parentTitleTextDic = [NSAttributedString.Key.foregroundColor: UIColor(displayP3Red: 34/255.0, green: 34/255.0, blue: 34/255.0, alpha: 1)]
        self.navigationController?.pushViewController(vc, animated: true)
    }
    public func handleOfflineFileResultReceived(fileName: String, accept: Bool) {
        
    }
    public func handleEchoMessage(data: ChatBoxContent) {
       // let content: TextChatBoxContent = data as! TextChatBoxContent
        chatPanel?.handleEchoMessageWithChat(content: data)
    }
    public func handleChatMessage(chatInfo: ChatBoxContent) {
        let content: TextChatBoxContent = chatInfo as! TextChatBoxContent
        chatPanel?.handleChatMessageFromBoradcasterID(broadcasterID: nil, content: content)
    }
    
    public func handleSnapchatMessage(content: SnapChatMessageBoxContent) {
        chatPanel?.handleChatMessageFromBoradcasterID(broadcasterID: nil, content: content)
    }
   
    public func handleSnapchatRead(snapchatRead: SnapChatReadBoxContent) {
        chatPanel?.handleSnapchatReadContent(snapchatRead: snapchatRead)
    }
    
    public func handleUserStateChanged(state: OrayTalkUserFunctionState) {
        chatPanel?.handleUserStateChanged(state: state)
    }
    
    
    public func snapchatMessageTouchedToRead(snapchatId: String) {
        
        let destUnit: IOrayTalkUnit = resourceCenter!.clientGlobalCache.getUnitByID(self.unitId)
        if destUnit.lastWordsRecord != nil && destUnit.lastWordsRecord!.chatContent!.chatboxContentType == .Snap && (destUnit.lastWordsRecord!.chatContent as! SnapChatMessageBoxContent).id == snapchatId {
            resourceCenter!.clientOutter.setLastWordsRecordToUnitBySpeakUserId(speakerUserId: self.unitId, audienceId: resourceCenter!.currentUserID, chatContent: nil, chatType:.Text, unitType: .User, triggerRecentUI: true)
        }
        
    }
    
    public func forwardFileEvent(fileModel: UIFileTransferRecordModel?) {
        let forwardFileController: UnitListSelectionViewController = UnitListSelectionViewController()
        forwardFileController.fileModel = fileModel!
        forwardFileController.callback = {(array: Array<IOrayTalkUnit>, forwardFileModel: UIFileTransferRecordModel) in
            print("on forwardFileEvent:\(fileModel!.savedPath!)")
            for unit in array {
                if unit.isUser {
                    var chatbox: FileChatBoxContent? = nil
                    if (unit as! IOrayTalkUser).userStatus == .Offline {
                        chatbox = self.resourceCenter?.clientOutter.forwardFileToOfflineUser(destUserId: unit.ID, fileInfoModel: forwardFileModel)
                    }
                    else {
                        chatbox = self.resourceCenter?.clientOutter.forwardFileToOnlineUser(destUserId: unit.ID, fileInfoModel: forwardFileModel)
                    }
                    self.chatPanel?.appendFileSendReuqestFromUser(senderId: self.resourceCenter!.currentUserID, senderType: IOS, isEcho: false, fileChatContent: chatbox!)
                }
                
            }
        }
        let navigationController: UINavigationController = UINavigationController(rootViewController: forwardFileController)
        navigationController.modalPresentationStyle = .fullScreen
        self.present(navigationController, animated: true, completion: nil)
    }
    public func friendStateChangedByID(friendId: String, newStatus: OrayTalkUserStatus) {
        
    }
    public func handleOfflineChatMessage(chatInfo: ChatBoxContent) {
        let content = chatInfo as! TextChatBoxContent
        chatPanel?.handleChatMessageFromBoradcasterID(broadcasterID: nil, content: content)
    }
    
    public func handleOnlineFileRecieveInterrupted(prj: TransferingProject, disrupttedType: FileTransDisrupttedType) {
        chatPanel?.handleFileRecieveInterrupted(project: prj, disrupttedType: disrupttedType)
    }

    public func handleOnlineFileSendInterrupted(prj: TransferingProject, disrupttedType: FileTransDisrupttedType) {
        chatPanel?.handleFileSendInterrupted(project: prj, disrupttedType: disrupttedType)
    }
    
    public func handleStartSendFileTrans(prj: TransferingProject) {
        chatPanel?.handleStartSendFileTrans(project: prj)
    }
    
    public func handleStartRecieveFileTrans(prj: TransferingProject) {
        chatPanel?.handleStartRecevieFileTrans(project: prj)
    }
    
    public func handleFileRecieveCompleted(prj: TransferingProject) {
        chatPanel?.handleFileRecieveCompleted(project: prj)
    }
    
    public func handleFileSendCompleted(prj: TransferingProject) {
        chatPanel?.handleFileSendCompleted(project: prj)
    }
    
    public override func willMove(toParent parent: UIViewController?) {
        let attributes: Dictionary = [NSAttributedString.Key.foregroundColor: UIColor.white]
        self.navigationController?.navigationBar.titleTextAttributes = attributes
    }
    
    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if currentFriend!.ID == resourceCenter!.currentUserID {
            self.navigationItem.title = "文件传输助手"
        }
        else {
            self.navigationItem.title = currentFriend!.displayName
        }
        
        self.navigationController?.navigationBar.barTintColor = UIColor(red: 0, green: 181/255.0, blue: 251/255.0, alpha: 1)
        
        let attributes: Dictionary = [NSAttributedString.Key.foregroundColor: UIColor.white]
        self.navigationController?.navigationBar.titleTextAttributes = attributes
        
        if firstLoad {
            firstLoad = false
            
            //当用户点击某个item来查看某个用户的聊天时
            //1. 读取在message queue里面的消息，并且把数据放入聊天列表
            //2. 如果聊天列表是空的， 读取lastWords
            //3. 如果聊天列表是非空的，那么不读取历史数据
            DispatchQueue.global(qos: .default).async {
                self.chatPanel?.loadLastWordsData()
                self.notify?.pickoutFriendMessageByUserID(userId: self.currentFriend!.ID)
            }
        }
    }
    
    override public func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.navigationBar.barTintColor = UIColor(displayP3Red: 0, green: 181/255.0, blue: 251/255.0, alpha: 1)
        if self.isMovingToParent {
            self.delegate?.friendInfoViewControllerPopup?()
        }
    }
    
    public func friendInfoChanged(user: IOrayTalkUser) {
        if user.ID == currentFriend!.ID {
            DispatchQueue.asyncRunningInMainQueue {
                self.title = user.name
            }
        }
    }
    
    public func unitCommentNameChanged(unit: IOrayTalkUnit) {
        
    }
    
   
    @objc(initWithResourceCenter:friendId:notify:) public init(center: ResourceCenter<NSObject & IOrayTalkUser, NSObject & IOrayTalkGroup, NSObject & IOrayTalkOrgItem>, friendId: String, notify: RecentListViewControllerNotify) {
        super.init(nibName: nil, bundle: nil)
        self.resourceCenter = center
        currentFriend = resourceCenter!.clientGlobalCache!.getUserByID(friendId)
        self.notify = notify
    }
    
    public var unitId: String {
        get {
            return self.currentFriend!.ID
        }
    }
    
    required init?(coder: NSCoder) {
        
        super.init(coder: coder)
    }
    
   
    @objc var delegate: FriendInfoViewControllerDelegate?
    
    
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
}
