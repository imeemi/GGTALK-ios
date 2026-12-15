//
//  PublicEnum.h
//  ESStreamFramework
//
//  Created by Zhang, Lawrence on 1/21/15.
//  Copyright (c) 2015 Oray. All rights reserved.
//

typedef enum MultimediaDeviceType
{
    Camera = 0,
    Microphone,
    Desktop,
    WhiteBoard,
    MicroMessage
} MultimediaDeviceType;

typedef enum
{
    OMCSDotNet = 0,
    OMCSAndriod = 1,
    OMCSiOS = 2,
    OMCSUnknown = 3
} OMCSMachineType;

typedef enum
{
    //内置听筒
    ESReceiver = 0,
    //扬声器喇叭
    ESSpeaker = 1,
    //耳机
    ESHeadset = 2,
    //蓝牙耳机
    ESBluetooth = 3
}ESSpeakerType;


typedef enum ConnectResult
{
    MediaConnectSucceed = 0,
    Timeout,
    TargetUserOffline,
    Denied,
    DeviceInvalid,
    MultimediaManagerNotInitialized,
    ExceptionOccured,
    StreamSelfOffline,
    ChannelUnavailable,
    CantConnectRepeatly,
    DeviceUnauthorized
} ConnectResult;

typedef enum ESMultimediaChatType
{
    AudioChat = 0,
    VideoAndAudioChat
} ESMultimediaChatType;


// Summary:
//     连接器与目标多媒体设备之间连接断开的原因。
typedef enum ConnectorDisconnectedType
{
    // Summary:
    //     Guest(连接器)掉线。
    GuestOffline = 0,
    //
    // Summary:
    //     Owner(设备)掉线。
    OwnerOffline = 1,
    //
    // Summary:
    //     Guest(连接器)主动断开到设备的连接。
    GuestActiveDisconnect = 2,
    //
    // Summary:
    //     Owner(设备)主动断开Guest(连接器)到设备连接。
    OwnerActiveDisconnect = 3,
    //
    // Summary:
    //     试用超时。
    TrialTimeout = 4
} ConnectorDisconnectedType;
