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
    ContinueForOMCS = 0,
    //
    // Summary:
    //     丢弃消息
    DiscardForOMCS = 1
}ActionTypeOnChannelIsBusyForOMCS;



typedef enum
{
    // Summary:
    //     登录成功
    SucceedForOMCS = 0,
    //
    // Summary:
    //     登录失败
    FailedForOMCS = 1,
    //
    // Summary:
    //     已在其它地方登陆
    HadLoggedOnForOMCS = 2
} LogonResultForOMCS;


typedef enum
{
    //接收方拒绝接受
    RejectAcceptingForOMCS = 0,
    //自己主动取消
    ActiveCancelForOMCS = 1,
    //对方取消
    DestCancelForOMCS = 2,
    //对方掉线
    DestOfflineForOMCS = 3,
    //与对方的可靠的P2P通道关闭
    ReliableP2PChannelClosedForOMCS = 4,
    //网络中断、自己掉线
    SelfOfflineForOMCS = 5,
    //自己系统内部错误，如文件读取失败
    InnerErrorForOMCS = 6,
    //对方系统内部错误,如文件读取失败
    DestInnerErrorForOMCS = 7
} FileTransDisrupttedTypeForOMCS;

typedef enum
{
    // Summary:
    //     如果P2P通道存在，则使用P2P通道传送；否则，经过服务器中转。
    P2PChannelFirstForOMCS = 0,
    //
    // Summary:
    //     经过服务器中转，不使用P2P通道。
    TransferByServerForOMCS = 1,
    //
    // Summary:
    //     使用P2P通道。如果P2P通道不存在，则丢弃消息。
    ByP2PChannelForOMCS = 2
}ChannelModeForOMCS;

typedef enum
{
    // Summary:
    //     通过服务器中转
    TransferByServerNoP2PForOMCS = 0,
    //
    // Summary:
    //     丢弃消息
    DiscardNoP2PForOMCS = 1
}ActionTypeOnNoP2PChannelForOMCS;



