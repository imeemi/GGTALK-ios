//
//  GroupMediaCommunicationViewController.swift

//
//  Created by Lawrence Zhang on 2021/6/3.
//  Copyright © 2021 Ping Zhang. All rights reserved.
//

import Foundation
import UIKit
import TalkBase
import SnapKit
import SnapKitExtend
import Toast
import OMCSBoots
import OMCSFramework

@objc public class GGTalkUserNameGetter: NSObject, IMemberNameGetter {
    public func getHeaderImage(memberId: String) -> UIImage? {
        
        var headerImage: UIImage? = nil
        let user: IOrayUser = GGTalkLoginUtility.sharedInstance.clientClobalCache.getUserByID(GGTalkUserNameGetter.getOriginalMemberId(memberId: memberId))
        
        headerImage = GlobalResourceManager.getHeadImageByUser(user: user)
        
        return headerImage!
    }
    
    public func getMemberName(memberId: String) -> String {
        
        let user: IOrayUser = GGTalkLoginUtility.sharedInstance.clientClobalCache.getUserByID(GGTalkUserNameGetter.getOriginalMemberId(memberId: memberId))
        return user.name
    }
    
    @objc(getOriginalMemberId:)public static func getOriginalMemberId(memberId: String)->String {
        var orignalMemberId: String?
        
        if memberId.contains("#") {
            orignalMemberId = memberId.components(separatedBy: "#")[1]
        }
        else {
            orignalMemberId = memberId
        }
        
        return orignalMemberId!
    }
}

@objc public class GroupMediaCommunicationViewController: UIViewController, IGroupChatForm, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, OperationDelegate, ConnectorDelegate, ChatGroupDelegate, CameraConnectorDelegate, MicrophoneConnectorDelegate, MultimediaDelegate {
  
    public func muteValueChanged(changedValue: Bool) {
            
        MultimediaManager.multimediaManager.outputAudioToGuest = !changedValue
        self.videoContainer?.muteMyMicrophone(muteValue: changedValue)
    }
    
    public func connectionInterrupted(withTargetServer IPAddress: OMCSIPEndPoint!) {
        self.clearResources("网络不可用， 您已经中断了群视频")
    }
    private var chatGroup: ChatGroup?
    private var defalutSpeakType: ESSpeakerType = ESReceiver
    public func speakerValueChanged(spkOutput: Bool) {
        DispatchQueue.global(qos: .default).async {
            if spkOutput {
                MultimediaManager.multimediaManager.speakerIndex = ESSpeaker
            }
            else {
                MultimediaManager.multimediaManager.speakerIndex = ESReceiver
            }
        }
    }
    
    public func ownerOutputChanged(_ changedValue: Bool, connector sender: BaseConnectorComponent!) {
        if sender.isKind(of: MicrophoneConnector.self) {
            self.videoContainer?.setUserMicrophoneMuteStatus(userId: GGTalkUserNameGetter.getOriginalMemberId(memberId: sender.ownerID), muteFlag: !changedValue)
            return
        }
        
        if sender.isKind(of: CameraConnector.self) {
            let cameraConnector: CameraConnector = sender as! CameraConnector
            
            if changedValue {
                DispatchQueue.runningInOMCSMainQueue {
                    cameraConnector.startPlayVideo()
                    self.videoContainer?.setUserCameraVideoView(userId: GGTalkUserNameGetter.getOriginalMemberId(memberId: sender.ownerID), videoOpenFlag: cameraConnector.ownerOutput, cameraVideoView: cameraConnector.cameraView, cameraSize: cameraConnector.videoSize)
                }
            }
            else {
                DispatchQueue.runningInOMCSMainQueue {
                    cameraConnector.stopPlayVideo()
                }
                self.videoContainer?.setUserCameraVideoView(userId: GGTalkUserNameGetter.getOriginalMemberId(memberId: sender.ownerID),videoOpenFlag: cameraConnector.ownerOutput, cameraVideoView: nil, cameraSize: CGSize())
            }
            
        }
    }
    
    
    public func cameraIndexChanged() {
        DispatchQueue.global(qos: .default).async {
            if MultimediaManager.multimediaManager.cameraIndex == .front {
                MultimediaManager.multimediaManager.cameraIndex = .back
            }
            else {
                MultimediaManager.multimediaManager.cameraIndex = .front
            }
        }
    }
    
    public func cameraOnOffChanged(onOff onInd: Bool) {
        MultimediaManager.multimediaManager.outputVideoOnLocal = onInd
        MultimediaManager.multimediaManager.outputVideoToGuest = onInd
        DispatchQueue.global(qos: .default).async {
            if onInd {
                self.videoContainer?.switchMyLocalCamera(onInd: true, myCameraVideoView: MultimediaManager.multimediaManager.localCameraView, myCameraSize: CGSize(width: MultimediaManager.multimediaManager.realResolution.height, height: MultimediaManager.multimediaManager.realResolution.width))
            }
            else {
                self.videoContainer?.switchMyLocalCamera(onInd: false, myCameraVideoView: nil, myCameraSize: CGSize())
            }
        }
    }
    
    public func handupFired() {
        self.clearResources("你挂断了群视频")
    }
    
    public override func viewWillAppear(_ animated: Bool) {
        UIApplication.shared.isIdleTimerDisabled = true
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        UIApplication.shared.isIdleTimerDisabled = false
    }
    
    private func clearResources(_ message: String?){
        DispatchQueue.global(qos: .default).async {
            
            MultimediaManager.multimediaManager.outputVideoToGuest = false
            MultimediaManager.multimediaManager.outputVideoOnLocal = false
            MultimediaManager.multimediaManager.outputAudioToGuest = false
            let chatUnitList: [ChatUnit] = self.chatGroup!.getOtherMembers()
            for it in chatUnitList {
                DispatchQueue.runningInOMCSMainQueue {
                    it.cameraConnector.stopPlayVideo()
                }
                it.cameraConnector.disconnect()
                it.microphoneConnector.disconnect()
            }
            
            MultimediaManager.multimediaManager.chatGroupEntrance.exit(VideoAndAudioChat, fromGroup: self.mediaGroupChatId)
            GGTalkLoginUtility.sharedInstance.resourceCenter.chatViewController.clearMediaCommunicateGroupChatViewController?(mediaGroupId: self.mediaGroupChatId)
            DispatchQueue.asyncRunningInMainQueue {
                self.removeAllSubviews()
                self.dismiss(animated: true, completion: {
                    if message != nil {
                        
                        self.ownerVC!.view.makeToast(message!, duration: 3, position:CSToastPositionCenter);
                    }
                })
            }
        }
    }
    
    private var operationView: OperationView?
    private var videoContainer: MultiVideoChatContainer?
    
    private let attendeeCollectionViewCell: String = "attendeeCollectionViewCell"
    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return attendeesIdArrayWithoutMe.count
    }
    
    public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        var cell: UICollectionViewCell? = collectionView.dequeueReusableCell(withReuseIdentifier: attendeeCollectionViewCell, for: indexPath)
        
        if (cell == nil) {
            cell = UICollectionViewCell()
        }
        let userId: String = self.attendeesIdArrayWithoutMe[indexPath.row]
        let user: IOrayUser = GGTalkLoginUtility.sharedInstance.clientClobalCache.getUserByID(userId)

        let userImage: UIImage? = GlobalResourceManager.getHeadImageByUser(user: user)
        let imageView:UIImageView? = UIImageView(image: userImage)
        imageView?.layer.masksToBounds = true
        imageView?.layer.cornerRadius = 30;
        cell?.contentView.addSubview(imageView!)
        imageView!.snp.remakeConstraints({maker in
            maker.left.bottom.top.right.equalToSuperview()
        })
        
        return cell!
    }
   
    private func sendGroupMediaChat(currentUserId: String, attendeesUserId: Array<String>) {
        if attendeesUserId.count > 0 {
            for it in attendeesUserId {
                if it == currentUserId {
                    continue
                }
                print("send group media chat with tag: \(self.getTagString())")
                GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter.sendMediaCommunicateToUser(destUserId: it, mediaType: .GroupVideo, communicateType: .Request, tag: self.getTagString(), clientType: AllDevice)
            }
        }
    }
    
    @objc(requestGroupVideoChatWithAttendees:) public func requestGroupVideoChat(attendees: Array<String>) {
        self.removeAllSubviews()
        
        videoContainer = MultiVideoChatContainer(frame: CGRect(), collectionViewLayout: UICollectionViewLayout())
        
        self.videoContainer!.initialize(chatGroupId: self.mediaGroupChatId, myUserId: GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID,
                                        hostUserId: GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID, nameGetter: GGTalkUserNameGetter())
        videoContainer!.backgroundColor = .black
        
        self.view.addSubview(videoContainer!)
        
        self.operationView = OperationView()
        self.operationView!.delegate = self
        self.view .addSubview(self.operationView!)
        self.operationView!.snp.remakeConstraints({maker in
            maker.left.right.equalToSuperview()
            maker.bottom.equalTo(self.view.safeAreaLayoutGuide.snp.bottom)
            maker.height.equalTo(230)
        })

        
        videoContainer!.snp.remakeConstraints({maker in
            maker.left.right.bottom.top.equalToSuperview()
        })
        
        DispatchQueue.global(qos: .default).async {
            
            self.sendGroupMediaChat(currentUserId: GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID, attendeesUserId: attendees)
            self.chatGroup = MultimediaManager.multimediaManager.chatGroupEntrance.join(with: VideoAndAudioChat, toGroup: self.mediaGroupChatId)
            self.chatGroup!.chatGroupDelegate = self
            MultimediaManager.multimediaManager.multimediaDelegate = self
            MultimediaManager.multimediaManager.outputVideoOnLocal = true
            MultimediaManager.multimediaManager.outputVideoToGuest = true
            MultimediaManager.multimediaManager.outputAudioToGuest = true
            
            self.videoContainer?.setUserCameraVideoView(userId: GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID,videoOpenFlag: MultimediaManager.multimediaManager.outputVideoOnLocal, cameraVideoView: MultimediaManager.multimediaManager.localCameraView, cameraSize: CGSize(width: MultimediaManager.multimediaManager.realResolution.height, height: MultimediaManager.multimediaManager.realResolution.width))
            self.videoContainer?.setUserMicrophoneMuteStatus(userId: GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID, muteFlag: !MultimediaManager.multimediaManager.outputVideoToGuest)
            self.defalutSpeakType = MultimediaManager.multimediaManager.speakerIndex
            self.operationView!.initializeFor(muteInd: !MultimediaManager.multimediaManager.outputVideoToGuest, speakerInd: MultimediaManager.multimediaManager.speakerIndex == ESSpeaker, videoOutputInd: true)
        }
        
    }
    
    public func someoneExit(_ userChatUnit: ChatUnit!) {
        
        DispatchQueue.asyncRunningInMainQueue {
            userChatUnit.cameraConnector.stopPlayVideo()
            userChatUnit.cameraConnector.disconnect()
            userChatUnit.microphoneConnector.disconnect()
            self.view.makeToast("\(GGTalkLoginUtility.sharedInstance.clientClobalCache.getUserByID(GGTalkUserNameGetter.getOriginalMemberId(memberId: userChatUnit.memberID)).name)离开了群视频聊天", duration:3, position: .center)
        }
        
        self.videoContainer?.removedExitedMember(GGTalkUserNameGetter.getOriginalMemberId(memberId: userChatUnit.memberID))
    }
    
    
    public func someoneJoin(_ userChatUnit: ChatUnit!) {
        
        userChatUnit.cameraConnector.cameraConnectorDelegate = self
        userChatUnit.cameraConnector.connectorDelegate = self
        userChatUnit.microphoneConnector.microphoneConnectorDelegate = self
        userChatUnit.microphoneConnector.connectorDelegate = self
        
        userChatUnit.cameraConnector.beginConnect(toUser: userChatUnit.memberID)
        userChatUnit.microphoneConnector.beginConnect(toUser: userChatUnit.memberID)
    }
    
    @objc public private(set) var mediaGroupChatId: String
    @objc public private(set) var chatHostUserId: String?
    @objc public private(set) var attendeesIdArrayWithoutMe: Array<String> = Array()
    @objc public var ownerVC: UIViewController?
    private var requestClientType: ClientTypeEnum?
    var ownerUserImageView: UIImageView?
    private init() {
        self.mediaGroupChatId = ""
        super.init(nibName: nil, bundle: nil)
        
    }
    var isSender: Bool = false
        
    @objc(handleMediaCommunicateGroupChatWithSourceUserId:meidaType:commType:withTag:handleOnDeviceType:isEcho:) public func handleMediaCommunicateGroupChat(sourceUserId: String, mediaType: CommunicateMediaType, communicateType: CommunicateType, tag: String, handleOnDeviceType: ClientTypeEnum, echoFlag: Bool) {
        switch communicateType {
        case .Request:
            self.isSender = false;
            if (mediaType == .GroupVideo) {
                self.handleRequest(requestClientType: handleOnDeviceType)
            }
            break
        case .Reject:
            if mediaType == .GroupVideo {
                self.handleRejectResponse(sourceUserId: sourceUserId)
            }
        case .Agree:
            if mediaType == .GroupVideo {
                self.handleAgreeResponse(sourceUserId: sourceUserId)
            }
            break
        default:
            break
        }
    }
    
    
    private func handleAgreeResponse(sourceUserId: String) {
        let user: IOrayUser = GGTalkLoginUtility.sharedInstance.clientClobalCache.getUserByID(sourceUserId)
        self.view.makeToast("\(user.name)正在加入群视频", duration: 3, position: CSToastPositionCenter)
        
    }
    
    public func disconnected(with disconnectedType: ConnectorDisconnectedType, connector sender: BaseConnectorComponent!) {

    }
    
    public func connectEnded(with connectResult: ConnectResult, connector sender: BaseConnectorComponent!) {
        if sender.isKind(of: CameraConnector.self){
            if connectResult == MediaConnectSucceed {
                let cameraConnector: CameraConnector = sender as! CameraConnector
                DispatchQueue.asyncRunningInMainQueue {
                    cameraConnector.startPlayVideo()
                    var cameraSize: CGSize = CGSize()
                    
                    
                    if cameraConnector.ownerOSType == OMCSDotNet {
                        cameraSize = cameraConnector.videoSize
                    }
                    else {
                        cameraSize = CGSize(width: cameraConnector.videoSize.height, height: cameraConnector.videoSize.width)
                    }
                    self.videoContainer?.setUserCameraVideoView(userId: GGTalkUserNameGetter.getOriginalMemberId(memberId: cameraConnector.ownerID), videoOpenFlag: cameraConnector.ownerOutput, cameraVideoView: cameraConnector.cameraView, cameraSize: cameraSize)
                  }
            }
            
            return
        }
        
        if sender.isKind(of: MicrophoneConnector.self){
            if connectResult == MediaConnectSucceed {
                let microphoneConnector: MicrophoneConnector = sender as! MicrophoneConnector
                DispatchQueue.asyncRunningInMainQueue {
                    self.videoContainer?.setUserMicrophoneMuteStatus(userId: GGTalkUserNameGetter.getOriginalMemberId(memberId: microphoneConnector.ownerID), muteFlag: microphoneConnector.mute)
                }
            }
            
            return
        }
    }
    
    private func handleRejectResponse(sourceUserId: String) {
        if self.attendeesIdArrayWithoutMe.contains(sourceUserId) {
            self.videoContainer?.handleRejectResponse(souruceUserId: sourceUserId)
        }
    }
    
    public var unitId: String {
        get {
            return self.mediaGroupChatId
        }
    }
    
    @objc(initWithMediaGroupId:chatHostId:attendees:) convenience init(mediaGroupId: String, chatHostId: String, attendeesIdArrayWithoutOwner: Array<String>) {
        self.init()
        self.mediaGroupChatId = mediaGroupId
        self.chatHostUserId = chatHostId;
        self.attendeesIdArrayWithoutMe.append(contentsOf: attendeesIdArrayWithoutOwner)
        self.attendeesIdArrayWithoutMe.removeAll(where:{ (it: String) -> Bool in
            return it == GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID
                                               })
    }
    
    
    private func getTagString() -> String {
        var members: Array<String> = Array(self.attendeesIdArrayWithoutMe)
        members.insert(GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID, at: 0)
        let set: Set = Set(members)
        let memberResult: Array<String> = Array(set)
        let membersId: String = memberResult.joined(separator: FunctionOptions.commaSeperator)
        return String(format: "%@:%@", self.mediaGroupChatId, membersId)
    }
    
    required init?(coder: NSCoder) {
        self.mediaGroupChatId = ""
        super.init(coder: coder)
    }
    
    public override func viewDidLoad() {
        self.view.backgroundColor = .black //UIColor(displayP3Red: 47.0/255, green: 48.0/255, blue: 54.0/255, alpha: 1.0)
        
    }
    
    func removeAllSubviews() {
        for it in self.view.subviews {
            it.removeFromSuperview()
        }
    }
    
    func handleRequest(requestClientType: ClientTypeEnum) {
        if GGTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == .Offline {
            return
        }
        
        self.requestClientType = requestClientType
        
        self.buildHandleRequestUI()
    }
    
    func buildHandleRequestUI() {
        let hostUser:IOrayUser = GGTalkLoginUtility.sharedInstance.clientClobalCache.getUserByID(chatHostUserId)
        let hostUserHeaderImage: UIImage? = GlobalResourceManager.getHeadImageByUser(user: hostUser)
        ownerUserImageView = UIImageView(image: hostUserHeaderImage)
        
        self.view.addSubview(ownerUserImageView!);
        
        ownerUserImageView?.snp.remakeConstraints({(maker) in
            maker.width.height.equalTo(120)
            maker.top.equalTo(self.view.safeAreaLayoutGuide.snp.top).offset(10)
            maker.centerX.equalToSuperview()
        })
        ownerUserImageView!.layer.masksToBounds = true
        ownerUserImageView!.layer.cornerRadius = 60
        
        let ownerLabel: UILabel = UILabel()
        ownerLabel.text = hostUser.name
        ownerLabel.textColor = UIColor.white
        ownerLabel.font = UIFont.systemFont(ofSize: 25)
        ownerLabel.textAlignment = .center
        self.view.addSubview(ownerLabel)
        ownerLabel.snp.remakeConstraints({ maker in
            maker.width.equalToSuperview()
            maker.height.equalTo(25)
            maker.top.equalTo(ownerUserImageView!.snp.bottom).offset(15)
        })
        
        let inviteLabel: UILabel = UILabel()
        inviteLabel.text = "邀请你加入视频通话"
        inviteLabel.textColor = UIColor.lightGray
        inviteLabel.font = UIFont.systemFont(ofSize: 20)
        inviteLabel.textAlignment = .center
        self.view.addSubview(inviteLabel)
        inviteLabel.snp.remakeConstraints({maker in
            maker.width.equalToSuperview()
            maker.height.equalTo(20)
            maker.top.equalTo(ownerLabel.snp.bottom).offset(15)
        })
        
        let attendeesLabel: UILabel = UILabel()
        attendeesLabel.text = "参加聊天的还有"
        attendeesLabel.textColor = UIColor.lightGray
        attendeesLabel.font = UIFont.systemFont(ofSize: 15)
        attendeesLabel.textAlignment = .center
        self.view.addSubview(attendeesLabel)
        attendeesLabel.snp.remakeConstraints({maker in
            maker.width.equalToSuperview()
            maker.height.equalTo(15)
            maker.top.equalTo(inviteLabel.snp.bottom).offset(50)
        })
        
        
        let rejectButton: UIButton = UIButton.init(type: .custom)
        rejectButton.setBackgroundImage(UIImage(named: "hangup_btn_nor"), for: .normal)
        rejectButton.setBackgroundImage(UIImage(named: "hangup_btn_pre"), for: .highlighted)
        rejectButton.setTitle("拒绝", for: .normal)
        rejectButton.setTitleColor(UIColor.white, for: .normal)
        rejectButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 0)
        rejectButton.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        
        rejectButton.addTarget(self, action: #selector(rejectButtonTouched(_:)), for: .touchUpInside)
        
        let acceptButton: UIButton = UIButton.init(type: .custom)
        acceptButton.setBackgroundImage(UIImage(named: "answer_btn_nor"), for: .normal)
        acceptButton.setBackgroundImage(UIImage(named: "answer_btn_pre"), for: .highlighted)
        acceptButton.setTitle("接听", for: .normal)
        acceptButton.setTitleColor(UIColor.white, for: .normal)
        acceptButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 40, bottom: 0, right: 0)
        acceptButton.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        acceptButton.addTarget(self, action: #selector(acceptButtonTouched(_:)), for: .touchUpInside)
        
        self.view.addSubview(rejectButton)
        self.view.addSubview(acceptButton)
        [rejectButton, acceptButton].snp.distributeViewsAlong(axisType: .horizontal, fixedItemLength: 115, leadSpacing: 40, tailSpacing: 40)
      
        [rejectButton, acceptButton].snp.makeConstraints({maker in
            maker.bottom.equalTo(self.view.safeAreaLayoutGuide.snp.bottom).offset(-30)
            maker.height.equalTo(41)
        })
        
        let collectionViewLayout: UICollectionViewFlowLayout = UICollectionViewFlowLayout()
        
        collectionViewLayout.minimumLineSpacing = 10
        collectionViewLayout.minimumInteritemSpacing = 10
        collectionViewLayout.itemSize = CGSize(width: 60, height: 60)
        
        let collectionView: UICollectionView = UICollectionView(frame: CGRect(), collectionViewLayout: collectionViewLayout)
        collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: self.attendeeCollectionViewCell)
        collectionView.backgroundColor = UIColor.clear.withAlphaComponent(0)
        collectionView.delegate = self
        collectionView.dataSource = self
        self.view.addSubview(collectionView)
        
        collectionView.snp.remakeConstraints({maker in
            maker.left.right.equalToSuperview()
            maker.top.equalTo(attendeesLabel.snp.bottom).offset(20)
            maker.bottom.equalTo(rejectButton.snp.top).offset(-20)
        })
        
    }
    
    @objc func acceptButtonTouched(_ sender: UIButton) {
        DispatchQueue.global(qos: .default).async {
            GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter.sendMediaCommunicateToUser(destUserId: self.chatHostUserId!, mediaType: .GroupVideo, communicateType: .Agree, tag: self.getTagString(), clientType: self.requestClientType!)
            MultimediaManager.multimediaManager.multimediaDelegate = self
            MultimediaManager.multimediaManager.outputVideoOnLocal = true
            MultimediaManager.multimediaManager.outputVideoToGuest = true
            MultimediaManager.multimediaManager.outputAudioToGuest = true
            DispatchQueue.main.async {
                self.removeAllSubviews()
                self.videoContainer = MultiVideoChatContainer()
                self.videoContainer!.backgroundColor = .black
                self.videoContainer!.initialize(chatGroupId: self.mediaGroupChatId, myUserId: GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID,
                                                hostUserId: self.chatHostUserId, nameGetter: GGTalkUserNameGetter())
                self.view.addSubview(self.videoContainer!)
                self.videoContainer!.snp.remakeConstraints({maker in
                    maker.left.right.equalToSuperview()
                    maker.top.equalTo(self.view.safeAreaLayoutGuide.snp.top)
                    maker.bottom.equalTo(self.view.safeAreaLayoutGuide.snp.bottom)
                })
                
                
                self.chatGroup = MultimediaManager.multimediaManager.chatGroupEntrance.join(with: VideoAndAudioChat, toGroup: self.mediaGroupChatId)
                self.chatGroup!.chatGroupDelegate = self
                
                self.videoContainer?.setUserCameraVideoView(userId: GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID, videoOpenFlag: MultimediaManager.multimediaManager.outputVideoOnLocal, cameraVideoView: MultimediaManager.multimediaManager.localCameraView, cameraSize: CGSize(width: MultimediaManager.multimediaManager.realResolution.height, height: MultimediaManager.multimediaManager.realResolution.width))
                self.videoContainer?.setUserMicrophoneMuteStatus(userId: GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID, muteFlag: !MultimediaManager.multimediaManager.outputAudioToGuest)
                self.defalutSpeakType = MultimediaManager.multimediaManager.speakerIndex
                
                DispatchQueue.global(qos: .default).async {
                    let chatUnitList: [ChatUnit] = self.chatGroup!.getOtherMembers()
                    for it in chatUnitList {
                        it.cameraConnector.cameraConnectorDelegate = self
                        it.cameraConnector.connectorDelegate = self
                        it.microphoneConnector.microphoneConnectorDelegate = self
                        it.microphoneConnector.connectorDelegate = self
                        
                        it.cameraConnector.beginConnect(toUser: it.memberID)
                        it.microphoneConnector.beginConnect(toUser: it.memberID)
                    }
                }
                

                self.operationView = OperationView()
                self.operationView!.initializeFor(muteInd: MultimediaManager.multimediaManager.mute, speakerInd: MultimediaManager.multimediaManager.speakerIndex == ESSpeaker, videoOutputInd: true)
                self.operationView!.delegate = self
                self.view.addSubview(self.operationView!)
                
                self.operationView!.snp.remakeConstraints({maker in
                    maker.left.right.equalToSuperview()
                    maker.bottom.equalTo(self.view.safeAreaLayoutGuide.snp.bottom)
                    maker.height.equalTo(230)
                })
            }
        }
    }
    
    @objc func rejectButtonTouched(_ sender: UIButton) {
        if !GGTalkLoginUtility.sharedInstance.resourceCenter.connected {
            self.view.makeToast("您已经掉线,请检查您的网络", duration: 3, position: CSToastPositionCenter)
            return
        }
        
        DispatchQueue.global(qos: .default).async {
            
            for memberId in self.attendeesIdArrayWithoutMe {
                GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter.sendMediaCommunicateToUser(destUserId: memberId, mediaType: .GroupVideo, communicateType: .Reject, tag: self.getTagString(), clientType: self.requestClientType!)
            }
            DispatchQueue.main.async {
                self.removeAllSubviews()
                self.dismiss(animated: true, completion: {
                    GGTalkLoginUtility.sharedInstance.resourceCenter.chatViewController.clearMediaCommunicateGroupChatViewController?(mediaGroupId: self.unitId)
                    let msg: String = "您已经拒绝了群视频邀请"
                    self.ownerVC!.view.makeToast(msg, duration: 3, position:CSToastPositionCenter);
                    
                })
            }
            
        }
    }
    
    public func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    
    public func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {

        // Translated from Objective-C version http://stackoverflow.com/a/27656363/309736
        let cellCount: Int = collectionView.dataSource!.collectionView(collectionView, numberOfItemsInSection: section)
        
        if cellCount > 0 {
            let cellWidth: CGFloat = (collectionViewLayout as! UICollectionViewFlowLayout).itemSize.width + (collectionViewLayout as! UICollectionViewFlowLayout).minimumInteritemSpacing
            let spacing: CGFloat = (collectionViewLayout as! UICollectionViewFlowLayout).minimumLineSpacing
            let totalCellWidth: CGFloat = cellWidth * CGFloat(cellCount) + spacing * CGFloat(cellCount-1)
            let contentWidth: CGFloat = collectionView.frame.size.width - collectionView.contentInset.left - collectionView.contentInset.right
            if( totalCellWidth<contentWidth ) {
                let padding: CGFloat = (contentWidth - totalCellWidth) / 2.0;
                return UIEdgeInsets(top: 0, left: padding, bottom: 0, right: padding);
            }
            
        }

        return UIEdgeInsets()
    }
}

