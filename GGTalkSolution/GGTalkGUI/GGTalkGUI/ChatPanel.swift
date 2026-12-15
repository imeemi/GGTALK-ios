//
//  ChatPannel.swift
//  GGTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/25.
//

import Foundation
import CoreFoundation
import UIKit
import SnapKit
import TalkBase
import OMCSFramework
import Toast
import MJRefresh
import SnapKitExtend
import ELCImagePickerController
import PhotosUI
import CoreServices
@objc public protocol ChatPanelDelegate {
    @objc(forwardFileEvent:) optional func forwardFileEvent(fileModel: UIFileTransferRecordModel?)
    @objc optional func atOperationTriggered()
    @objc(chatCellHeadImageTouchedForUserChat:) optional func chatCellHeadImageTouchedForUserChat(user: IOrayUser?)
    @objc(requestMultimediaChatWithMeidaType:mediaRequestType:toUnit:) optional func requestMultimediaChatWithMeidaType(mediaType: CommunicateMediaType, communicateType: CommunicateType, destUnit: IOrayUnit?)
    @objc optional func startRecordOnTalkback()
    @objc optional func stopRecordOnTalkback()
    @objc(snapchatMessageTouchedToReadWithSnapchatId:) optional func snapchatMessageTouchedToRead(snapchatId: String)
}

@available(iOS 14, *)
extension ChatPanel: PHPickerViewControllerDelegate {
    public func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>.orayUIAppearance(true)
        picker.dismiss(animated: true, completion: nil)
        if results.count > 0 {
            for it: PHPickerResult in results {
                let pickerResult: NSItemProvider = it.itemProvider
                    
                guard pickerResult.canLoadObject(ofClass: UIImage.self) else { return }
                pickerResult.loadObject(ofClass: UIImage.self, completionHandler: {(image, error) in
                    self.compressSendImage(img: image as! UIImage)
                })
            }
        }
    }
}

@objc public class ChatPanel: UIView, UITableViewDelegate, UITableViewDataSource, UITextViewDelegate, UIImagePickerControllerDelegate, FileTransferRecordCellDelegate, ChatRecordCellDelegate, AudioMessageRecordCellDelegate, AudioMessagePlayerDelegate, UITextFieldDelegate, ELCImagePickerControllerDelegate{
    @objc public private(set) var groupChatFlag: Bool = false
    @objc weak public var chatPanelDelegate: ChatPanelDelegate?
    private var chatListTableView: UITableView = UITableView()
    private var operationView: UIView = UIView()
    private var textInput: UITextView?
    private var talkbackInvokeButton: UIButton?
    private var destUnit: IOrayUnit?
    private var resourceCenter: ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>?
    private var chatRecordsArray: Array<Any> = Array()
    private var keyboardHeight: CGFloat = 0
    private var beginViewHistory: Bool = false
    private var unreadCountLabelInTableView: UIButton?
    private var unreadCount: UInt = 0
    private var operationViewHeight: CGFloat = 0
    private var invokeEmotionButton: UIButton?
    private var invokeAudioCallButton: UIButton?
    private var invokeVideoCallButton: UIButton?
    private var emotionView: UIView?
    private var emotionScrollView: UIScrollView?
    private var multimediaView: UIView?
    private var invokeImageButton: UIButton?
    private var invokeCameraButton: UIButton?
    private var invokeMoreButton: UIButton?
    private var invokeSnapchatButton: UIButton?
    private var talkbackButton: UIButton?
    private var emotionFlag: Bool = false
    private var multimediaFlag: Bool = false
    private var keyboardShowFlag: Bool = false
    private var talkbackInvokeFlag: Bool = false
    private var emotionSendButton: UIButton?
    private var forwardModel: UIFileTransferRecordModel?
    private var offset: CGFloat = 0
    private var atMemberDic: Dictionary<String, IOrayUser>?
    private var isSnapchat: Bool = false
    private var snapTimerArray: Array<Timer> = Array()
    private var userState: UserFunctionState = .Normal
    private var label: UILabel?
    private var audioMessageButtonTouched: Bool = false
    private var recordMessageButtonTouched: Bool = false
    private let semaphore: DispatchSemaphore = DispatchSemaphore(value: 1)
    private var viewController: UIView?
    private let chatRecordTableViewCell: String = "chatRecordTableViewCell"
    private let audioMessageTableViewCell: String = "audioMessageTableViewCell"
    private weak var multimediaManager: MultimediaManager?
    private var viewContainer: UIView?
    
    
    
 
    public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        let height: CGFloat = scrollView.frame.size.height
        let contentYoffset: CGFloat = scrollView.contentOffset.y
        let distanceFromBottom: CGFloat = scrollView.contentSize.height - contentYoffset
        
        if distanceFromBottom < height {
            self.beginViewHistory = false
            self.unreadCountLabelInTableView?.removeFromSuperview()
            self.unreadCount = 0
        }
        else {
            self.beginViewHistory = true
        }
    }
    private func appendChatBoxContentFromUserName(userName: String, originTime: Date?, content: TextChatBoxContent, color: UIColor, followingWordsIndicator: Bool, offlineMessageIndicator: Bool, isSnapchat: Bool, snapchatId: String?, snapchatCreatorId: String?) {
        self.semaphore.wait()
        
        //followingWordsIndicator = false
        if !followingWordsIndicator {
            var showTime: Date = Date()
            if !offlineMessageIndicator && originTime != nil {
                showTime = originTime!
            }
            var model: UIChatRecordModel? = nil
            if !isSnapchat {
                model = UIChatRecordModel(context: content, speaker: self.destUnit as! IOrayUser, speakTime: showTime, destUser: self.destUnit!, textColor: color)
            } else {
                model = UIChatRecordModel(context: content, speaker: self.destUnit as! IOrayUser, speakTime: showTime, destUser: self.destUnit!, textColor: color, isSnapchat: true, snapchatId: snapchatId, snapchatCreatorId: snapchatCreatorId)
            }
            self.chatRecordsArray.append(model as Any)
            if content.getOfflineMessageFlag() {
                let dateFormatter: DateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss zzz"
                chatRecordsArray.append(String(format: "[%@离线消息]", dateFormatter.string(from: originTime!)))
            }
        }
        else {
            chatRecordsArray.append("         .")
        }
        DispatchQueue.asyncRunningInMainQueue { [self] in
            self.chatListTableView.reloadData()
            if self.beginViewHistory {
                self.unreadCount += 1
                self.unreadCountLabelInTableView?.setTitle("\(self.unreadCount)未读", for: .normal)
                self.unreadCountLabelInTableView?.titleLabel?.font = UIFont.systemFont(ofSize: 10)
                self.unreadCountLabelInTableView?.backgroundColor = .orange
                self.unreadCountLabelInTableView?.layer.cornerRadius = 10
                self.unreadCountLabelInTableView?.layer.masksToBounds = true
                self.unreadCountLabelInTableView?.addTarget(self, action: #selector(unreadCountButtonTouched(_:)), for: .touchUpInside)
                self.unreadCountLabelInTableView!.snp.remakeConstraints({maker in
                    maker.width.equalTo(50)
                    maker.bottom.equalTo(self.chatListTableView.snp.bottom).offset(-50)
                    maker.right.equalTo(self.chatListTableView.snp.right).offset(-5)
                })
            }
            else {
                self.chatListTableView.scrollToRow(at: IndexPath.init(row: self.chatRecordsArray.count - 1, section: 0), at: .bottom, animated: true)
            }
            self.semaphore.signal()
        }
    }
    
    
    
    @objc public func unreadCountButtonTouched(_ sender: UIButton) {
        self.chatListTableView.scrollToRow(at: IndexPath(row: self.chatRecordsArray.count - 1, section: 0), at: .bottom, animated: true)
        self.beginViewHistory = false
        self.unreadCountLabelInTableView?.removeFromSuperview()
        self.unreadCount = 0
    }
    public func appendChatBoxContentFromUserName(userName: String, originTime: Date?, content: TextChatBoxContent, color: UIColor, followingWordsIndicator: Bool) {
        self.appendChatBoxContentFromUserName(userName: userName, originTime: originTime, content: content, color: color, followingWordsIndicator: followingWordsIndicator, offlineMessageIndicator: content.getOfflineMessageFlag(), isSnapchat: false, snapchatId: nil, snapchatCreatorId: nil)
    }
    private func fileterByPrjId(prjId: String, fileTransStatus: FileTransferStatus, disrupttedType: FileTransDisrupttedType, finishedFlag: Bool)-> UIFileTransferRecordModel? {
        var result: UIFileTransferRecordModel? = nil
        let searchResult: Any? = self.chatRecordsArray.first(where:{it -> Bool in
            if it is UIFileTransferRecordModel {
                let fileModel: UIFileTransferRecordModel = it as! UIFileTransferRecordModel
                if fileModel.projectId == prjId {
                    return true
                }
             
            }
            return false
        })
        
        if searchResult != nil {
            result = searchResult as? UIFileTransferRecordModel
            result!.fileStatus = fileTransStatus
            result!.disrupttedType = disrupttedType
        }
        
        return result
    }
    
    
    private func updateFileStatusInRecord(project: TransferingProject, fileStatus: FileTransferStatus, speakerId: String, audienceId: String, unitType: OrayUnitType) {
        resourceCenter?.localChatRecordPersister.updateFileChatMessageRecord(transferPrj: project, stauts: fileStatus, unitType: unitType, audienceId: audienceId, speakerId: speakerId, block: { [self](fileChatBox: AnyObject) in
            print("updateFileStatusInRecord, project Id: \(project.projectID!), status: \(fileStatus)")
            let convertedFileChatBox: FileChatBoxContent = fileChatBox as! FileChatBoxContent
            if destUnit?.lastWordsRecord!.chatType == .File {
                if convertedFileChatBox.fileInfo?.savedPath != nil {
                    fileChatBox.fileInfo!?.savedPath = project.localSavePath
                    destUnit?.lastWordsRecord!.content = convertedFileChatBox.serialize()
                }
                if convertedFileChatBox.fileInfo!.fileTransferStatus != fileStatus {
                    fileChatBox.fileInfo!?.fileTransferStatus = fileStatus
                    self.destUnit!.lastWordsRecord?.content = fileChatBox.serialize()
                }
            }
        })
    }
    
    @objc(handleFileSendCompleted:)public func handleFileSendCompleted(project: TransferingProject) {
        self.semaphore.wait()
        let model: UIFileTransferRecordModel? = self.fileterByPrjId(prjId: project.projectID, fileTransStatus: .CompletedSend, disrupttedType: ActiveCancel, finishedFlag: true)
        let index: Int? = chatRecordsArray.firstIndex(where: {(it: Any) -> Bool in
            if it is UIFileTransferRecordModel {
                return model! == it as! UIFileTransferRecordModel
            }
            return false
        })
        if index != nil {
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.beginUpdates()
                self.chatListTableView.reloadRows(at: [IndexPath(row: index!, section: 0)], with: .none)
                self.chatListTableView.endUpdates()
                self.semaphore.signal()
            }
        }
        else {
            self.semaphore.signal()
        }
    }
    
    @objc(handleFileRecieveCompleted:)public func handleFileRecieveCompleted(project: TransferingProject) {
        self.semaphore.wait()
        let model: UIFileTransferRecordModel? = self.fileterByPrjId(prjId: project.projectID, fileTransStatus: .CompletedAccept, disrupttedType: ActiveCancel, finishedFlag: true)
        if model == nil {
            print("not find project: \(project.projectID!), status: \(FileTransferStatus.CompletedAccept)")
        }
        self.updateFileStatusInRecord(project: project, fileStatus: .CompletedAccept, speakerId: project.senderID, audienceId: resourceCenter!.currentUserID, unitType: .User)
        let index: Int? = chatRecordsArray.firstIndex(where: {(it: Any) -> Bool in
            if it is UIFileTransferRecordModel {
                return model! == it as! UIFileTransferRecordModel
            }
            return false
        })
        if index != nil {
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.beginUpdates()
                self.chatListTableView.reloadRows(at: [IndexPath(row: index!, section: 0)], with: .top)
                self.chatListTableView.endUpdates()
                self.semaphore.signal()
            }
        }
        else {
            self.semaphore.signal()
        }
    }
    
    private func getAccepterIdByPrj(_ prj: TransferingProject) -> String? {
        var accepterId: String? = nil
        if prj.comment == nil || prj.comment == "" {
            accepterId = prj.accepterID
        }
        else {
            var accepterClientType: ClientTypeEnum = AllDevice
            accepterId = Comment4OfflineFile.parseUserId(comment: prj.comment, senderType: &accepterClientType)
            if accepterId == nil {
                accepterId = prj.accepterID
            }
        }
        return accepterId
    }
    
    
    private func isFriendOrMember(chatType: ChatMessageType) -> Bool {
        if self.destUnit!.isUser {
            return true
        }
        else {
            let group: IOrayGroup = self.destUnit as! IOrayGroup
            if chatType == .Text || chatType == .AudioMsg || chatType == .Snap {
                if !group.memberList.contains(self.resourceCenter!.currentUserID) {
                    self.makeToast("你不在群\(self.destUnit!.name)里，不能发送消息", duration: 3, position: CSToastPositionCenter)
                    return false
                }
            }
            else if chatType == .File {
                if !group.memberList.contains(self.resourceCenter!.currentUserID) {
                    self.makeToast("你不在群\(self.destUnit!.name)里，不能发送或接收文件", duration: 3, position: CSToastPositionCenter)
                    return false
                }
            }
            return true
        }
    }
    private func removeGestureRecognizerByIndexPath(indexPath: IndexPath) {
        DispatchQueue.asyncRunningInMainQueue {
            let cell: UITableViewCell? = self.chatListTableView.cellForRow(at: indexPath)
            if cell != nil {
                (cell as! FileTransferRecordCell).removeGestureRecognizerFromFileView()
            }
        }
    }
    
    
    @objc(handleStartSendFileTrans:) public func handleStartSendFileTrans(project: TransferingProject) {
        if !self.isFriendOrMember(chatType: .File) {
            return
        }
        
        self.semaphore.wait()
        let model: UIFileTransferRecordModel? = self.fileterByPrjId(prjId: project.projectID, fileTransStatus: .StartingSend, disrupttedType: ActiveCancel, finishedFlag: false)
        self.updateFileStatusInRecord(project: project, fileStatus: .StartingSend, speakerId: self.resourceCenter!.currentUserID, audienceId: self.getAccepterIdByPrj(project)!, unitType: .User)
        let index: Int? = chatRecordsArray.firstIndex(where: {(it: Any) -> Bool in
            if it is UIFileTransferRecordModel {
                return model! == it as! UIFileTransferRecordModel
            }
            return false
        })
        
        if index != nil {
            model!.fileStatus = .StartingAccept
            self.removeGestureRecognizerByIndexPath(indexPath: IndexPath(row: index!, section: 0))
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.beginUpdates()
                self.chatListTableView.reloadRows(at: [IndexPath(row: index!, section: 0)], with: .top)
                self.chatListTableView.endUpdates()
                self.semaphore.signal()
            }
        }
        else {
            self.semaphore.signal()
        }
    }
    
    @objc(handleStartRecevieFileTrans:)public func handleStartRecevieFileTrans(project: TransferingProject) {
        if !self.isFriendOrMember(chatType: .File) {
            return
        }
        self.semaphore.wait()
        let model: UIFileTransferRecordModel? = self.fileterByPrjId(prjId: project.projectID, fileTransStatus: .StartingAccept, disrupttedType: ActiveCancel, finishedFlag: false)
        if model!.savedPath == nil {
            model!.savedPath = project.localSavePath
        }
        self.updateFileStatusInRecord(project: project, fileStatus: .StartingAccept, speakerId: project.senderID, audienceId: self.resourceCenter!.currentUserID, unitType: .User)
        let index: Int? = chatRecordsArray.firstIndex(where: {(it: Any) -> Bool in
            if it is UIFileTransferRecordModel {
                return model! == it as! UIFileTransferRecordModel
            }
            return false
        })
        if index != nil {
            model!.fileStatus = .StartingAccept
            self.removeGestureRecognizerByIndexPath(indexPath: IndexPath(row: index!, section: 0))
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.beginUpdates()
                self.chatListTableView.reloadRows(at: [IndexPath(row: index!, section: 0)], with: .none)
                self.chatListTableView.endUpdates()
                self.semaphore.signal()
            }
        }
        else {
            self.semaphore.signal()
        }
    }
    @objc(handleFileSendInterrupted:disrupttedType:)public func handleFileSendInterrupted(project: TransferingProject, disrupttedType: FileTransDisrupttedType) {
        if disrupttedType == AnswerFileRequestOnOtherDevice && project.senderID == project.accepterID {
            return
        }
        self.semaphore.wait()
        var model: UIFileTransferRecordModel? = self.fileterByPrjId(prjId: project.projectID, fileTransStatus: .FailedSend, disrupttedType: disrupttedType, finishedFlag: false)
        var index: Int? = nil
        if model == nil {
            model = UIFileTransferRecordModel(prjId: project.projectID, speakUser: resourceCenter!.clientGlobalCache.currentUser, destUnit: resourceCenter!.clientGlobalCache.getUnitByID(project.accepterID), fileName: project.originPath, fileSize: Int64(project.totalSize), date: Date(), fileTransStatus: .FailedSend, spkClientType: AllDevice)
            chatRecordsArray.append(model as Any)
        }
        model!.disrupttedType = disrupttedType
        index = chatRecordsArray.firstIndex(where: {(it: Any) -> Bool in
            if it is UIFileTransferRecordModel {
                return model! == it as! UIFileTransferRecordModel
            }
            return false
        })
        if index != nil {
            self.removeGestureRecognizerByIndexPath(indexPath: IndexPath(row: index!, section: 0))
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.beginUpdates()
                self.chatListTableView.reloadRows(at: [IndexPath(row: index!, section: 0)], with: .top)
                self.chatListTableView.endUpdates()
                self.semaphore.signal()
            }
        }
        else {
            self.semaphore.signal()
        }
    }
    @objc(handleFileRecieveInterrupted:disrupttedType:)public func handleFileRecieveInterrupted(project: TransferingProject, disrupttedType: FileTransDisrupttedType) {
        if disrupttedType == AnswerFileRequestOnOtherDevice && project.senderID == project.accepterID {
            return
        }
        self.semaphore.wait()
        var model: UIFileTransferRecordModel? = self.fileterByPrjId(prjId: project.projectID, fileTransStatus: .FailedAccept, disrupttedType: disrupttedType, finishedFlag: false)
        var index: Int? = nil
        if model == nil {
            model = UIFileTransferRecordModel(prjId: project.projectID, speakUser: resourceCenter!.clientGlobalCache.getUnitByID(project.senderID) as! IOrayUser, destUnit: resourceCenter!.clientGlobalCache.getUnitByID(project.accepterID), fileName: project.originPath, fileSize: Int64(project.totalSize), date: Date(), fileTransStatus: .FailedAccept, spkClientType: AllDevice)
            self.chatRecordsArray.append(model as Any)
        }
        model!.disrupttedType = disrupttedType
        index = self.chatRecordsArray.firstIndex(where: {(it: Any) -> Bool in
            if it is UIFileTransferRecordModel {
                return model! == it as! UIFileTransferRecordModel
            }
            return false
        })
        if index != nil {
            self.removeGestureRecognizerByIndexPath(indexPath: IndexPath(row: index!, section: 0))
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.beginUpdates()
                self.chatListTableView.reloadRows(at: [IndexPath(row: index!, section: 0)], with: .top)
                self.chatListTableView.endUpdates()
                self.semaphore.signal()
            }
        }
        else {
            self.semaphore.signal()
        }
    }
    
    @objc(appendAudioMessageFromUser:senderType:echoFlag:audioChatContent:)public func appendAudioMessageFromUser(senderId: String, senderType: ClientTypeEnum,
                                                                                                                  isEcho: Bool, audioChatContent: AudioChatBoxContent) {
        if self.destUnit!.isUser {
            self.semaphore.wait()
            let model: UIAudioMessageRecordModel = UIAudioMessageRecordModel(spkUser: destUnit as! IOrayUser, destUnit: resourceCenter!.clientGlobalCache.currentUser, audioMessage: audioChatContent.audioMessage!, spkClientType: senderType, spkDate: Date())
            self.chatRecordsArray.append(model)
            DispatchQueue.asyncRunningInMainQueue { [self] in
                self.chatListTableView.reloadData()
                self.chatListTableView.scrollToRow(at: IndexPath(row: chatRecordsArray.count - 1, section: 0), at: .top, animated: true)
                self.semaphore.signal()
            }
        }
    }
    @objc(appendFileSendReuqestFromUser:senderType:echoFlag:fileChatContent:) public func appendFileSendReuqestFromUser(senderId: String, senderType: ClientTypeEnum, isEcho: Bool, fileChatContent: FileChatBoxContent) {
        if self.destUnit!.isUser {
            self.semaphore.wait()
            let showTime: Date = Date()
            let model: UIFileTransferRecordModel = UIFileTransferRecordModel(prjId: fileChatContent.fileInfo!.projectId!, speakUser: self.destUnit as! IOrayUser , destUnit: self.resourceCenter!.clientGlobalCache.currentUser, fileName: fileChatContent.fileInfo!.fileName!, fileSize: Int64(fileChatContent.fileInfo!.fileSize), date: showTime, fileTransStatus: fileChatContent.fileInfo!.fileTransferStatus, spkClientType: senderType)
            chatRecordsArray.append(model)
            DispatchQueue.asyncRunningInMainQueue { [self] in
                self.chatListTableView.reloadData()
                if self.beginViewHistory {
                    self.unreadCount += 1
                    self.unreadCountLabelInTableView!.setTitle("\(self.unreadCount)未读", for: .normal)
                    self.unreadCountLabelInTableView!.titleLabel?.font = UIFont.systemFont(ofSize: 10)
                    self.unreadCountLabelInTableView!.backgroundColor = .orange
                    self.unreadCountLabelInTableView!.layer.cornerRadius = 10
                    self.unreadCountLabelInTableView!.layer.masksToBounds = true
                    self.unreadCountLabelInTableView!.addTarget(self, action: #selector(unreadCountButtonTouched(_:)), for: .touchUpInside)
                    self.addSubview(self.unreadCountLabelInTableView!)
                    self.unreadCountLabelInTableView!.snp.remakeConstraints({maker in
                        maker.width.equalTo(50)
                        maker.bottom.equalTo(self.chatListTableView.snp.bottom).offset(-50)
                        maker.right.equalTo(self.chatListTableView.snp.right).offset(-5)
                        
                    })
                }
                else {
                    self.chatListTableView.scrollToRow(at: IndexPath(row: self.chatRecordsArray.count - 1, section: 0), at: .bottom, animated: true)
                }
                self.semaphore.signal()
            }
        }
    }
    
    private func appendChatBoxContent4GroupFromUser(user: IOrayUser, speakTime: Date?, content: TextChatBoxContent, color: UIColor) {
        var showTime: Date = Date()
        if speakTime != nil {
            showTime = speakTime!
        }
        self.semaphore.wait()
        let model: UIChatRecordModel = UIChatRecordModel(context: content, speaker: user, speakTime: showTime, destUser: self.destUnit!, textColor: color)
        self.chatRecordsArray.append(model)
        DispatchQueue.asyncRunningInMainQueue {
            self.chatListTableView.reloadData()
            if self.beginViewHistory {
                self.unreadCount += 1
                self.unreadCountLabelInTableView!.setTitle("\(self.unreadCount)未读", for: .normal)
                self.unreadCountLabelInTableView!.titleLabel?.font = UIFont.systemFont(ofSize: 10)
                self.unreadCountLabelInTableView!.backgroundColor = .orange
                self.unreadCountLabelInTableView!.layer.cornerRadius = 10
                self.unreadCountLabelInTableView!.layer.masksToBounds = true
                self.unreadCountLabelInTableView!.addTarget(self, action: #selector(self.unreadCountButtonTouched(_:)), for: .touchUpInside)
                self.addSubview(self.unreadCountLabelInTableView!)
                self.unreadCountLabelInTableView!.snp.remakeConstraints({maker in
                    maker.width.equalTo(50)
                    maker.bottom.equalTo(self.chatListTableView.snp.bottom).offset(-50)
                    maker.right.equalTo(self.chatListTableView.snp.right).offset(-5)
                })
            }
            else {
                self.chatListTableView.scrollToRow(at: IndexPath(row: self.chatRecordsArray.count - 1, section: 0), at: .bottom, animated: true)
            }
            self.semaphore.signal()
        }
    }
    
    @objc(handleEchoMessageWithChat:)public func handleEchoMessageWithChat(content: ChatBoxContent) {
        self.semaphore.wait()
        var model: UIChatRecordModel? = nil
        if content is TextChatBoxContent {
            model = UIChatRecordModel(context: content as! TextChatBoxContent, speaker: resourceCenter!.clientGlobalCache.currentUser, speakTime: Date(), destUser: self.destUnit!, sendIndicator: .SENDING, textColor: .black)
        }
        else if content is SnapChatMessageBoxContent {
            let snapchat: SnapChatMessageBoxContent = content as! SnapChatMessageBoxContent
            model = UIChatRecordModel(context: snapchat.chatBoxContent!, speaker: self.destUnit as! IOrayUser, speakTime: snapchat.getMessageChatTime(), destUser: resourceCenter!.clientGlobalCache.currentUser, textColor: .black, isSnapchat: true, snapchatId: snapchat.id, snapchatCreatorId: snapchat.creatorId!)
        }
       
        model!.echoFlag = true
        
        DispatchQueue.asyncRunningInMainQueue {
            self.chatRecordsArray.append(model!)
            let indexPath: IndexPath  = IndexPath(row: self.chatRecordsArray.count - 1, section: 0)
            self.chatListTableView.beginUpdates()
            self.chatListTableView.insertRows(at: [indexPath], with: .top)
            self.chatListTableView.endUpdates()
            self.chatListTableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
            self.semaphore.signal()
        }
    }
    @objc(handleChatMessageFromBoradcasterID:chatContent:) public func handleChatMessageFromBoradcasterID(broadcasterID: String?, content: TextChatBoxContent) {
        if self.destUnit!.isUser {
            var followingWords = false
            if self.destUnit!.lastWordsRecord != nil && self.destUnit!.lastWordsRecord!.speakerId != resourceCenter!.currentUserID {
                
                print("potential bug");
                if self.destUnit!.lastWordsRecord?.chatContent != nil {
                    followingWords = (Date().timeIntervalSince1970 - (destUnit as! GGTalkUserEntity).lastWordsRecord!.chatContent!.getMessageChatTime().timeIntervalSince1970) <= 30
                }
                
            }
            self.appendChatBoxContentFromUserName(userName: destUnit!.name, originTime: content.getMessageChatTime() as Date, content: content, color: .blue, followingWordsIndicator: false)
        }
        else {
            if broadcasterID == resourceCenter!.currentUserID {
                return
            }
            let user: GGTalkUserEntity? = resourceCenter!.clientGlobalCache.getUserByID(broadcasterID) as? GGTalkUserEntity
            if user != nil {
                self.appendChatBoxContent4GroupFromUser(user: user!, speakTime: Date(), content: content, color: .blue)
            }
        }
    }
    @objc(handleChatMessageFromBoradcasterID:snapchat:)public func handleChatMessageFromBoradcasterID(broadcasterID: String?, content: SnapChatMessageBoxContent) {
        if destUnit!.isUser {
            //var followingWords: Bool = false
            
            if destUnit!.lastWordsRecord != nil && destUnit!.lastWordsRecord!.speakerId != resourceCenter!.currentUserID {
                //followingWords = (Date().timeIntervalSince1970 - destUnit!.lastWordsRecord!.chatContent!.getMessageChatTime().timeIntervalSince1970) <= 30
            }
            self.appendChatBoxContentFromUserName(userName: destUnit!.name, originTime: nil, content: content.chatBoxContent!, color: .blue, followingWordsIndicator: false, offlineMessageIndicator: false, isSnapchat: true, snapchatId: content.id, snapchatCreatorId: content.creatorId)
        }
    }
    
    private func isSpeaking() {
        if userState == .NoSpeaking {
            self.textInput?.isHidden = true
            self.invokeEmotionButton?.isHidden = true
            self.invokeMoreButton?.isHidden = true
            self.talkbackInvokeButton?.isHidden = true
            self.label?.isHidden = false
        }
        else {
            self.textInput?.isHidden = false
            self.invokeEmotionButton?.isHidden = false
            self.invokeMoreButton?.isHidden = false
            self.talkbackInvokeButton?.isHidden = false
            self.label?.isHidden = true
        }
    }
    @objc(handleUserStateChanged:)public func handleUserStateChanged(state: UserFunctionState) {
        userState = state
        self.isSpeaking()
    }
    @objc(handleSnapchatReadContent:) public func handleSnapchatReadContent(snapchatRead: SnapChatReadBoxContent) {
        if destUnit!.isUser {
            self.semaphore.wait()
            var array: Array<UIChatRecordModel> = Array()
            var isDelete = false
            for object in self.chatRecordsArray {
                if type(of: object) == UIChatRecordModel.self {
                    let value: UIChatRecordModel = object as! UIChatRecordModel
                    if value.snapchatId == snapchatRead.messageId {
                        isDelete = true
                    }
                    else {
                        array.append(value)
                    }
                }
            }
            if isDelete {
                self.chatRecordsArray = array
                DispatchQueue.asyncRunningInMainQueue {
                    self.chatListTableView.reloadData()
                    self.semaphore.signal()
                }
            }
            else {
                self.semaphore.signal()
            }
        }
    }
    private func isPhoneX() -> Bool{
        let height: CGFloat = UIApplication.shared.statusBarFrame.size.height;
        if (height >= 44.0) {
            return true;
        }
        return false;
    }
    private func initLayout() {
        self.superview?.backgroundColor = .white
        self.operationViewHeight = 60
        self.offset = 0
        if self.isPhoneX() {
            self.operationViewHeight = 70
            self.offset = 10
            self.operationViewHeight += self.offset
        }
        
        self.operationView.snp.remakeConstraints({maker in
            maker.left.equalTo(self.snp.left)
            maker.right.equalTo(self.snp.right)
            maker.bottom.equalTo(self.snp.bottom)
            maker.height.equalTo(self.operationViewHeight)
        })
        
        self.talkbackInvokeButton?.setBackgroundImage(UIImage(named: "voice_btn"), for: .normal)
        self.talkbackInvokeButton?.snp.remakeConstraints({maker in
            maker.left.equalTo(10)
            maker.top.equalTo(15)
            maker.height.width.equalTo(24)
        })
        
        self.operationView.backgroundColor = .white
        
        self.invokeMoreButton?.snp.remakeConstraints({maker in
            maker.right.equalTo(self.operationView.snp.right).offset(-10)
            maker.centerY.equalTo(self.talkbackInvokeButton!.snp.centerY)
            maker.height.width.equalTo(24)
        })
        
        self.invokeEmotionButton?.snp.remakeConstraints({maker in
            maker.right.equalTo(self.invokeMoreButton!.snp.left).offset(-10)
            maker.centerY.equalTo(self.talkbackInvokeButton!.snp.centerY)
            maker.height.width.equalTo(24)
        })
        
        self.textInput?.backgroundColor = UIColor(displayP3Red: 244/255.0, green: 244/255.0, blue: 244/255.0, alpha: 1)
        self.textInput?.text = "请输入消息..."
        self.textInput?.textColor = UIColor(displayP3Red: 209/255.0, green: 209/255.0, blue: 209/255.0, alpha: 1)
        if self.groupChatFlag {
            self.talkbackInvokeButton?.isHidden = true
            self.operationView.bringSubviewToFront(self.textInput!)
        }
        else {
            self.talkbackInvokeButton?.isHidden = false
            self.operationView.bringSubviewToFront(self.talkbackInvokeButton!)
        }
        self.textInput?.snp.remakeConstraints({maker in
            maker.right.equalTo(self.invokeEmotionButton!.snp.left).offset(-10)
            if self.groupChatFlag {
                maker.left.equalTo(self.operationView).offset(10)
            }
            else {
                maker.left.equalTo(self.talkbackInvokeButton!.snp.right).offset(10)
            }
            maker.top.equalTo(self.operationView).offset(10)
            maker.bottom.equalTo(self.operationView).offset(-(self.operationViewHeight - 10 - 37.5))
        })
        self.talkbackButton?.snp.remakeConstraints({maker in
            maker.left.top.right.bottom.equalTo(self.textInput!)
        })
        self.chatListTableView.snp.remakeConstraints({maker in
            maker.top.equalTo(self.snp.top)
            maker.left.equalTo(self.snp.left)
            maker.right.equalTo(self.snp.right)
            maker.bottom.equalTo(self.operationView.snp.top)
        })
        self.chatListTableView.backgroundColor = UIColor(displayP3Red: 235/255.0, green: 235/255.0, blue: 235/255.0, alpha: 1)
    }
    @objc(initWithResourceCenter:destUnit:multimediaManager:)public func initWithResourceCenter(center: ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>, destUnit: IOrayUnit, multimediaManager: MultimediaManager) {
        self.resourceCenter = center
        userState = self.resourceCenter!.userFunctionState
        self.destUnit = destUnit
        if self.destUnit!.isUser {
            self.groupChatFlag = false
        }
        else {
            self.groupChatFlag = true
        }
        AudioMessageRecordCell.localCache = center.clientGlobalCache
        self.chatListTableView.dataSource = self
        self.chatListTableView.delegate = self
        self.chatListTableView.separatorStyle = .none
        self.chatListTableView.estimatedRowHeight = 75
        self.chatListTableView.rowHeight = UITableView.automaticDimension
        self.multimediaManager = multimediaManager
        self.multimediaManager!.audioMessageController.audioMessagePlayer.audioMessageDelegate = self
        self.unreadCount = 0
        self.audioMessageButtonTouched = false
        self.unreadCountLabelInTableView = UIButton(type: .custom)
        self.atMemberDic = Dictionary()
        self.addSubview(self.chatListTableView)
        self.addSubview(self.operationView)
        
        self.invokeEmotionButton = UIButton(type: .custom)
        operationView.addSubview(self.invokeEmotionButton!)
        self.invokeEmotionButton?.setImage(UIImage(named: "expre_btn"), for: .normal)
        self.invokeEmotionButton?.addTarget(self, action: #selector(emotionButtonTouched(_:)), for: .touchUpInside)
        
        self.invokeMoreButton = UIButton(type: .custom)
        self.operationView.addSubview(self.invokeMoreButton!)
        self.invokeMoreButton?.setImage(UIImage(named: "more_btn_nor"), for: .normal)
        self.invokeMoreButton?.addTarget(self, action: #selector(moreButtonTouched(_:)), for: .touchUpInside)
        
        self.keyboardShowFlag = false
        
        self.textInput = UITextView()
        self.textInput?.returnKeyType = .send
        self.textInput?.delegate = self
        self.textInput?.textContainer.maximumNumberOfLines = 10
        self.textInput?.textContainer.lineBreakMode = .byTruncatingTail
        self.textInput?.enablesReturnKeyAutomatically = true
        self.textInput?.isScrollEnabled = false
        self.textInput?.isSelectable = true
        self.textInput?.font = UIFont.systemFont(ofSize: 16)
        self.textInput?.layer.cornerRadius = 18
        self.textInput?.layer.masksToBounds = true
        self.operationView.addSubview(self.textInput!)
        self.backgroundColor = UIColor(displayP3Red: 235/255.0, green: 235/255.0, blue: 235/255.0, alpha: 1)
        self.talkbackInvokeButton = UIButton(type: .custom)
        self.operationView.addSubview(self.talkbackInvokeButton!)
        self.talkbackInvokeButton?.addTarget(self, action: #selector(talkbackInvokeButtonTouched(_:)), for: .touchUpInside)
        
        self.talkbackButton = UIButton(type: .custom)
        self.talkbackButton?.setTitle("按住说话", for: .normal)
        self.talkbackButton?.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        self.talkbackButton?.setTitleColor(UIColor(displayP3Red: 28/255.0, green: 28/255.0, blue: 28/255.0, alpha: 1), for: .normal)
        self.talkbackButton?.setBackgroundImage(UIImage(named: "speak_btn_nor"), for: .normal)
        self.talkbackButton?.setBackgroundImage(UIImage(named: "speak_btn_pre"), for: .highlighted)
        self.talkbackButton?.layer.cornerRadius = 18.8
        self.talkbackButton?.layer.masksToBounds = true
        
        self.talkbackButton?.layer.borderColor = UIColor(displayP3Red: 209/255.0, green: 214/255.0, blue: 218/255.0, alpha: 1).cgColor
        self.talkbackButton?.layer.borderWidth = 1.0
        talkbackButton?.addTarget(self, action: #selector(startRecord(_:)), for: .touchDown)
        talkbackButton?.addTarget(self, action: #selector(endRecord(_:)), for: .touchUpInside)
        talkbackButton?.addTarget(self, action: #selector(cancelRecord(_:)), for: .touchUpOutside)
        self.operationView.addSubview(self.talkbackButton!)
        self.talkbackButton?.isHidden = true
        
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboardAndOperation))
        self.addGestureRecognizer(tap)
        self.initLayout()
        self.chatListTableView.register(ChatRecordCell.self, forCellReuseIdentifier: chatRecordTableViewCell)
        self.chatListTableView.register(AudioMessageRecordCell.self, forCellReuseIdentifier: audioMessageTableViewCell)
        
        self.multimediaManager?.audioMessageController.audioMessagePlayer.audioMessageDelegate = self
        
        label = UILabel()
        label?.text = "禁言中"
        label?.textAlignment = .center
        label?.textColor = .gray
        self.operationView.addSubview(label!)
        label?.snp.remakeConstraints({maker in
            maker.left.equalTo(self.operationView.snp.left)
            maker.right.equalTo(self.operationView.snp.right)
            maker.bottom.equalTo(self.operationView.snp.bottom)
            maker.top.equalTo(self.operationView.snp.top)
        })
        self.isSpeaking()
        let header: MJRefreshNormalHeader = MJRefreshNormalHeader(refreshingTarget: self, refreshingAction: #selector(loadMoreChatHistory))
        header.lastUpdatedTimeLabel?.isHidden = true
        header.stateLabel?.isHidden = true
        self.chatListTableView.mj_header = header
        
        self.emotionView = UIView()
        self.emotionScrollView = UIScrollView()
        self.emotionScrollView?.isScrollEnabled = true
        self.emotionScrollView?.isUserInteractionEnabled = true
        self.emotionView?.addSubview(self.emotionScrollView!)
        
        self.emotionScrollView?.snp.remakeConstraints({maker in
            maker.left.top.right.equalTo(self.emotionView!)
            maker.bottom.equalTo(self.emotionView!.snp.bottom).offset(15)
        })
        
        self.emotionSendButton = UIButton(type: .custom)
        self.emotionSendButton?.setTitle("发送", for: .normal)
        self.emotionSendButton?.addTarget(self, action: #selector(emotionSendButtonTouched(_:)), for: .touchUpInside)
        self.emotionView?.addSubview(self.emotionSendButton!)
        self.emotionView?.bringSubviewToFront(self.emotionSendButton!)
        self.emotionSendButton?.snp.remakeConstraints({maker in
            maker.right.equalTo(self.emotionView!.snp.right).offset(-10)
            maker.bottom.equalTo(self.emotionView!.snp.bottom).offset(-10)
            maker.height.equalTo(30)
            maker.width.equalTo(80)
        })
        self.distributeFixedCellWithCount()
    }
    // 固定container大小
    // 固定宫格大小
    private func distributeFixedCellWithCount() {
        self.viewContainer = UIView()
        self.emotionScrollView?.addSubview(viewContainer!)
        for i in 1 ... GlobalResourceManager.emotionImagesDictionary.count {
            let emotionButton: UIButton = UIButton(type: .custom)
            let img: UIImage? = GlobalResourceManager.emotionImagesDictionary[UInt32(i)]
            emotionButton.setBackgroundImage(img, for: .normal)
            emotionButton.addTarget(self, action: #selector(emotionSelected(_:)), for: .touchUpInside)
            emotionButton.tag = i
            self.viewContainer?.addSubview(emotionButton)
        }
        self.viewContainer!.subviews.snp.distributeSudokuViews(fixedItemWidth: 25, fixedItemHeight: 25, warpCount: 10, edgeInset: UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5))
        let height: Int = viewContainer!.subviews.count / 10 * 35
        self.viewContainer!.snp.remakeConstraints({maker in
            maker.edges.equalTo(self.emotionScrollView!)
            maker.width.equalTo(self.emotionScrollView!)
            maker.height.equalTo(height)
        })
    }
    private func getMoreData() {
        let skipCount: Int = self.chatRecordsArray.filter({(it: Any) -> Bool in
            return (it is UIChatRecordModel) || (it is UIAudioMessageRecordModel) || (it is UIFileTransferRecordModel)
        }).count
        
        let searchResult: Array<ChatMessageRecord> = self.resourceCenter!.localChatRecordPersister.getFriendChatMessageRecordBySpeakerId(speakId: self.resourceCenter!.currentUserID, audienceId: self.destUnit!.ID, unitType: self.destUnit!.unitType, skipCount: Int32(skipCount), fetchCount: 10)
        
        if searchResult.count > 0 {
            let i: Int = searchResult.count - 1

            for index in (0...i).reversed(){
                let record: ChatMessageRecord = searchResult[index]
                if record.chatMessageType == .Text {
                    let model: UIChatRecordModel = UIChatRecordModel(context: record.chatBoxContent as! TextChatBoxContent, speaker: self.resourceCenter!.clientGlobalCache.getUserByID(record.speakerId), speakTime: record.chatBoxContent!.getMessageChatTime(), destUser: self.resourceCenter!.clientGlobalCache.getUnitByID(record.audienceId), sendIndicator: .SENDSUCCESS, textColor: .black)
                    model.isSnapchat = false
                    self.chatRecordsArray.insert(model, at: 0)
                }
                else if record.chatMessageType == .Snap {
                    let snapchat: SnapChatMessageBoxContent = record.chatBoxContent as! SnapChatMessageBoxContent
                    let model: UIChatRecordModel = UIChatRecordModel(context: snapchat.chatBoxContent!, speaker: self.resourceCenter!.clientGlobalCache.getUserByID(record.speakerId), speakTime: record.chatBoxContent!.getMessageChatTime(), destUser: self.resourceCenter!.clientGlobalCache.getUnitByID(record.audienceId), textColor: .black, isSnapchat: true, snapchatId: snapchat.id, snapchatCreatorId: snapchat.creatorId)
                    self.chatRecordsArray.insert(model, at: 0)
                }
                else if record.chatMessageType == .AudioMsg {
                    let audioChatBox = record.chatBoxContent as! AudioChatBoxContent
                    let model: UIAudioMessageRecordModel = UIAudioMessageRecordModel(spkUser: self.resourceCenter!.clientGlobalCache.getUserByID(record.speakerId), destUnit: self.destUnit!, audioMessage: audioChatBox.audioMessage!, spkClientType: AllDevice, spkDate: audioChatBox.getMessageChatTime())
                    
                    self.chatRecordsArray.insert(model, at: 0)
                }
                else if record.chatMessageType == .File {
                    let fileChatBox: FileChatBoxContent = record.chatBoxContent as! FileChatBoxContent
                    let model: UIFileTransferRecordModel = UIFileTransferRecordModel(prjId: fileChatBox.fileInfo!.projectId!, speakUser: self.resourceCenter!.clientGlobalCache.getUserByID(record.speakerId), destUnit: self.destUnit!, fileName: fileChatBox.fileInfo!.fileName!, fileSize: Int64(fileChatBox.fileInfo!.fileSize), date: fileChatBox.getMessageChatTime(), fileTransStatus: fileChatBox.fileInfo!.fileTransferStatus, spkClientType: AllDevice)
                    model.savedPath = fileChatBox.fileInfo!.savedPath
                    model.fileStatus = fileChatBox.fileInfo!.fileTransferStatus
                    model.disrupttedType = fileChatBox.fileInfo!.disrupptedType
                    self.chatRecordsArray.insert(model, at: 0)
                }
            }
        }
    }
    
    @objc func loadMoreChatHistory() {
        self.semaphore.wait()
        self.chatListTableView.mj_header?.beginRefreshing()
        DispatchQueue.global(qos: .default).async {
            self.getMoreData()
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.mj_header?.endRefreshing()
                self.chatListTableView.reloadData()
                self.semaphore.signal()
            }
        }
    }
    
    @objc public func parentViewController()-> UIViewController {
        var responder: UIResponder = self
        
        while responder.isKind(of: UIView.self) {
            responder = responder.next!
        }
        return responder as! UIViewController
    }
    
    public func playFinished() {
        DispatchQueue.asyncRunningInMainQueue {
            if (AudioMessageAnimationButton.activePlayingButton != nil && !self.audioMessageButtonTouched) || self.recordMessageButtonTouched {
                AudioMessageAnimationButton.activePlayingButton?.stopImageAnimation(callback: nil)
                AudioMessageAnimationButton.activePlayingButton = nil
            }
            
            self.audioMessageButtonTouched = false
        }
    }
    
    public func playInterrupted() {
        DispatchQueue.asyncRunningInMainQueue {
            if (AudioMessageAnimationButton.activePlayingButton != nil && !self.audioMessageButtonTouched) || self.recordMessageButtonTouched {
                AudioMessageAnimationButton.activePlayingButton?.stopImageAnimation(callback: nil)
                AudioMessageAnimationButton.activePlayingButton = nil
            }
            
            self.audioMessageButtonTouched = false
        }
    }
    
    @objc private func startRecord(_ sender : UIButton) {
        DispatchQueue.global(qos: .default).async {
            self.chatPanelDelegate?.startRecordOnTalkback?()
        }
        self.recordMessageButtonTouched = true
        self.talkbackButton?.setTitle("松开结束", for: .highlighted)
        self.multimediaManager?.audioMessageController.startCapture()
    }
    
    public override func willMove(toWindow newWindow: UIWindow?) {
        if newWindow != nil && newWindow!.rootViewController!.isKind(of: UINavigationController.self) {
            let navVC: UINavigationController = newWindow!.rootViewController as! UINavigationController
            if navVC.viewControllers.last == self.parentViewController() {
                
                NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChangeFrameNotification(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
                NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHideNotification(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
            }
        }
        else {
            if newWindow != nil {
                NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
                NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
            }
        }
    }
    
   
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        let path: UIBezierPath = UIBezierPath(roundedRect: self.operationView.bounds, byRoundingCorners: [.topLeft, .topRight], cornerRadii: CGSize(width: 18, height: 18))
        let layer1: CAShapeLayer = CAShapeLayer()
        layer1.frame = self.operationView.bounds
        layer1.path = path.cgPath
        self.operationView.layer.mask = layer1
    }
    
    private func hideEmotionView() {
        self.emotionView?.removeFromSuperview()
        self.emotionFlag = false
        self.snp.remakeConstraints({maker in
            maker.left.top.right.equalTo(self.superview!)
            maker.bottom.equalTo(self.superview!.safeAreaLayoutGuide.snp.bottom)
            //maker.bottom.equalTo(self.superview!.snp.bottom)
        })
    }
    private func hideMultimediaView() {
        self.multimediaView?.removeFromSuperview()
        self.multimediaView = nil
        self.multimediaFlag = false
        self.snp.remakeConstraints({maker in
            maker.left.top.right.equalTo(self.superview!)
            maker.bottom.equalTo(self.superview!.safeAreaLayoutGuide.snp.bottom)
        })
    }
    
    
    
    @objc public func dismissKeyboardAndOperation() {
        if self.emotionFlag {
            self.hideEmotionView()
        }
        
        if self.multimediaFlag {
            self.hideMultimediaView()
        }
        
        self.textInput?.resignFirstResponder()
        
        if !self.keyboardShowFlag {
            self.snp.remakeConstraints({maker in
                maker.left.top.right.equalTo(self.superview!)
                maker.bottom.equalTo(self.superview!.safeAreaLayoutGuide.snp.bottom)
            })
        }
    }
    
    @objc private func imageButtonTouched(_ sender: UIButton) {
        self.dismissKeyboardAndOperation()
        if #available(iOS 14, *) {
            ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>.orayUIAppearance(false)
            var config = PHPickerConfiguration()
            config = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
            config.selectionLimit = 1 // default
            config.preferredAssetRepresentationMode = .current
            config.filter = .any(of: [.images , .livePhotos])
            
            let phPicker: PHPickerViewController = PHPickerViewController(configuration: config)
            phPicker.modalPresentationStyle = .fullScreen
            phPicker.delegate = self
            phPicker.view.backgroundColor = UIColor.red
            (self.superview!.next as! UIViewController).present(phPicker, animated: true, completion: nil)
            
        } else {
            let elcPicker: ELCImagePickerController = ELCImagePickerController()
            elcPicker.imagePickerDelegate = self
            elcPicker.maximumImagesCount = 1
            elcPicker.modalPresentationStyle = .fullScreen
            elcPicker.navigationBar.barTintColor = .orange
            //elcPicker.navigationBar.barStyle = .black
            elcPicker.navigationBar.isTranslucent = false
            let confirmButton = UIButton(type: .custom)
            confirmButton.frame = CGRect(x: 0, y: 0, width: 80, height: 40)
            confirmButton.setTitle("确定", for: .normal)
            let rightBar: UIBarButtonItem = UIBarButtonItem(customView: confirmButton)
            elcPicker.navigationBar.topItem!.rightBarButtonItem = rightBar
            //elcPicker.navigationItem.rightBarButtonItem = rightBar
//            let rightBar: UIBarButtonItem = UIBarButtonItem()
//            rightBar.title = "确定"
//            elcPicker.navigationBar.topItem!.rightBarButtonItem = rightBar
//            print(elcPicker.navigationBar.topItem!.rightBarButtonItem)
            (self.superview!.next as! UIViewController).present(elcPicker, animated: true, completion: nil)
        }
       
    }
    
    @objc private func invokeCameraButtonTouched(_ sender: UIButton) {
        self.dismissKeyboardAndOperation()
        
        let picker: UIImagePickerController = UIImagePickerController()
        
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            picker.sourceType = .camera
           
            picker.mediaTypes = [kUTTypeImage as String]
            picker.delegate = self
            picker.allowsEditing = false
        }
        picker.modalPresentationStyle = .fullScreen
        (self.superview!.next as! UIViewController).present(picker, animated: true, completion: nil)
    }
    
    private func isFriendOrMemberForMedia(mediaType: CommunicateMediaType)-> Bool {
        if self.destUnit!.isUser {
//            let user: IOrayUser = self.destUnit as! IOrayUser
//            if user.userStatus == .Offline {
//                self.makeToast("\(self.destUnit!.name)不在线，不能发送或接收视频语音", duration: 3, position: CSToastPositionCenter)
//                return false
//            }
        }
        else {
            let group: IOrayGroup = self.destUnit as! IOrayGroup
            if mediaType == .Video {
                if !group.memberList.contains(self.resourceCenter!.currentUserID) {
                    self.makeToast("你不在群\(self.destUnit!.name)里，不能发送或接收视频", duration: 3, position: CSToastPositionCenter)
                    return false
                }
            }
            else if mediaType == .Audio {
                if !group.memberList.contains(self.resourceCenter!.currentUserID) {
                    self.makeToast("你不在群\(self.destUnit!.name)里，不能发送或接收视频", duration: 3, position: CSToastPositionCenter)
                    return false
                }
            }
        }
        return true
    }
    
    @objc private func audioCallButtonTouched(_ sender: UIButton) {
        if !self.isFriendOrMemberForMedia(mediaType: .Audio) {
            return
        }
        if self.destUnit!.isUser {
            self.chatPanelDelegate?.requestMultimediaChatWithMeidaType?(mediaType: .Audio, communicateType: .Request, destUnit: self.destUnit!)
        }
        else {
            self.chatPanelDelegate?.requestMultimediaChatWithMeidaType?(mediaType: .GroupVideo, communicateType: .Request, destUnit: self.destUnit!)
        }
    }
    
    @objc private func videoCallButtonTouched(_ sender: UIButton) {
        if !self.isFriendOrMemberForMedia(mediaType: .Video) {
            return
        }
        
        if self.destUnit!.isUser {
            self.chatPanelDelegate?.requestMultimediaChatWithMeidaType?(mediaType: .Video, communicateType: .Request, destUnit: self.destUnit!)
        }
        else {
            self.chatPanelDelegate?.requestMultimediaChatWithMeidaType?(mediaType: .GroupVideo, communicateType: .Request, destUnit: self.destUnit!)
        }
    }
    private func updateTextInputHeight(_ inputHeight: CGFloat) {
        var height: CGFloat = inputHeight
        if height < 37.5 {
            height = 37.5
        }
        if height > 80 {
            height = 80.0
        }
        if height == 80.0 {
            self.textInput?.isScrollEnabled = true
        }
        else {
            self.textInput?.isScrollEnabled = false
        }
        
        let keyboardOffset: CGFloat = height - 37.5
        self.operationView.snp.remakeConstraints({maker in
            maker.left.equalTo(self.snp.left)
            maker.right.equalTo(self.snp.right)
            maker.bottom.equalTo(self.snp.bottom)
            maker.height.equalTo(self.operationViewHeight + keyboardOffset)
        })
        UIView.animate(withDuration: 0.02, animations: {
            self.layoutIfNeeded()
        })
        if self.textInput!.text.count > 0 {
            let bottom: NSRange = NSRange(location: self.textInput!.text.count - 1, length: 1)
            self.textInput?.scrollRangeToVisible(bottom)
        }
    }
    
    private func showTalkback(){
        if self.keyboardShowFlag {
            self.textInput?.resignFirstResponder()
        }
        
        if self.emotionFlag {
            self.hideEmotionView()
            
        }
        self.operationView.snp.remakeConstraints({maker in
            maker.left.equalTo(self.snp.left)
            maker.right.equalTo(self.snp.right)
            maker.bottom.equalTo(self.snp.bottom)
            maker.height.equalTo(self.operationViewHeight)
        })
        self.talkbackInvokeButton?.setBackgroundImage(UIImage(named: "open_btn_pre"), for: .normal)
        self.talkbackButton?.isHidden = false
        self.textInput?.isHidden = true
    }
    
    private func hideTalkback() {
        let calculateTextInputWidth: CGFloat = UIScreen.main.bounds.size.width - 5 * 10 - 24 * 3
        let sizeThatFitsTextView: CGSize = self.textInput!.sizeThatFits(CGSize(width: calculateTextInputWidth, height: CGFloat(MAXFLOAT)))
        self.updateTextInputHeight(sizeThatFitsTextView.height)
        self.talkbackInvokeButton?.setBackgroundImage(UIImage(named: "voice_btn"), for: .normal)
        self.textInput?.isHidden = false
        self.talkbackButton?.isHidden = true
    }
                       
    @objc private func talkbackInvokeButtonTouched(_ sender: UIButton) {
        self.talkbackInvokeFlag = !self.talkbackInvokeFlag
        if self.talkbackInvokeFlag {
           
            self.showTalkback()
            
        }
        else {
            self.hideTalkback()
        }
        
        if self.isSnapchat {
            self.disableSnapchat()
        }
    }
    
    public func tableView(_ tableView: UITableView, shouldShowMenuForRowAt indexPath: IndexPath) -> Bool {
        return true
    }
   
    @objc(setTextAtMemberList:) public func setTextAtMemberList(atMemberList: Array<IOrayUser>) {
        var textString: String = String()
        textString.append(self.textInput!.text)
        for i: Int in 0 ..< atMemberList.count {
            let user: IOrayUser = atMemberList[i]
            self.atMemberDic![user.ID] = user
            if i == 0 {
                if textString.count == 0 {
                    textString.append(user.name)
                }
                else {
                    textString.append(String(format: "%@", user.name))
                }
            }
            else {
                textString.append(String(format: " @%@", user.name))
            }
        }
        self.textInput?.text = textString
    }

    private func sendCommonMessageToUser(content: ChatBoxContent) {
        DispatchQueue.global(qos: .default).async {
            self.semaphore.wait()
            
            var model: UIChatRecordModel? = nil
            if content is TextChatBoxContent {
                model = UIChatRecordModel(context: content as! TextChatBoxContent, speaker: self.resourceCenter!.clientGlobalCache.currentUser, speakTime: Date(), destUser: self.destUnit!, sendIndicator: .SENDING, textColor: .black)
                model!.isSnapchat = false
            }
            else if content is SnapChatMessageBoxContent {
                model = UIChatRecordModel(context: (content as! SnapChatMessageBoxContent).chatBoxContent!, speaker: self.resourceCenter!.clientGlobalCache.currentUser, speakTime: Date(), destUser: self.destUnit!, textColor: .black, isSnapchat: true, snapchatId: (content as! SnapChatMessageBoxContent).id, snapchatCreatorId: self.resourceCenter!.currentUserID)
            }
            
            self.chatRecordsArray.append(model!)
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.beginUpdates()
                let newRecord: IndexPath = IndexPath(row: self.chatRecordsArray.firstIndex(where: {it in
                    return it as! NSObject == model!
                })!, section: 0)
                self.chatListTableView.insertRows(at: [newRecord], with: .right)
                self.chatListTableView.endUpdates()
            }
            let callback = { (finish: Bool, it: Any) in
                if finish {
                    model!.sendStatus = .SENDSUCCESS
                }
                else {
                    model!.sendStatus = .SENDFAILED
                }
                
                DispatchQueue.asyncRunningInMainQueue {
                    if model!.sendStatus == .SENDSUCCESS {
                        let sizeThatFitsTextView: CGSize = self.textInput!.sizeThatFits(CGSize(width: self.textInput!.frame.size.width, height: CGFloat(MAXFLOAT)))
                        self.updateTextInputHeight(sizeThatFitsTextView.height)
                    }
                    
                    let indexPath: IndexPath = IndexPath(row: self.chatRecordsArray.firstIndex(where: { it in
                        return it as! NSObject == model!
                    })!, section: 0)
                    self.chatListTableView.reloadRows(at: [indexPath], with: .none)
                    self.chatListTableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
                    self.semaphore.signal()
                }
            }
            
            self.resourceCenter!.clientOutter.sendChatMessageToUser(destUserID: self.destUnit!.ID, msg: content, callback: callback)
            
        }
    }
    private func sendCommonMessageToGroup(content: TextChatBoxContent) {
        DispatchQueue.global(qos: .default).async {
            self.semaphore.wait()
            let model: UIChatRecordModel = UIChatRecordModel(context: content, speaker: self.resourceCenter!.clientGlobalCache.currentUser, speakTime: Date(), destUser: self.destUnit!, sendIndicator: .SENDING, textColor: .black)
            model.isSnapchat = false
            self.chatRecordsArray.append(model)
            DispatchQueue.asyncRunningInMainQueue {
                self.chatListTableView.beginUpdates()
                
                let newRecord: IndexPath = IndexPath(row: self.chatRecordsArray.firstIndex(where: {it in
                    return it as! NSObject == model
                })!, section: 0)
                self.chatListTableView.insertRows(at: [newRecord], with: .right)
                self.chatListTableView.endUpdates()
            }
            
            self.resourceCenter!.clientOutter.sendGroupChatMessageToGroup(groupID: self.destUnit!.ID, msg: content, memberIds:self.getAtMemberIds() , callback: {(finish: Bool, it: Any) in
                if finish {
                    model.sendStatus = .SENDSUCCESS
                }
                else {
                    model.sendStatus = .SENDFAILED
                }
                DispatchQueue.asyncRunningInMainQueue {
                    if model.sendStatus == .SENDSUCCESS {
                        let sizeThatFitsTextView: CGSize = self.textInput!.sizeThatFits(CGSize(width: self.textInput!.frame.size.width, height: CGFloat(MAXFLOAT)))
                        self.updateTextInputHeight(sizeThatFitsTextView.height)
                    }
                    let indexPath: IndexPath = IndexPath(row: self.chatRecordsArray.firstIndex(where: { it in
                        return it as! NSObject == model
                    })!, section: 0)
                    self.chatListTableView.reloadRows(at: [indexPath], with: .none)
                    self.chatListTableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
                    self.semaphore.signal()
                }
            })
        }
    }
    
   
    private func getAtMemberIds() -> String {
        var memberIds: String = String()
        var rawText: String = ""
        DispatchQueue.syncRunningInMainQueue {
             rawText = self.textInput!.text
        }
        
        for tmpUser: IOrayUser in atMemberDic!.values {
            if rawText.contains("@\(tmpUser.name)") {
                memberIds.append("\(tmpUser.ID),")
            }
        }
        if memberIds.count > 0 {
            memberIds.remove(at: memberIds.endIndex)
        }
        atMemberDic!.removeAll()
        return memberIds
    }
    
    private func sendMessage(content: ChatBoxContent) {
        if !self.resourceCenter!.rapidPassiveEngine!.getSocketConnected {
            return
        }
        
        if !self.isFriendOrMember(chatType: self.isSnapchat ? .Snap : .Text) {
            return
        }
        
        if self.destUnit!.isUser {
            self.sendCommonMessageToUser(content: content)
        }
        else if self.destUnit!.unitType == .Group {
            self.sendCommonMessageToGroup(content: content as! TextChatBoxContent)
        }
    }
    @objc private func emotionSendButtonTouched(_ sender: UIButton) {
        if self.textInput!.text == "请输入消息..." || self.textInput!.text.isEmpty {
            return
        }
        
        
        let content: ChatBoxContent = self.isSnapchat ? self.textInput!.getSnapchatContent(createId: self.resourceCenter!.currentUserID, tag: nil)! : self.textInput!.getContent()!
        self.textInput?.clear()
        self.sendMessage(content: content)
    }
    
    public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        let content: ChatBoxContent = self.isSnapchat ? self.textInput!.getSnapchatContent(createId: self.resourceCenter!.currentUserID, tag: nil)! : self.textInput!.getContent()!
        self.textInput?.clear()
        self.sendMessage(content: content)
        return true
    }

    public func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let str : String = textView.text + text
        
        if str.count > 1000 {
            if text != "\n" {
                textView.text = String(str.prefix(1000))
                return false
            }
        }
        
        if text == "\n" {
            var content: ChatBoxContent? = nil
            if self.isSnapchat {
                content = self.textInput!.getSnapchatContent(createId: self.resourceCenter!.currentUserID, tag: nil)
            }
            else {
                content = self.textInput!.getContent()!
            }
            
            self.sendMessage(content: content!)
            self.operationView.snp.remakeConstraints({maker in
                maker.left.equalTo(self.snp.left)
                maker.right.equalTo(self.snp.right)
                maker.bottom.equalTo(self.snp.bottom)
                maker.height.equalTo(self.operationViewHeight)
            })
            self.textInput?.clear()
            return false
        }
        else if text == "@" && !self.destUnit!.isUser {
            self.chatPanelDelegate?.atOperationTriggered?()
        }
        return true
    }
    
   
    public func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true, completion: {
            let image: UIImage? = info[.originalImage] as? UIImage
            if image != nil {
                self.compressSendImage(img: image!)
            }
        })
    }
    
    private func compressSendImage(img: UIImage) {
        var sendingImage: UIImage? = nil
        if img.size.width > 800 {
            sendingImage = img.imageCompressForWidthScale(defineWidth: 500)
        }
        else {
            sendingImage = img
        }
        self.sendMessage(content: sendingImage!.getContent())
    }
    
    
    public func elcImagePickerController(_ picker: ELCImagePickerController!, didFinishPickingMediaWithInfo info: [Any]!) {
        picker.dismiss(animated: true, completion: {
            if info.count > 0 {
                for case let dic as Dictionary<UIImagePickerController.InfoKey, Any> in info {
                    if dic[UIImagePickerController.InfoKey.mediaType] as! String == ALAssetTypePhoto {
                        
                        let img: UIImage? = dic[UIImagePickerController.InfoKey.originalImage] as? UIImage
                        if img != nil {
                            var sendingImg: UIImage? = nil
                            if img!.size.width > 800 {
                                sendingImg = img!.imageCompressForWidthScale(defineWidth: 500)
                            }
                            else {
                                sendingImg = img
                            }
                            self.sendMessage(content: sendingImg!.getContent())
                        }
                    }
                }
            }
        })
    }
    
    public func elcImagePickerControllerDidCancel(_ picker: ELCImagePickerController!) {
        print(picker.navigationItem.rightBarButtonItem)
        picker.dismiss(animated: true, completion: nil)
    }
    
   
    
    @objc private func emotionSelected(_ sender: UIButton) {
        if self.textInput!.text == "请输入消息..." {
            self.textInput?.text = ""
            self.textInput?.textColor = .black
        }
        
        let oldText: NSMutableAttributedString = NSMutableAttributedString(attributedString: self.textInput!.attributedText)
        let emotionAttach: OrayTextAttachment = OrayTextAttachment(data: nil, ofType: nil)
        let index: Int = sender.tag
        emotionAttach.image = GlobalResourceManager.emotionImagesDictionary[UInt32(index)]
        emotionAttach.bounds = CGRect(x: emotionAttach.bounds.origin.x, y: emotionAttach.bounds.origin.y - 8, width: 25, height: 25)
        emotionAttach.emotionIndex = Int32(index)
        let textAttachmentString: NSAttributedString = NSAttributedString(attachment: emotionAttach)
        
        oldText.insert(textAttachmentString, at: oldText.length == 0 ? 0 : oldText.length)
        self.textInput?.attributedText = oldText
        
        let sizeThatFitsTextView: CGSize = self.textInput!.sizeThatFits(CGSize(width: self.textInput!.frame.size.width, height: CGFloat(MAXFLOAT)))
        self.updateTextInputHeight(sizeThatFitsTextView.height)
    }
    
    public func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == "请输入消息..." {
            textView.text = ""
            textView.textColor = .black
        }
    }
    
    public func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.count < 1 {
            textView.text = "请输入消息...";
            textView.textColor = UIColor(displayP3Red: 209/255.0, green: 209/255.0, blue: 209/255.0, alpha: 1)
        }
    }
    
    public func textViewDidChange(_ textView: UITextView) {
        let calculateTextInputWidth: CGFloat = UIScreen.main.bounds.size.width - 5 * 10 - 24 * 3
        let sizeThatFitsTextView: CGSize = self.textInput!.sizeThatFits(CGSize(width: calculateTextInputWidth, height: CGFloat(MAXFLOAT)))
        self.updateTextInputHeight(sizeThatFitsTextView.height)
    }
    
    @objc private func keyboardWillHideNotification(_ notification: Notification) {
        let userInfo = notification.userInfo
        let keyboardDuration: Double = userInfo![UIResponder.keyboardAnimationDurationUserInfoKey] as! Double
        self.snp.remakeConstraints({maker in
            maker.left.top.right.equalTo(self.superview!)
            maker.bottom.equalTo(self.superview!.safeAreaLayoutGuide.snp.bottom)
            //maker.bottom.equalTo(self.superview!.snp.bottom).offset(offset)
        })
        UIView.animate(withDuration: keyboardDuration, animations: {
            self.layoutIfNeeded()
        })
        
        self.keyboardShowFlag = false
    }
    @objc private func keyboardWillChangeFrameNotification(_ notification: Notification) {
        if !self.keyboardShowFlag {
            if self.emotionFlag {
                self.hideEmotionView()
            }
            
            if self.multimediaFlag {
                self.hideMultimediaView()
            }
        }
        
        let userInfo = notification.userInfo
        let rect: CGRect = userInfo![UIResponder.keyboardFrameEndUserInfoKey] as! CGRect
        self.keyboardHeight = rect.height
        let keyboardDuration: CGFloat = userInfo![UIResponder.keyboardAnimationDurationUserInfoKey] as! CGFloat
        
        
        self.snp.remakeConstraints({maker in
            maker.left.top.right.equalTo(self.superview!)
            maker.bottom.equalTo(self.superview!).offset(-keyboardHeight + offset)
        })
        UIView.animate(withDuration: TimeInterval(keyboardDuration), animations: {
            self.layoutIfNeeded()
        })
        self.keyboardShowFlag = true
        
    }
    
    private func fileRequestReceivedWithPrjId(projectId: NSString?, isOffline: Bool) {
        
    }
    
    private func sendFileOnline(filePath: String) {
        if !resourceCenter!.connected {
            return
        }
        
        var projectId: NSString? = nil
        self.resourceCenter!.rapidPassiveEngine!.fileOutter.beginSendFile(toUser: self.destUnit!.ID, filePath: filePath, withComments: nil, withProjectID: &projectId)
        self.fileRequestReceivedWithPrjId(projectId: projectId, isOffline: false)
        //let pointer : AutoreleasingUnsafeMutablePointer<NSString?> = AutoreleasingUnsafeMutablePointer.init(&projectId)
        //self.resourceCenter!.rapidPassiveEngine!.fileOutter.beginSendFile(toUser: self.destUnit!.ID, filePath: filePath, withComments: nil, withProjectID: pointer)
        //self.fileRequestReceivedWithPrjId(projectId: pointer.pointee, isOffline: false)
    }
    
    private func sendFileOffline(filePath: String) {
        if !self.resourceCenter!.connected {
            return
        }
        
        var projectId: NSString? = nil
        let sendingFileParams: SendingFileParas = SendingFileParas(packageSize: 2048, withSendSpans: 0)
        self.resourceCenter!.rapidPassiveEngine.fileOutter.beginSendFile(toUser: nil, filePath: filePath, withComments: Comment4OfflineFile.buildComment(userId: self.resourceCenter!.currentUserID, senderType: IOS), withProjectID: &projectId)
        self.fileRequestReceivedWithPrjId(projectId: projectId, isOffline: true)
    }
    
    @objc private func cancelRecord(_ sender: UIButton) {
        DispatchQueue.global(qos: .default).async {
            self.chatPanelDelegate?.stopRecordOnTalkback?()
        }
        self.multimediaManager!.audioMessageController.stopCapture()
    }
    
    @objc private func endRecord(_ sender: UIButton) {
        if !self.resourceCenter!.rapidPassiveEngine.getSocketConnected {
            return
        }
        
        if !self.isFriendOrMember(chatType: .AudioMsg) {
            return
        }
        
        DispatchQueue.global(qos: .default).async {
            self.chatPanelDelegate?.stopRecordOnTalkback?()
        }
        
        self.semaphore.wait()
        self.talkbackButton?.setTitle("按住说话", for: .normal)
        let audioMessage: AudioMessage? = self.multimediaManager!.audioMessageController.stopCapture()
        
        if audioMessage != nil {
            if self.destUnit!.isUser {
                self.resourceCenter!.clientOutter.sendAudioMessageToUnit(targetUnitId: self.destUnit!.ID, audioMessage: audioMessage!, unitType: .User)
            }
            else {
                
            }
            let model: UIAudioMessageRecordModel = UIAudioMessageRecordModel(spkUser: self.resourceCenter!.clientGlobalCache.currentUser, destUnit: self.destUnit!, audioMessage: audioMessage!, spkClientType: IOS, spkDate: audioMessage!.creationTime)
            if self.destUnit!.unitType == .User || self.destUnit!.unitType == .Group {
                DispatchQueue.asyncRunningInMainQueue {
                    self.chatListTableView.beginUpdates()
                    self.chatRecordsArray.append(model)
                    let newRecord: IndexPath = IndexPath(row: self.chatRecordsArray.count - 1, section: 0)
                    self.chatListTableView.insertRows(at: [newRecord], with: .right)
                    self.chatListTableView.endUpdates()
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
    
    private func enableSnapchat() {
        self.operationView.backgroundColor = .systemPink
        self.superview?.backgroundColor = .systemPink
        self.invokeMoreButton?.setImage(UIImage(named: "close_btn(1)"), for: .normal)
        self.isSnapchat = true
        
        
        if self.talkbackInvokeFlag {
            self.hideTalkback()
            self.talkbackInvokeFlag = false
            
        }
    }
    
    private func disableSnapchat(){
        self.operationView.backgroundColor = .white
        self.superview?.backgroundColor = .white
        self.invokeMoreButton?.setImage(UIImage(named: "more_btn_nor"), for: .normal)
        self.isSnapchat = false
    }
    
    @objc private func snapchatTouched(_ sender: UIButton) {
        self.enableSnapchat()
        self.hideMultimediaView()
    }
    
    public func tableView(_ tableView: UITableView, willSelectRowAt indexPath: IndexPath) -> IndexPath? {
        return nil
    }
    
    public func acceptFileRequestTouched(sender: AnyObject, projectId: String, fileName: String) {
        self.resourceCenter!.clientOutter.sendAcceptFileRequestToUser(projectId: projectId, fileName: fileName)
    }
    
    
    public override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.textInput?.resignFirstResponder()
    }
    
    @objc public func loadLastWordsData() {
        if SystemSettings.singleton.loadLastWordsWhenChatFormOpened {
            if self.destUnit!.lastWordsRecord != nil {
                if self.destUnit!.lastWordsRecord!.chatType == .File {
                    let sample: FileChatBoxContent = FileChatBoxContent()
                    let chatBoxContent: FileChatBoxContent = sample.deserialize(from: self.destUnit!.lastWordsRecord!.content!) as! FileChatBoxContent
                    
                    let speaker: IOrayUser = self.resourceCenter!.clientGlobalCache.getUserByID(self.destUnit!.lastWordsRecord!.speakerId)
                    self.semaphore.wait()
                    let record: UIFileTransferRecordModel = UIFileTransferRecordModel(prjId: chatBoxContent.fileInfo!.projectId!, speakUser: speaker, destUnit: self.destUnit!, fileName: chatBoxContent.fileInfo!.fileName!, fileSize: Int64(chatBoxContent.fileInfo!.fileSize), date: self.destUnit!.lastWordsRecord!.chatContent!.getMessageChatTime(), fileTransStatus: chatBoxContent.fileInfo!.fileTransferStatus, spkClientType: AllDevice)
                    
                    record.savedPath = chatBoxContent.fileInfo!.savedPath
                    record.disrupttedType = chatBoxContent.fileInfo!.disrupptedType
                    self.chatRecordsArray.append(record)
                    let splitMsg: String = ""
                    self.chatRecordsArray.append(splitMsg)
                    DispatchQueue.asyncRunningInMainQueue {
                        self.chatListTableView.reloadData()
                        self.semaphore.signal()
                    }
                }
                
                if self.destUnit!.lastWordsRecord!.chatType == .Text && self.destUnit!.lastWordsRecord!.content != nil && self.destUnit!.lastWordsRecord!.content!.count != 0 {
                    let sample: TextChatBoxContent = TextChatBoxContent()
                    let chatBoxContent: TextChatBoxContent = sample.deserialize(from: self.destUnit!.lastWordsRecord!.content!) as! TextChatBoxContent
                    let speaker: IOrayUser = self.resourceCenter!.clientGlobalCache.getUserByID(self.destUnit!.lastWordsRecord!.speakerId)
                    self.semaphore.wait()
                    let record: UIChatRecordModel = UIChatRecordModel(context: chatBoxContent, speaker: speaker, speakTime: self.destUnit!.lastWordsRecord!.chatContent!.getMessageChatTime(), destUser: self.destUnit!, textColor: .gray)
                    self.chatRecordsArray.append(record)
                    let splitMsg: String = ""
                    self.chatRecordsArray.append(splitMsg)
                    DispatchQueue.asyncRunningInMainQueue {
                        self.chatListTableView.reloadData()
                        self.semaphore.signal()
                    }
                }
                
                if self.destUnit!.lastWordsRecord!.chatType == .AudioMsg {
                    let sample: AudioChatBoxContent = AudioChatBoxContent()
                    let audioChat: AudioChatBoxContent = sample.deserialize(from: self.destUnit!.lastWordsRecord!.content!) as! AudioChatBoxContent
                    let speak: IOrayUser = self.resourceCenter!.clientGlobalCache.getUserByID(self.destUnit!.lastWordsRecord!.speakerId)
                    self.semaphore.wait()
                    let model: UIAudioMessageRecordModel = UIAudioMessageRecordModel(spkUser: speak, destUnit: self.destUnit!, audioMessage: audioChat.audioMessage!, spkClientType: AllDevice, spkDate: self.destUnit!.lastWordsRecord!.chatContent!.getMessageChatTime())
                    
                    self.chatRecordsArray.append(model)
                    let splitMsg: String = ""
                    self.chatRecordsArray.append(splitMsg)
                    DispatchQueue.asyncRunningInMainQueue {
                        self.chatListTableView.reloadData()
                        self.semaphore.signal()
                    }
                }
                
                if self.destUnit!.lastWordsRecord!.chatType == .Snap {
                    let sample: SnapChatMessageBoxContent = SnapChatMessageBoxContent()
                    let snapchat: SnapChatMessageBoxContent = sample.deserialize(from: self.destUnit!.lastWordsRecord!.content!) as! SnapChatMessageBoxContent
                    let speak: IOrayUser = self.resourceCenter!.clientGlobalCache.getUserByID(self.destUnit!.lastWordsRecord!.speakerId)
                    self.semaphore.wait()
                    let model: UIChatRecordModel = UIChatRecordModel(context: snapchat.chatBoxContent!, speaker: speak, speakTime: snapchat.getMessageChatTime(), destUser: self.destUnit!, textColor: .black, isSnapchat: true, snapchatId: snapchat.id, snapchatCreatorId: snapchat.creatorId)
                    self.chatRecordsArray.append(model)
                    let splitMsg: String = ""
                    self.chatRecordsArray.append(splitMsg)
                    DispatchQueue.asyncRunningInMainQueue {
                        self.chatListTableView.reloadData()
                        self.semaphore.signal()
                    }
                }
            }
        }
    }
    
   
    @objc(appendMessageFromUser:usingColor:msg:) public func appendMessageFromUser(userName: String, color: UIColor?, msg: String) {
        let showTime: Date = Date()
        let dateFormat: DateFormatter = DateFormatter()
        dateFormat.dateFormat = "yyyy-MM-dd HH:mm:ss zzz"
        self.semaphore.wait()
        self.chatRecordsArray.append(String(format: "%@  %@", userName, dateFormat.string(from: showTime)))
        self.chatRecordsArray.append(msg)
        DispatchQueue.asyncRunningInMainQueue {
            let indexPath: IndexPath = IndexPath(row: self.chatRecordsArray.count - 1, section: 0)
            self.chatListTableView.reloadRows(at: [indexPath], with: .automatic)
            self.semaphore.signal()
        }
    }
    
    @objc(appendSysMessage:) public func appendSysMessage(msg: String) {
        self.appendMessageFromUser(userName: "系统", color: nil, msg: msg)
    }
        
   
    
    private func showMultimediaView() {
        var multimeddiaViewHeight: CGFloat = 95
        let showSnapChat: Bool = self.destUnit!.unitType == .User && self.destUnit!.ID != self.resourceCenter!.currentUserID
        if showSnapChat {
            multimeddiaViewHeight = 160
        }
        
        if self.multimediaView == nil {
            self.multimediaView = UIView()
            
        }
        
        self.invokeImageButton = UIButton(type: .custom)
        self.multimediaView?.addSubview(self.invokeImageButton!)
        self.invokeImageButton?.setImage(UIImage(named: "album_btn_icon"), for: .normal)
        self.invokeImageButton?.addTarget(self, action: #selector(imageButtonTouched(_:)), for: .touchUpInside)
        self.invokeImageButton?.setTitle("相册", for: .normal)
        self.invokeImageButton?.setTitleColor(UIColor(displayP3Red: 156/255.0, green: 156/255.0, blue: 156/255.0, alpha: 1), for: .normal)
        self.invokeImageButton?.titleLabel?.font = UIFont.systemFont(ofSize: 13)
        self.invokeImageButton?.contentHorizontalAlignment = .center
        self.invokeImageButton?.titleEdgeInsets = UIEdgeInsets(top: 65, left: -50, bottom: 0, right: 0)
        self.invokeImageButton?.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: -self.invokeImageButton!.titleLabel!.bounds.size.width)
        
        
        self.invokeCameraButton = UIButton(type: .custom)
        self.multimediaView?.addSubview(self.invokeCameraButton!)
        self.invokeCameraButton?.setImage(UIImage(named: "shot_btn_icon"), for: .normal)
        self.invokeCameraButton?.addTarget(self, action: #selector(invokeCameraButtonTouched(_:)), for: .touchUpInside)
        self.invokeCameraButton?.setTitle("拍摄", for: .normal)
        self.invokeCameraButton?.setTitleColor(UIColor(displayP3Red: 156/255.0, green: 156/255.0, blue: 156/255.0, alpha: 1), for: .normal)
        self.invokeCameraButton?.titleLabel?.font = UIFont.systemFont(ofSize: 13)
        self.invokeCameraButton?.contentHorizontalAlignment = .center
        self.invokeCameraButton?.titleEdgeInsets = UIEdgeInsets(top: 65, left: -50, bottom: 0, right: 0)
        self.invokeCameraButton?.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: -self.invokeCameraButton!.titleLabel!.bounds.size.width)
        
        self.invokeAudioCallButton = UIButton(type: .custom)
        self.multimediaView?.addSubview(self.invokeAudioCallButton!)
        self.invokeAudioCallButton?.setImage(UIImage(named: "conversation_btn_icon"), for: .normal)
        self.invokeAudioCallButton?.addTarget(self, action: #selector(audioCallButtonTouched(_:)), for: .touchUpInside)
        self.invokeAudioCallButton?.setTitle("语音", for: .normal)
        self.invokeAudioCallButton?.setTitleColor(UIColor(displayP3Red: 156/255.0, green: 156/255.0, blue: 156/255.0, alpha: 1), for: .normal)
        self.invokeAudioCallButton?.titleLabel?.font = UIFont.systemFont(ofSize: 13)
        self.invokeAudioCallButton?.contentHorizontalAlignment = .center
        self.invokeAudioCallButton?.titleEdgeInsets = UIEdgeInsets(top: 65, left: -50, bottom: 0, right: 0)
        self.invokeAudioCallButton?.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: -self.invokeAudioCallButton!.titleLabel!.bounds.size.width)
        
        if self.groupChatFlag {
            self.invokeAudioCallButton?.isHidden = true
        }
      
        
        self.invokeVideoCallButton = UIButton(type: .custom)
        self.multimediaView?.addSubview(self.invokeVideoCallButton!)
        self.invokeVideoCallButton?.setImage(UIImage(named: "video_btn_icon"), for: .normal)
        self.invokeVideoCallButton?.addTarget(self, action: #selector(videoCallButtonTouched(_:)), for: .touchUpInside)
        self.invokeVideoCallButton?.setTitle("视频", for: .normal)
        self.invokeVideoCallButton?.setTitleColor(UIColor(displayP3Red: 156/255.0, green: 156/255.0, blue: 156/255.0, alpha: 1), for: .normal)
        self.invokeVideoCallButton?.titleLabel?.font = UIFont.systemFont(ofSize: 13)
        self.invokeVideoCallButton?.contentHorizontalAlignment = .center
        self.invokeVideoCallButton?.titleEdgeInsets = UIEdgeInsets(top: 65, left: -50, bottom: 0, right: 0)
        self.invokeVideoCallButton?.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: -self.invokeVideoCallButton!.titleLabel!.bounds.size.width)
        
        
        if self.destUnit!.ID == self.resourceCenter!.currentUserID {
            self.invokeAudioCallButton?.isHidden = true
            self.invokeVideoCallButton?.isHidden = true
        }
        
        let multimediaButtons: Array = [self.invokeImageButton, self.invokeCameraButton, self.invokeVideoCallButton, self.invokeAudioCallButton]
        multimediaButtons.snp.distributeViewsAlong(axisType: .horizontal, fixedItemLength: 50, leadSpacing: 30, tailSpacing: 30)
        
        if showSnapChat {
            self.invokeSnapchatButton = UIButton(type: .custom)
            self.multimediaView?.addSubview(self.invokeSnapchatButton!)
            self.invokeSnapchatButton?.setImage(UIImage(named: "snapchat_btn_icon"), for: .normal)
            self.invokeSnapchatButton?.addTarget(self, action: #selector(snapchatTouched(_:)), for: .touchUpInside)
            self.invokeSnapchatButton?.setTitle("悄悄话", for: .normal)
            self.invokeSnapchatButton?.setTitleColor(UIColor(displayP3Red: 156/255.0, green: 156/255.0, blue: 156/255.0, alpha: 1), for: .normal)
            self.invokeSnapchatButton?.titleLabel?.font = UIFont.systemFont(ofSize: 13)
            self.invokeSnapchatButton?.contentHorizontalAlignment = .center
            self.invokeSnapchatButton?.titleEdgeInsets = UIEdgeInsets(top: 65, left: -85, bottom: 0, right: 0)
            self.invokeSnapchatButton?.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: -self.invokeSnapchatButton!.titleLabel!.bounds.size.width)
            
            self.invokeSnapchatButton?.snp.remakeConstraints({maker in
                maker.top.equalTo(self.invokeImageButton!.snp.bottom).offset(30)
                maker.left.equalTo(self.invokeImageButton!.snp.left)
                maker.height.equalTo(50)
            })
        }
        
        self.multimediaFlag = true
        self.superview!.addSubview(self.multimediaView!)
        self.snp.remakeConstraints({maker in
            maker.left.top.right.equalTo(self.superview!)
            maker.bottom.equalTo(self.superview!.snp.bottom).offset(-multimeddiaViewHeight - offset)
        })
        
        self.multimediaView!.snp.remakeConstraints({maker in
            maker.left.right.equalTo(self)
            maker.top.equalTo(self.snp.bottom).offset(-offset)
            maker.height.equalTo(multimeddiaViewHeight + offset)
        })
    }
    
    @objc private func moreButtonTouched(_ sender: UIButton) {
        if self.isSnapchat {
            self.disableSnapchat()
            return
        }
        
        if self.keyboardShowFlag {
            self.textInput?.resignFirstResponder()
            if self.emotionFlag {
                self.hideEmotionView()
            }
            self.showMultimediaView()
        }
        else {
            if !self.multimediaFlag {
                if self.emotionFlag {
                    self.hideEmotionView()
                }
                
                self.showMultimediaView()
            }
            else {
                self.hideMultimediaView()
            }
        }
    }
    
    private func showEmotionView(){
        self.emotionFlag = true
        self.superview?.addSubview(self.emotionView!)
        self.snp.remakeConstraints({maker in
            maker.left.top.right.equalTo(self.superview!)
            maker.bottom.equalTo(self.superview!.snp.bottom).offset(-300)
        })
        self.emotionView?.snp.remakeConstraints({maker in
            maker.left.right.equalTo(self)
            maker.top.equalTo(self.snp.bottom).offset(-offset)
            maker.height.equalTo(300)
        })
        
        self.emotionScrollView!.snp.remakeConstraints({maker in
            maker.top.left.right.equalTo(self.emotionView!)
            maker.bottom.equalTo(self.emotionView!).offset(-80)
        })
        self.emotionView?.bringSubviewToFront(self.emotionSendButton!)
        self.emotionSendButton?.backgroundColor = .blue
        self.emotionSendButton?.snp.remakeConstraints({maker in
            maker.top.equalTo(self.emotionScrollView!.snp.bottom).offset(10)
            maker.right.equalTo(self.emotionView!.snp.right).offset(-10)
            maker.height.equalTo(30)
            maker.width.equalTo(80)
        })
    }
    
    @objc private func emotionButtonTouched(_ sender: UIButton) {
        if self.keyboardShowFlag {
            self.textInput?.resignFirstResponder()
            if self.multimediaFlag {
                self.hideMultimediaView()
            }
            
            self.showEmotionView()
        }
        else {
            if !self.emotionFlag {
                if self.multimediaFlag {
                    self.hideMultimediaView()
                }
                self.talkbackButton?.isHidden = true
                self.textInput?.isHidden = false
                self.talkbackInvokeButton?.setBackgroundImage(UIImage(named: "voice_btn"), for: .normal)
                self.showEmotionView()
            }
            else {
                self.hideEmotionView()
            }
        }
    }
    
    @objc(chatRecordHeadImageTouchedWithSpeakUser:) public func chatRecordHeadImageTouchedWithSpeakUser(speaker: IOrayUser) {
        self.chatPanelDelegate?.chatCellHeadImageTouchedForUserChat?(user: speaker)
    }
    
    @objc(snapchatTouchedWithSpeakUser:)public func snapchatTouchedWithSpeakUser(model: UIChatRecordModel) {
        DispatchQueue.global(qos: .default).async {
            //当snap消息被用户查看之后，那么要删除已经保存的snap消息，并且设置lastword为不可见
            self.chatPanelDelegate?.snapchatMessageTouchedToRead?(snapchatId: model.snapchatId!)
        }
        
        self.semaphore.wait()
        self.resourceCenter!.localChatRecordPersister!.deleteSnapChatRecordBy(spkId: model.speaker!.ID, friendId: resourceCenter!.currentUserID, occurTime: model.chatBoxContent!.getMessageChatTime())
       
        
        let value: UIChatRecordModel = self.chatRecordsArray.first(where: { it in
            return (it is UIChatRecordModel) && (it as! UIChatRecordModel).snapchatId == model.snapchatId
        }) as! UIChatRecordModel
        value.isClick = true
        let snapTimer: Timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(doTimer(_:)), userInfo: value, repeats: true)
        self.snapTimerArray.append(snapTimer)
        
        DispatchQueue.asyncRunningInMainQueue {
            let indexPath: IndexPath = IndexPath(row: self.chatRecordsArray.firstIndex(where: {it in
                return (it is UIChatRecordModel) && it as! UIChatRecordModel == model
            })!, section: 0)
            self.chatListTableView.reloadRows(at: [indexPath], with: .none)
            self.semaphore.signal()
        }
        
        self.resourceCenter!.clientOutter.snapchatMessageRead(messageID: model.snapchatId!, messageCreateID: model.snapchatCreatorId!)
    }
    
    @objc private func doTimer(_ timer: Timer) {
        self.semaphore.wait()
        let value: UIChatRecordModel = timer.userInfo as! UIChatRecordModel
        if value.isSnapchat && value.isClick && value.snapchatTime > 0 {
            
            value.snapchatTime = value.snapchatTime - 1
            let indexPath: IndexPath = IndexPath(row: self.chatRecordsArray.firstIndex(where: {it in
                return (it is UIChatRecordModel) && (it as! UIChatRecordModel) == value
            })!, section: 0)
            self.chatListTableView.reloadRows(at: [indexPath], with: .none)
            
        }
        else {
            
            let index: Int? = self.chatRecordsArray.firstIndex(where: {it in
                return (it is UIChatRecordModel) && it as! UIChatRecordModel == value
            });
            if index != nil {
                let indexPath: IndexPath? = IndexPath(row:index!, section: 0)
                self.chatRecordsArray.remove(at: indexPath!.row)
                self.chatListTableView.deleteRows(at: [indexPath!], with: .none)
            }
            timer.invalidate()
            self.snapTimerArray.removeAll(where: {it in
                return it == timer
            })
        }
        self.semaphore.signal()
    }
    
    private func closeAllTimer() {
        for it: Timer in self.snapTimerArray {
            it.invalidate()
        }
        
        self.snapTimerArray.removeAll()
    }
    
    deinit {
        self.closeAllTimer()
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let fileRecordTableViewCell: String = "fileRecordTableViewCell"
        let chatRecordTableViewCell: String = "chatRecordTableViewCell";
        let audioMessageTableViewCell: String = "audioMessageTableViewCell"
        
        var item: Any? = nil
        item = self.chatRecordsArray[indexPath.row]
        var cell: UITableViewCell? = nil
        
        if type(of: item!) == UIChatRecordModel.self || type(of: item!) == Optional<UIChatRecordModel>.self || type(of: item!) == String.self {
            cell = tableView.dequeueReusableCell(withIdentifier: chatRecordTableViewCell, for: indexPath)
            
            if cell == nil {
                cell = ChatRecordCell(currentUser: self.resourceCenter!.clientGlobalCache.currentUser, style: .default, reuseIdentifier: chatRecordTableViewCell)
            }
            else {
            
                (cell as! ChatRecordCell).currentUser = self.resourceCenter!.clientGlobalCache.currentUser
            }
            
            (cell as! ChatRecordCell).setRecordDataModel(model: item as AnyObject)
            (cell as! ChatRecordCell).delegate = self
        }
        else if type(of: item!) == UIFileTransferRecordModel.self || type(of: item!) == Optional<UIFileTransferRecordModel>.self {
            cell = tableView.cellForRow(at: indexPath)
            if cell == nil {
                cell = FileTransferRecordCell(model: item as! UIFileTransferRecordModel, reuseIdentifier: fileRecordTableViewCell, localCache: self.resourceCenter!.clientGlobalCache)
            }
            else {
                (cell as! FileTransferRecordCell).updateCellWithModel(model: item as! UIFileTransferRecordModel)
            }
            
            (cell as! FileTransferRecordCell).delegate = self
        }
        else if type(of: item!) == UIAudioMessageRecordModel.self || type(of: item!) == Optional<UIAudioMessageRecordModel>.self {
            cell = tableView.dequeueReusableCell(withIdentifier: audioMessageTableViewCell, for: indexPath)
            if cell == nil {
                cell = AudioMessageRecordCell(style: .default, reuseIdentifier: audioMessageTableViewCell)
            }
            
            (cell as! AudioMessageRecordCell).model = item as? UIAudioMessageRecordModel
            (cell as! AudioMessageRecordCell).delegate = self
        }
        
        return cell!
    }
    
    @objc(audioMessageButtonTouched:audioMessageAnimationButton:) public func audioMessageButtonTouched(audioMessage: AudioMessage, senderButton: AudioMessageAnimationButton) {
        if AudioMessageAnimationButton.activePlayingButton != nil {
            if AudioMessageAnimationButton.activePlayingButton == senderButton {
                self.audioMessageButtonTouched = true
                self.multimediaManager?.audioMessageController.audioMessagePlayer.stop({
                    AudioMessageAnimationButton.activePlayingButton?.stopImageAnimation(callback: {
                        AudioMessageAnimationButton.activePlayingButton = nil
                    })
                })
            }
            else {
                self.audioMessageButtonTouched = true
                AudioMessageAnimationButton.activePlayingButton?.stopImageAnimation(callback: {
                    AudioMessageAnimationButton.activePlayingButton = senderButton
                    DispatchQueue.asyncRunningInMainQueue {
                        senderButton.startImageAnimation()
                        self.multimediaManager?.audioMessageController.audioMessagePlayer.play(audioMessage)
                    }
                })
            }
        }
        else {
            AudioMessageAnimationButton.activePlayingButton = senderButton
            AudioMessageAnimationButton.activePlayingButton?.startImageAnimation()
            self.multimediaManager?.audioMessageController.audioMessagePlayer.play(audioMessage)
        }
    }
    
    @objc(fileViewLongPressEventWithSender:inCell:gesture:withModel:)public func fileViewLongPressEventWithSender(view: UIView, cell: UITableViewCell, longPressGesture: UILongPressGestureRecognizer, model: UIFileTransferRecordModel) {
        cell.becomeFirstResponder()
        self.forwardModel = model
        
        let menu: UIMenuController = UIMenuController.shared
        let forward: UIMenuItem = UIMenuItem(title: "转发", action: #selector(forwardFile(_:)))
        let rect: CGRect = cell.convert(view.frame, to: self.chatListTableView)
        menu.setTargetRect(rect, in: self.chatListTableView)
        menu.menuItems = [forward]
        menu.setMenuVisible(true, animated: true)
    }
    
    @objc private func forwardFile(_ sender: UIMenuItem) {
        if !self.isFriendOrMember(chatType: .File) {
            return
        }
        
        self.chatPanelDelegate?.forwardFileEvent?(fileModel: forwardModel)
    }
    
    public func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.chatRecordsArray.count
    }
}
