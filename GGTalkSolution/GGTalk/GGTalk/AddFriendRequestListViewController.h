//
//  AddFriendRequestListViewController.h

//
//  Created by Lawrence Zhang on 2019/9/23.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkBaseViewController.h"
#import "GGTalkLoginUtility.h"
NS_ASSUME_NONNULL_BEGIN
@class AddFriendRequestTableViewCell;
@protocol AddFriendRequestTableViewCellDelegate<NSObject>
-(void)acceptButtonTouchedFromCell:(AddFriendRequestTableViewCell*)cell;
-(void)rejectButtonTouchedFromCell:(AddFriendRequestTableViewCell*)cell;
-(void)headImageViewTouched:(id<IOrayUser>)user;
@end
@interface AddFriendRequestTableViewCell: UITableViewCell
@property(nonatomic, strong)AddFriendRequest* requestModel;
@property(nonatomic, weak)id<AddFriendRequestTableViewCellDelegate> delegate;
@end

@interface AddFriendRequestListViewController : GGTalkBaseViewController
-(void)listAddFriendRequest:(NSArray<AddFriendRequest*>*)records total:(NSUInteger)totalCount;
@end



NS_ASSUME_NONNULL_END
