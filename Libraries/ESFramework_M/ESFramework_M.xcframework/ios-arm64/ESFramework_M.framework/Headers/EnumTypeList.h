//
//  ActionTypeOnChannelIsBusy.h
//  ESPlus
//
//  Created by Zhang, Lawrence on 13-12-8.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

typedef enum
{
    // Summary:
    //     继续发送（排队）。
    Continue = 0,
    //
    // Summary:
    //     丢弃消息
    Discard = 1
}ActionTypeOnChannelIsBusy;



typedef enum
{
    // Summary:
    //     登录成功
    Succeed = 0,
    //
    // Summary:
    //     登录失败
    Failed = 1,
    //
    // Summary:
    //     已在其它地方登陆
    HadLoggedOn = 2
} LogonResult;


typedef enum
{
    //接收方拒绝接受
    RejectAccepting = 0,
    //自己主动取消
    ActiveCancel = 1,
    //对方取消
    DestCancel = 2,
    //对方掉线
    DestOffline = 3,
    //与对方的可靠的P2P通道关闭
    ReliableP2PChannelClosed = 4,
    //网络中断、自己掉线
    SelfOffline = 5,
    //自己系统内部错误，如文件读取失败
    InnerError = 6,
    //对方系统内部错误,如文件读取失败
    DestInnerError = 7,
    AnswerFileRequestOnOtherDevice = 8
} FileTransDisrupttedType;

typedef enum
{
    // Summary:
    //     如果P2P通道存在，则使用P2P通道传送；否则，经过服务器中转。
    P2PChannelFirst = 0,
    //
    // Summary:
    //     经过服务器中转，不使用P2P通道。
    TransferByServer = 1,
    //
    // Summary:
    //     使用P2P通道。如果P2P通道不存在，则丢弃消息。
    ByP2PChannel = 2
}ChannelMode;

typedef enum
{
    // Summary:
    //     通过服务器中转
    TransferByServerNoP2P = 0,
    //
    // Summary:
    //     丢弃消息
    DiscardNoP2P = 1
}ActionTypeOnNoP2PChannel;

typedef enum {
    AllDevice = -1,
    ServerSide = 0,
    DOTNET = 1,
    Android = 2,
    WebSocket = 3,
    IOS = 4,
    Xamarin = 6,
    WebSocket_SSL = 7,
    WxWebSocket = 8,
    Others = 9
}ClientTypeEnum;


