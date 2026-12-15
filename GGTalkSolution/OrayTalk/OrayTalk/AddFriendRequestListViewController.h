//
//  AddFriendRequestListViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/9/23.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
#import "OrayTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN
@class AddFriendRequestTableViewCell;
@protocol AddFriendRequestTableViewCellDelegate<NSObject>
-(void)acceptButtonTouchedFromCell:(AddFriendRequestTableViewCell*)cell;
-(void)rejectButtonTouchedFromCell:(AddFriendRequestTableViewCell*)cell;
-(void)headImageViewTouched:(id<IOrayTalkUser>)user;
@end
@interface AddFriendRequestTableViewCell: UITableViewCell
@property(nonatomic, strong)AddFriendRequest* requestModel;
@property(nonatomic, weak)id<AddFriendRequestTableViewCellDelegate> delegate;
@end

@interface AddFriendRequestListViewController : OrayTalkBaseViewController
-(void)listAddFriendRequest:(NSArray<AddFriendRequest*>*)records total:(NSUInteger)totalCount;
@end



NS_ASSUME_NONNULL_END
