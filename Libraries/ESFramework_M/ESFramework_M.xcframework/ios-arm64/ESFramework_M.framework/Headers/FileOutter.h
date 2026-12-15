//
//  FileOutter.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 5/11/14.
//  Copyright (c) 2014 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "FileOutterDelegate.h"
#import "FileTransferingDelegate.h"
#import "TransferingProject.h"
#import "SendingFileParas.h"
#import "BaseOutter.h"
#import <UIKit/UIImage.h>
#import <UIKit/UIImagePickerController.h>

@interface FileOutter : BaseOutter
- (id)init __attribute__((unavailable("Not support")));
@property (nonatomic, weak)NSMutableArray<id<FileOutterDelegate>>* fileOutterDelegates;
//该事件暴露了所有正在接受的文件（夹）的实时状态
@property (nonatomic, weak)NSMutableArray<id<FileTransferingDelegate>>* fileReceivingDelegates;
//该事件暴露了所有正在发送的文件（夹）的实时状态
@property (nonatomic, weak)NSMutableArray<id<FileTransferingDelegate>>* fileSendingDelegates;
//当一个续传项超过多长事件没有被使用，则将其移除，同时删除对应的临时文件（夹）。单位：秒。默认值:300。如果值小于等于0，表示不使用续传功能.
@property (nonatomic)int TTL4ResumedFileItem;
//如接收方同意接受文件，则调用该方法。
//path:存储文件的路径，如果存在同名的文件，将覆盖
- (void)beginReceiveFile : (NSString *)projectID savedPath:(NSString *)path;
- (void)beginReceiveFile:(NSString *)projectID savedPath:(NSString *)path withMsgIndex:(uint *)msgIndex;
////如接收方同意接受文件，则调用该方法。
//path:存储文件的路径，如果存在同名的文件，将覆盖
//allowResume:如果买足条件，是否启用续传
- (void)beginReceiveFile:(NSString *)projectID savedPath:(NSString *)path resumeIndicator:(BOOL)allowResume;
- (void)beginReceiveFile:(NSString *)projectID savedPath:(NSString *)path resumeIndicator:(BOOL)allowResume withMsgIndex:(uint *)msgIndex;
/// <summary>
/// 发送方准备发送文件（夹）。目标用户必须在线。如果对方同意接收，则后台会自动发送文件（夹）；如果对方拒绝接收，则会取消发送。（通过FileResponseReceived事件，可以得知对方是否同意接收。）
/// </summary>
- (void)beginSendFileToUser : (NSString *)accepterID filePath:(NSString *)path withComments:(NSString *)comment withProjectID:(NSString **)projectID;
- (void)beginSendFileToUser : (NSString *)accepterID filePath:(NSString *)path withComments:(NSString *)comment withProjectID:(NSString **)projectID witMsgIndex:(uint *)msgIndex;

- (void)beginSendFileToUser:(NSString *)accepterID filePath:(NSString *)path withComments:(NSString *)comment witParameters:(SendingFileParas *)paras withProjectID:(NSString *__autoreleasing *)projectID;
- (void)beginSendFileToUser:(NSString *)accepterID filePath:(NSString *)path withComments:(NSString *)comment witParameters:(SendingFileParas *)paras withProjectID:(NSString *__autoreleasing *)projectID withMsgIndex:(uint *)msgIndex;

- (void)beginSendImageToUser:(NSString *)accepterID withImage:(UIImage *)image withComments:(NSString *)comment withProjectID:(NSString **)projectID withReferenceURL:(NSURL *)url;
- (void)beginSendImageToUser:(NSString *)accepterID withImage:(UIImage *)image withComments:(NSString *)comment   withProjectID:(NSString **)projectID withReferenceURL:(NSURL *)url withMsgIndex:(uint *)msgIndex;


- (void)beginSendImageToUser:(NSString *)accepterID withImage:(UIImage *)image
                withComments:(NSString *)comment  withParameters:(SendingFileParas *)paras withProjectID:(NSString *__autoreleasing *)projectID withReferenceURL:(NSURL *)url;
- (void)beginSendImageToUser:(NSString *)accepterID withImage:(UIImage *)image
                withComments:(NSString *)comment withParameters:(SendingFileParas *)paras withProjectID:(NSString *__autoreleasing *)projectID withReferenceURL:(NSURL *)url withMsgIndex:(uint *)msgIndex;

//取消所有正在传送的项目（包括未被接收方回复的传送项目)
- (void)cancelAllTransfering;
//主动取消正在发送/接受的文件(包括未被接收方回复的传送项目), 并通知对方;
- (void)cancelTransferingWithProjectID : (NSString *)projectID;

//主动取消正在发送/接受的文件(包括未被接收方回复的传送项目)， 并通知对方;
- (void)cancelTransferingWithProjectID:(NSString *)projectID withReasone:(NSString *)cause;
//取消与目标用户相关的正在传送的项目（包括未被接收方回复的传送项目）
//如果destUserID为nil, 则表示取消所有正在传送的项目
- (void)cancelTransferingAboutDestUser : (NSString *)destUserID;
//获取与目标用户相关的所有文件传送项目的projectID列表（包括未被接收方回复的传送项目）
//destUserID,目标用户ID， 如果为nil,则表示获取所有正在传送项目的projectID;
- (NSArray *)getTransferingAboutDestUser : (NSString *)destUserID;
//接收方如果拒绝接受文件，则调用此方法
- (void)rejectFileWithProjectID : (NSString *)projectId;
- (void)rejectFileWithProjectID : (NSString *)projectId withMsgIndex:(uint *)msgIndex;
//接收方如果拒绝接受文件，则调用此方法
- (void)rejectFileWithProjectID:(NSString *)projectId rejectReason:(NSString *)cause;
- (void)rejectFileWithProjectID:(NSString *)projectId rejectReason:(NSString *)cause withMsgIndex:(uint *)msgIndex;
//获取正在发送/接受中的文件传送项目（包括未被接收方回复的传送项目），如果不存在目标项目，则返回nil
- (TransferingProject *)getTransferingWithProjectID:(NSString *)projectID;
@end
