//
//  UIViewControllerProtocols.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/31.
//
import TalkCommon
import Foundation
@objc public protocol IChatForm {
    @objc var unitId: String {
        get
    }
    
    @objc(myselfOffline) optional func myselfOffline()
    
    @objc(friendStateChangedByID:status:) optional func friendStateChangedByID(friendId: String, newStatus:OrayUserStatus)
    
    @objc(friendInfoChanged:) optional func friendInfoChanged(user:IOrayUser)
    @objc(unitCommentNameChanged:) optional func unitCommentNameChanged(unit: IOrayUnit)
    @objc(myInfoChanged:) optional func myInfoChanged(my: IOrayUser)
    @objc(refreshUI) optional func refreshUI()
    @objc optional var ownerVC: UIViewController? { get set }
}


@objc public protocol IFriendChatForm: IChatForm {
    @objc(handleVibration) optional func handleVibration()
    @objc(handleInputingNotify) optional func handleInputingNotify()
    @objc(onRemovedFromFriend) optional func onRemovedFromFriend()
    @objc(handleFriendAddedNotify) optional func handleFriendAddedNotify()
    @objc(handleChatMessage:) optional func handleChatMessage(chatInfo:ChatBoxContent)
    @objc(handleSnapchatMessage:) optional func handleSnapchatMessage(content:SnapChatMessageBoxContent)
    @objc(handleSnapchatRead:) optional func handleSnapchatRead(snapchatRead:SnapChatReadBoxContent)
    @objc(handleUserStateChanged:) optional func handleUserStateChanged(state:UserFunctionState)
    @objc(handleOfflineFileResultReceived:accept:) optional func handleOfflineFileResultReceived(fileName: String, accept:Bool)
    @objc(handleOfflineChatMessage:) optional func handleOfflineChatMessage(chatInfo:ChatBoxContent)
    @objc(handleMediaCommunicate:commType:withTag:handleOnDeviceType:isEcho:) optional func handleMediaCommunicate(mediaType: CommunicateMediaType, communicateType:CommunicateType, tag: String, handleOnDeviceType:ClientTypeEnum, echoFlag: Bool)
    @objc(handleOnlineFileRequestFromUser:senderType:fileChatContent:echoFlag:) optional func handleOnlineFileRequestFromUser(senderId: String,  senderType:ClientTypeEnum, fileChatContent:FileChatBoxContent, echoFlag:Bool)
    @objc(handleAudioMessageFromUser:senderType:audioChatContent:echoFlag:) optional func handleAudioMessageFromUser(senderId:String, senderType:ClientTypeEnum, audioChatContent:AudioChatBoxContent, echoFlag:Bool)
    @objc(handleOnlineFileRecieveInterrupted:disrupttedType:) optional func handleOnlineFileRecieveInterrupted(prj:TransferingProject, disrupttedType:FileTransDisrupttedType);
    @objc(handleOnlineFileSendInterrupted:disrupttedType:) optional func handleOnlineFileSendInterrupted(prj:TransferingProject, disrupttedType:FileTransDisrupttedType)
    @objc(handleStartRecieveFileTrans:) optional func handleStartRecieveFileTrans(prj:TransferingProject)
    @objc(handleStartSendFileTrans:) optional func handleStartSendFileTrans(prj:TransferingProject);
    @objc(handleFileRecieveCompleted:) optional func handleFileRecieveCompleted(prj:TransferingProject)
    @objc(handleFileSendCompleted:) optional func handleFileSendCompleted(prj:TransferingProject)
    @objc(handleEchoMessage:) optional func handleEchoMessage(data:ChatBoxContent)
}

@objc public protocol IChatFormViewController {
    @objc(getAddFriendRequestListViewController) func getAddFriendRequestListViewController()->UIViewController?
    @objc(getAddGroupRequestListViewController) func getAddGroupRequestListViewController()->UIViewController?
    @objc(getUserInformationViewControllerByUserId:) func getUserInformationViewController(userId: String) -> UIViewController?
    @objc(getChatRecordViewControllerByUnitID:) func getChatRecordViewControllerByUnitID(unitId: String)->UIViewController?
    @objc(getViewControllerByUnitID:creationFlag:) func getViewControllerByUnitId(unitId: String, creationFlag:Bool)-> IChatForm?
    @objc(getAllViewControllers) func getAllViewControllers()-> Array<IChatForm>?
    @objc(onNewMessageToUnit:) func onNewMessageToUnit(unitId: String)
    @objc(focusOnFormWithUnitID:) func focusOnFormWithUnitID(unitId: String)
    @objc(popupThenFocusOnFormWithUnitID:) func popupThenFocusOnFormWithUnitID(unitId: String)
    @objc(getExistedControllerByUnitID:) func getExistedControllerByUnitID(unitId: String) -> IChatForm?
    @objc(getMediaCommunicateChatViewController:createInd:) func getMediaCommunicateChatViewController(unitId: String, createInd: Bool)-> IFriendChatForm?
    
    @objc(initWitchResourceCenter:navigationController:) func initWitchResourceCenter(resource: ResourceCenter<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>, navigationController:UINavigationController)
    @objc(getMediaCommunicateGroupChatViewController:chatHostId:attendees:createGroupMediaVCInd:) optional func getMediaCommunicateGroupChatViewController(mediaGroupId: String, chatHostId: String?, attendees:Array<String>?, createGroupMediaVCInd: Bool) -> IGroupChatForm?
    @objc(clearMediaCommunicateGroupChatViewController:) optional func clearMediaCommunicateGroupChatViewController(mediaGroupId: String)
    @objc(clearMediaCommunicateChatViewController:) func clearMediaCommunicateChatViewController(unitId: String?)
    @objc(dismissMediaCommunicateChatViewController:)func dismissMediaCommunicateChatViewController(unitId: String)
}

@objc public protocol IGroupChatForm: IChatForm {
    @objc(handleBePulledIntoGroupNotifyByOperator:) optional func handleBePulledIntoGroupNotifyByOperator(operatorId: String)
    @objc(onGroupChangedToType:operator:toUser:) optional func onGroupChangedToType(type:GroupChangedType, operatorId:String, userId: String)
    @objc(handleGroupChatMessage:content:) optional func handleGroupChatMessage(broadcasterId: String, content:ChatBoxContent)
    @objc(handleOfflineGroupChatMessage:content:) optional func handleOfflineGroupChatMessage(broadcasterId: String, content:ChatBoxContent)
    @objc(handleBan4UserInGroupBy:banTime:comment:) optional func handleBan4UserInGroupBy(operatorId:String, banTimeMins:Double, comment:String)
    @objc(handleRemoveBan4UserInGroup) optional func handleRemoveBan4UserInGroup()
    @objc(handleGroupBanAllUsersInGroupWithComment:) optional func handleGroupBanAllUsersInGroupWithComment(comment: String)
    @objc(handleRemoveGroupBanAllUsersInGroup) optional func handleRemoveGroupBanAllUsersInGroup()
    @objc(handleMediaCommunicateGroupChatWithSourceUserId:meidaType:commType:withTag:handleOnDeviceType:isEcho:) optional func handleMediaCommunicateGroupChat(sourceUserId:String, mediaType: CommunicateMediaType, communicateType:CommunicateType, tag: String, handleOnDeviceType:ClientTypeEnum, echoFlag: Bool)
    
}
@objc public protocol IUserNameGetter {
    @objc(getUserNameByID:) func getUserNameById(userId: String) -> String
}

@objc public protocol IOrgChatForm: IChatForm {
    @objc(handleOrgChatMessage:content:) func handleOrgChatMessage(broadcastId: String, content:ChatBoxContent)
    @objc(handleOfflineOrgChatMessage:content:time:) func handleOfflineOrgChatMessag(broadcastId: String, content:ChatBoxContent, msgOccureTime: Date)
}
