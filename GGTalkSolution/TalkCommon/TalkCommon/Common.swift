//
//  Common.swift
//  TalkCommon
//
//  Created by Lawrence Zhang on 2021/7/26.
//

import Foundation

@objc public enum ChatRecordSendingStatus: Int32 {
    case OLDSEND = 0
    case SENDING = 1
    case SENDSUCCESS = 2
    case SENDFAILED = 3
}

@objc public enum PlatformType: Int32 {
    case PC = 0
    case WebQQ = 1
    case iPhone = 2
    case android = 3
}
@objc public enum UserFunctionState: Int32 {
    case Normal = 0
    case Frozen = 1
    case NoSpeaking = 2
    case StopUsing = 3
}

@objc public enum JoinGroupResult: Int32
{
    case Succeed = 0
    case NotExist
}

@objc public enum ChatItemUserStatus: Int32
{
    case QMe = 1
    case Online = 2
    case Away = 3
    case Busy = 4
    case DontDisturb = 5
    case OffLine = 6
}

@objc public enum OperationInformationType : Int32
{
    case SendSmmsCode = 10
    case GetSmmsCode = 19
    case ResetPassword = 20
    case GetUserPhone = 22
    case ChangeMyPhone = 23
    case CreateGroupId = 24
    case UserStateChanged = 1111
}

@objc public enum SmsCodeCommand : Int32
{
    case Register = 0
    case ResetPassword = 1
    case ChangePhone = 2
    case DismissGroup = 3
}

@objc public enum ChangeMyPhoneResult : Int32
{
    case Succeed = 0
    case PhoneExisted = 1
    case UserNotExist = 2
    case Error = 3
    case ExceedMaxNumber = 4
}

@objc public enum AppleDeviceModelType: Int32
{
    case Simulator
    case AirPods
    case AppleTV2ndGeneration
    case AppleTV3rdGeneration
    case AppleTV4thGeneration
    case AppleTV4K
    case AppleWatch1stGeneration
    case AppleWatchSeries1
    case AppleWatchSeries2
    case AppleWatchSeries3
    case HomePod
    case iPad
    case iPad2
    case iPad3rdGeneration
    case iPad4rdGeneration
    case iPadAir
    case iPadAir2
    case iPadPro129Inch
    case iPadPro97Inch
    case iPad5thGeneration
    case iPadPro129Inch2ndGeneration
    case iPadPro105Inch
    case iPadMini
    case iPadMini2
    case iPadMini3
    case iPadMini4
    case iPhone4S
    case iPhone5
    case iPhone5C
    case iPhone5S
    case iPhone6Plus
    case iPhone6S
    case iPhone6SPlus
    case iPhoneSE
    case iPhone7
    case iPhone7Plus
    case iPhone8
    case iPhone8Plus
    case iPhoneX
    case iPodTouch
    case iPodTouch2ndGeneration
    case iPodTouch3rdGeneration
    case iPodTouch4thGeneration
    case iPodTouch5thGeneration
    case iPodTouch6thGeneration
    case UnkonwnDeviceType
}
@objc public enum AddFriendResult : Int32
{
    case Succeed = 0
    case NotExist
    case InBlackList
    case Failed
}
@objc public enum ChangePasswordResult: Int32
{
    case Succeed = 0
    case OldPasswordWrong
    case UserNotExist
}


@objc public enum ChatRecordTimeScope: Int32
{
    case RecentWeek = 0
    case RecentMonth
    case Recent3Month
    case AllChatRecords
}


@objc public enum ChatMessageType: Int32 {
    case Undefined = -1
    case Text = 0
    case File
    case AudioMsg
    case Snap
}
/// <summary>
/// 交互媒体的类型。
/// </summary>
@objc public enum CommunicateMediaType: Int32
{
   case Video = 0
   case Audio
   case RemoteHelp
   case RemoteControl
   case RemoteDisk
   case GroupVideo = 7
}


/// <summary>
/// 交互的类型。比如 请求视频会话，同意视频会话，拒绝视频会话，终止视频会话
/// </summary>
@objc public enum CommunicateType : Int32
{
    case Request = 0
    case Agree
    case Reject
    case Terminate
    case Busy
}

@objc public enum ContactsCareType: Int32
{
    /// <summary>
    /// 所有人。
    /// </summary>
    case All = 0
    
    /// <summary>
    /// 仅好友。好友之外的联系人的资料需手动更新，或第一次打开聊天框的时候更新。
    /// </summary>
    case FriendsOnly
    
    /// <summary>
    /// 都不关心。所有联系人的资料都需手动更新，或第一次打开聊天框的时候更新。
    /// </summary>
    case None
}


@objc public enum CreateGroupResult: Int32
{
    case Succeed = 0
    case Existed
}

@objc public enum OrayUnitType: Int32 {
    case User = 0
    case Group = 1
    case Org = 2
}

@objc public enum OrayUserStatus: Int32 {
    case Online = 2
    case Away = 3
    case Busy = 4
    case DontDisturb = 5
    case Offline = 6
    case Hide = 7
}

@objc public enum OrayGroupType: Int32 {
    /// <summary>
    /// 相当于QQ的群。
    /// </summary>
    case Common = 0
    /// <summary>
    /// 相当于QQ的讨论组。
    /// </summary>
    case Discuss
    /// <summary>
    /// 语音聊天室。
    /// </summary>
    case Audio
    /// <summary>
    /// 视频会议
    /// </summary>
    case VideoMeeting

}

@objc public enum OrayUserState: Int32 {
    case normal = 0
    case frozen
    case noSpeaking
    case stopUsing
}


@objc public enum GroupChangedType: Int32
{
    /// <summary>
    /// 成员的资料发生变化
    /// </summary>
    case MemberInfoChanged = 0
    /// <summary>
    /// 组的资料（如组名称、公告等）发生变化
    /// </summary>
    case InfoChanged
    case SomeoneJoin
    case SomeoneQuit
    /// <summary>
    /// 某人被彻底删除。
    /// </summary>
    case SomeoneDeleted
    case GroupDeleted
    /// <summary>
    /// 自己被移除目标组
    /// </summary>
    case MyselfBeRemovedFromGroup
    /// <summary>
    /// 自己被拖进目标组
    /// </summary>
    case MyselfBePulledIntoGroup
    /// <summary>
    /// 其他人被移除目标组
    /// </summary>
    case OtherBeRemovedFromGroup
    /// <summary>
    /// 其他人被拖进目标组
    /// </summary>
    case OtherBePulledIntoGroup
}
