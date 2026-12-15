//
//  UIFriendListSelectionViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/8/18.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"


NS_ASSUME_NONNULL_BEGIN
typedef void(^dismissCallback)(NSArray<id<IOrayTalkUnit>>* array, UIFileTransferRecordModel* forwardFileModel);
@interface UnitListSelectionViewController : OrayTalkBaseViewController
@property(nonatomic, strong)dismissCallback callback;
@property(nonatomic, strong)UIFileTransferRecordModel* fileModel;
@end

NS_ASSUME_NONNULL_END
