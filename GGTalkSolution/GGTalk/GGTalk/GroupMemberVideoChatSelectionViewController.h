//
//  GroupMemberVideoChatSelectionViewController.h

//
//  Created by Lawrence Zhang on 2020/12/13.
//  Copyright © 2020 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "GGTalkBaseViewController.h"
#import <Toast/Toast.h>
#import "GGTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN
@protocol GroupMemberVideoChatSelectionViewControllerDelegate <NSObject>
-(void)groupMemebersSeleted:(NSArray<NSString*>*)selectedMemberIds;
@end

@interface GroupMemberVideoChatSelectionViewController : GGTalkBaseViewController
@property(nonatomic, strong)id<IOrayGroup> selectedGroup;
@property(nonatomic, weak)id<GroupMemberVideoChatSelectionViewControllerDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
