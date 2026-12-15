//
//  GroupMemberVideoChatSelectionViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2020/12/13.
//  Copyright © 2020 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "OrayTalkBaseViewController.h"
#import <Toast/Toast.h>
#import "OrayTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN
@protocol GroupMemberVideoChatSelectionViewControllerDelegate <NSObject>
-(void)groupMemebersSeleted:(NSArray<NSString*>*)selectedMemberIds;
@end

@interface GroupMemberVideoChatSelectionViewController : OrayTalkBaseViewController
@property(nonatomic, strong)id<IOrayTalkGroup> selectedGroup;
@property(nonatomic, weak)id<GroupMemberVideoChatSelectionViewControllerDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
