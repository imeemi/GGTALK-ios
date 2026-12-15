//
//  IBrige4Client.swift
//  TalkBase
//
//  Created by Lawrence Zhang on 2021/5/28.
//

import Foundation
import ESFramework_M

import TalkCommon

/// <summary>
/// ClientHandler 通过 IBrige4ClientOutter 将接收到的消息传递给IClientOutter，已触发对应的事件。
/// </summary>onSocketDisconnected
@objc public protocol IBridge4Client {
    @objc(onNetworkUnavailability) func onNetworkUnavailability()
    @objc(onRelogonCompletedWithResponse:) func onRelogonCompletedWithResponse(logonResponse: LogonResponse)
    @objc(onSocketDisconnected) func onSocketDisconnected()
    @objc(onBeingPushedOut) func onBeingPushedOut()
    @objc(onConnectionInterrupted) func onConnectionInterrupted()
    @objc(onConnectionRebuildStart) func onConnectionRebuildStart()
    @objc(onVibrationReceivedBy:) func onVibrationReceivedBy(sourceUserID: String)
    @objc(onInptingNotifyReceivedBy:) func onInptingNotifyReceivedBy(sourceUserID: String)
    @objc(onChatMessageReceivedBy:chatContext:) func onChatMessageReceivedBy(sourceUserId: String, chatContext:ChatBoxContent);
    //-(void)onFriendAddedBy:(NSString*)sourceUserID;
    @objc(onGroupChatMessageReceivedBy:inGroup:content:) func onGroupChatMessageReceivedBy(broadcasterID: String, groupId:String, content:ChatBoxContent)
    @objc(onOrgChatMessageReceivedBy:inOrg:content:) func onOrgChatMessageReceivedBy(broadcasterID: String, orgID: String, content:ChatBoxContent)
    @objc(onMediaCommunicateReceivedBy:meidaType:communicateType:tag:handleOnDeviceType:) func onMediaCommunicateReceivedBy(sourceUserID: String, meidaType:CommunicateMediaType, communicateType:CommunicateType, tag: String, ctype: ClientTypeEnum)
    @objc(onEchoMessageReceivedFromClientType:sourceUser:meidaType: communicateType:tag:) func onEchoMessageReceivedFromClientType(cType:ClientTypeEnum, sourceUserId:String, meidaType:CommunicateMediaType, communicateType:CommunicateType, tag: String)
    @objc(onChatMessageEchoReceivedFromClientType:sourceUserId:content:) func onChatMessageEchoReceivedFromClientType(cType:ClientTypeEnum, sourceUserId: String, content:ChatBoxContent)
    @objc(onSendingFileRequestReceivedFromUser:clientType:fileContent:echoFlag:) func onSendingFileRequestReceivedFromUser(senderUserId: String, clientType:ClientTypeEnum,data:FileChatBoxContent, isEcho: Bool)
    @objc(onRecieveAudioMessageFromUser:clientType:auidoContent:echoFlag:) func onRecieveAudioMessageFromUser(senderUserId: String, ctype: ClientTypeEnum, auidoContent:AudioChatBoxContent, isEcho: Bool)
    @objc(onOfflineFileResultReceivedBy:fileName:accept:) func onOfflineFileResultReceivedBy(sourceUserID: String, fileName:String, accept: Bool)
    @objc(onSystemMessageReceivedBy:inUnit:msgType:content:msgMode:onTime:) func onSystemMessageReceivedBy(sourceUserID: String, receiverUnitID:String, sysMsgType:Int, content: Data, useOfflineMessageMode: Bool, offlineMsgOccurTime: Date?)
    @objc(onSystemMessageInOrgReceivedBy:inOrg:msgType:content:msgMode:onTime:) func onSystemMessageInOrgReceivedBy(sourceUserID: String, orgID: String, sysMsgType: Int, content:Data, useOfflineMessageMode: Bool, offlineMsgOccurTime: Date?)
    @objc(onFileDistrupptedOnAcceptFromUser:audienceId:project:distrupptedType:) func onFileDistrupptedOnAcceptFromUser(speakerId: String, audienceId:String, project:TransferingProject, distrupptedType:FileTransDisrupttedType)
    @objc(onFileDistrupptedOnSendToUser:audienceId:project: distrupptedType:) func onFileDistrupptedOnSendToUser(speakerId: String, audienceId: String, project:TransferingProject, distrupptedType:FileTransDisrupttedType)
    @objc(onAcceptFileTransferCompleted:audienceId:project:) func onAcceptFileTransferCompleted(speakerId:String, audienceId: String, project:TransferingProject)
    @objc(onAcceptFileTransferStarting:audienceId:project:) func onAcceptFileTransferStarting(speakerId:String, audienceId:String, project:TransferingProject)
    @objc(onSendingFileTransferStarting:audienceId:project:) func onSendingFileTransferStarting(speakerId: String, audienceId:String, project:TransferingProject)
    @objc(onSendFileTransferCompleted:audienceId:project:) func onSendFileTransferCompleted(speakerId:String, audienceId:String, project:TransferingProject)
    @objc(onRemoveGroupBan4UserInGroupReceived:) func onRemoveGroupBan4UserInGroupReceived(groupId: String)
    @objc(onGroupBan4UserReceivedWithOperator:group:banTime:comment:) func onGroupBan4UserReceivedWithOperator(operatorId:String, groupId:String, banTimeMins: Double, comment: String)
    @objc(onGroupBan4AllUsersReceived:inGroup:) func onGroupBan4AllUsersReceived(tag:String, groupId: String)
    @objc(onRemoveGroupBanReceived:) func onRemoveGroupBanReceived(groupId: String)

    //-(void)onFileDistrupptedFromUser:(NSString*)senderId fileChatBox:(FileChatBoxContent*)box;

    @objc(onSnapchatReadBy:content:) func onSnapchatReadBy(sourceUserID: String, snapchatRead:SnapChatReadBoxContent)
    @objc(onSnapchatBy:content:) func onSnapchatBy(sourceUserID: String, message: SnapChatMessageBoxContent)
    @objc(onUserStateChanged:) func onUserStateChanged(state:UserFunctionState)
}
