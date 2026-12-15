//
//  customizeOutter.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 13-12-23.
//  Copyright (c) 2013年 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "EnumTypeList.h"
#import "BaseOutter.h"

//Block定义,可作为方法参数,作为回调函数使用
//   ex:
//     如果为TimeoutException，表示超时没有回；如果为HandingException，表示处理方在处理时抛出异常。只有为null时，response参数才有效。
//
//   response:
//     回复消息
//
//   tag:
//     状态数据
typedef void (^CallbackHandler)(NSException *ex, NSData *response, id tag);


@interface CustomizeOutter : BaseOutter
- (id)init __attribute__((unavailable("Not support")));
// Summary:
//     向服务器提交请求信息，并返回服务器的应答信息。如果超时没有应答则将抛出Timeout异常。
//
// Parameters:
//   informationType:
//     自定义请求信息的类型
//
//   info:
//     请求信息
//
// Returns:
//     服务器的应答信息
- (NSData *)queryWithInformationType : (int)informationType
                            withInfo : (NSData *)info error:(NSError **)err;
- (NSData *)queryWithInformationType : (int)informationType
                            withInfo : (NSData *)info withMsgIndex : (uint *)msgIndex error:(NSError **)err;
//
// Summary:
//     向在线目标用户或服务器提交请求信息，并返回应答信息。如果目标用户不在线，或超时没有应答则将抛出TimeoutException。如果对方在处理请求时出现未捕获的异常，则该调用会抛出HandingException。
//
// Parameters:
//   targetUserID:
//     接收并处理请求消息的目标用户ID。如果为null，表示信息接收者为服务端。
//
//   informationType:
//     自定义请求信息的类型
//
//   info:
//     请求信息
//
// Returns:
//     应答信息
/*
- (NSData *)queryToUser:(NSString *) targetUserID
           withInformationType: (int) informationType
               withInfo: (NSData *)info error:(NSError **)err;
- (NSData *)queryToUser:(NSString *) targetUserID
    withInformationType: (int) informationType
               withInfo: (NSData *)info withMsgIndex:(uint *)msgIndex error:(NSError **)err;*/
//
// Summary:
//     回复异步调用。向在线目标用户或服务器提交请求信息，当收到应答信息或超时时，将回调CallbackHandler Block。
//
// Parameters:
//   targetUserID:
//     接收并处理请求消息的目标用户ID。如果为null，表示信息接收者为服务端。
//
//   informationType:
//     自定义请求信息的类型
//
//   info:
//     请求信息
//
//   handler:
//     用于处理回复信息的Block
//
//   tag:
//     携带的状态数据，将被传递给回调Block handler
/*
- (void)queryToUser:(NSString *)targetUserID
       withInformationType:(int)informationType
           withInfo:(NSData *)info
    callbackHandler:(CallbackHandler) handler
            withTag:(id)tag;
- (void)queryToUser:(NSString *)targetUserID
withInformationType:(int)informationType
           withInfo:(NSData *)info
    callbackHandler:(CallbackHandler) handler
            withTag:(id)tag withMsgIndex:(uint *)msgIndex;*/
//
// Summary:
//     向服务器发送信息。
//
// Parameters:
//   informationType:
//     自定义信息类型
//
//   info:
//     信息
- (void)sendWithInformationType: (int)informationType
                       withInfo:(NSData  *)info error:(NSError **)err;

- (void)sendWithInformationType:(int)informationType withInfo:(NSData *)info withMsgIndex:(uint *)msgIndex error:(NSError **)err;
//
// Summary:
//     向在线用户targetUserID发送信息。
//
// Parameters:
//   targetUserID:
//     接收消息的目标用户ID
//
//   informationType:
//     自定义信息类型
//
//   info:
//     信息
- (void)sendToUser:(NSString *)targetUserID
withInformationType:(int)informationType
          withInfo:(NSData *)info error:(NSError **)err;
- (void)sendToUser:(NSString *)targetUserID
withInformationType:(int)informationType
          withInfo:(NSData *)info withMsgIndex:(uint *)msgIndex error:(NSError **)err;

//
// Summary:
//     向在线用户或服务器发送信息。
//
// Parameters:
//   targetUserID:
//     接收消息的目标用户ID。如果为null，表示接收者为服务器。
//
//   informationType:
//     自定义信息类型
//
//   post:
//     是否采用Post模式发送消息
//
//   action:
//     当通道繁忙时所采取的动作
//   err:同步发送返回的错误消息，如果post为false时，表明是同步发送，有可能会出现超时错误
- (void)sendToUser:(NSString *)targetUserID withInformationType:(int)informationType withInfo:(NSData *)info
 withPostIndicator:(BOOL)post
withActionIndicator:(ActionTypeOnChannelIsBusy)action error:(NSError **)err;

- (void)sendToUser:(NSString *)targetUserID withInformationType:(int)informationType withInfo:(NSData *)info
 withPostIndicator:(BOOL)post
withActionIndicator:(ActionTypeOnChannelIsBusy)action withMsgIndex:(uint *)msgIndex error:(NSError **)err;

//
// Summary:
//     向在线用户或服务器发送大的数据块信息。直到数据发送完毕，该方法才会返回。如果担心长时间阻塞调用线程，可考虑异步调用本方法。
//
// Parameters:
//   targetUserID:
//     接收消息的目标用户ID。如果为null，表示接收者为服务器。
//
//   informationType:
//     自定义信息类型
//
//   blobInfo:
//     大的数据块信息
//
//   fragmentSize:
//     分片传递时，片段的大小
- (void)sendBlobToUser:(NSString *)targetUserID withInformationType:(int)informationType
          withBlobInfo:(NSData *)blobInfo
      withFragmentSize:(uint)fragmentSize;
- (void)sendBlobToUser:(NSString *)targetUserID withInformationType:(int)informationType
          withBlobInfo:(NSData *)blobInfo
      withFragmentSize:(uint)fragmentSize withMsgIndex:(uint *)msgIndex;

//
// Summary:
//     向在线用户或服务器发送信息，并等待其ACK。当前调用线程会一直阻塞，直到收到ACK；如果超时都没有收到ACK，则将抛出TimeoutException。
//
// Parameters:
//   targetUserID:
//     接收消息的目标用户ID。如果为null，表示信息接收者为服务端。
//
//   informationType:
//     自定义信息类型
//
//   info:
//     信息
- (void)sendCertainlyToUser : (NSString *)targetUserID withInformationType:(int)informationType withInfo:(NSData *)data;
- (void)sendCertainlyToUser : (NSString *)targetUserID withInformationType:(int)informationType withInfo:(NSData *)data withMsgIndex:(uint *)msgIndex;
@end
