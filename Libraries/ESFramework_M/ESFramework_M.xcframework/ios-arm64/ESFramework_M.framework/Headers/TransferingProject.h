//
//  TransferingProject.h
//  ESFramework
//
//  Created by Zhang, Lawrence on 5/11/14.
//  Copyright (c) 2014 Zhang, Lawrence. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface TransferingProject : NSObject

//接受者的UserID
@property (nonatomic, copy) NSString* accepterID;
//初始值为BeginSendFile方法的comment参数的值
@property (nonatomic, copy) NSString* comment;
//对象昂的UserID
//@property (nonatomic, copy) NSString* destUserID;
//拒绝接受文件的原因，或者文件传输中断原因的详细描述
@property (nonatomic, copy) NSString* fileTransDisrupttedCause;
//表示当前用户是发送者还是接受者
@property (nonatomic) BOOL isSender;
//文件是否已经开始传输
@property (atomic) BOOL isTransfering;
//接收方保存文件夹的路径
@property (nonatomic, copy) NSString* localSavePath;
//保存再本地内存中的tag
@property (nonatomic, copy) NSObject* localTag;
//发送方发送文件的最后修改日期
@property (nonatomic, strong) NSDate* originLastUpdateTime;
//发送方发送文件的全路径
@property (nonatomic, copy) NSString* originPath;
@property (nonatomic, copy) NSString* projectID;
//发送者的UserID
@property (nonatomic, copy) NSString* senderID;
//传送开始时间
@property (nonatomic, strong) NSDate* timeStarted;
//要传送文件的总大小
@property (nonatomic) unsigned long long totalSize;


- (id)initWithProjectID:(NSString *)prjID
         originFilePath:(NSString *)theOriginFilePath
originFileLastUpdateTime:(NSDate *)theOriginFileLastUpdateTime
               accepter:(NSString *)theAccepterID
                 sender:(NSString *)theSenderID
               fileSize:(unsigned long long)theFileSize
          sendIndicator:(BOOL)sendIndicator
           withComments:(NSString *)theComment;

@end
