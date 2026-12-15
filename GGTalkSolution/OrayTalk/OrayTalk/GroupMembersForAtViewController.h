//
//  GroupMembersForAtViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/9/30.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
#import "OrayTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN
@class GroupMembersForAtTableViewCell;
@protocol GroupMembersForAtTableViewCellDelegate<NSObject>
-(void)selectButtonTouchedToSelectionStatus:(BOOL)targetSelectionStatus tableViewCell:(GroupMembersForAtTableViewCell*)cell;
@end
@interface GroupMembersForAtTableViewCell: UITableViewCell
@property(nonatomic, weak)id<GroupMembersForAtTableViewCellDelegate> delegate;
-(void)setModel:(id)modelValue selectedStatus:(BOOL)status;
@property(nonatomic, readonly, strong)id dataModel;
@end
@interface GroupMembersForAtViewController : OrayTalkBaseViewController
@property(nonatomic, strong)id<IOrayTalkGroup> currentGroup;
@property(nonatomic, strong)void(^atMemberSelectedBlock)(NSArray<NSString*>* selectedAtMemeberList);
@end

NS_ASSUME_NONNULL_END
