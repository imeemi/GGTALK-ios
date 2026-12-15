//
//  AddFriendRequestListViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2019/9/23.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import "AddFriendRequestListViewController.h"
#import "OrayTalkLoginUtility.h"
#import "ApplyFriendViewController.h"
@interface AddFriendRequestTableViewCell()
{
    UIImageView* headImageView;
    UILabel* userNameLabel;
    UILabel* commentLabel;
    UIButton *acceptButton;
    UIButton* rejectButton;
    UILabel* statusLabel;
    AddFriendRequest* _requestMode;
    id<IOrayTalkUser> shownUser;
    UITapGestureRecognizer *headImageViewTap;
}
@end
@implementation AddFriendRequestTableViewCell
-(id)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier
{
    if(self = [super initWithStyle:style reuseIdentifier:reuseIdentifier])
    {
        headImageView = [[UIImageView alloc]init];
        headImageView.userInteractionEnabled = YES;
     
        userNameLabel = [[UILabel alloc]init];
        commentLabel = [[UILabel alloc]init];
        acceptButton = [UIButton buttonWithType:UIButtonTypeCustom];
        rejectButton = [UIButton buttonWithType:UIButtonTypeCustom];
        statusLabel = [[UILabel alloc]init];
        [acceptButton setTitle:@"同意" forState:UIControlStateNormal];
        acceptButton.layer.cornerRadius = 5;
        acceptButton.backgroundColor = UIColor.greenColor;
        
        [rejectButton setTitle:@"拒绝" forState:UIControlStateNormal];
        rejectButton.layer.cornerRadius = 5;
        rejectButton.backgroundColor = UIColor.redColor;
        
        statusLabel.font = [UIFont systemFontOfSize:15];
        statusLabel.textColor = UIColor.lightGrayColor;
        
        commentLabel.font = [UIFont systemFontOfSize:13];
        commentLabel.textColor = UIColor.lightGrayColor;
        [self.contentView addSubview:headImageView];
        [self.contentView addSubview:userNameLabel];
        [self.contentView addSubview:commentLabel];
        [self.contentView addSubview:acceptButton];
        [self.contentView addSubview:rejectButton];
        [self.contentView addSubview:statusLabel];
        
        [acceptButton addTarget:self action:@selector(acceptButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
        [rejectButton addTarget:self action:@selector(rejectButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    }
    return self;
}

-(void)acceptButtonTouched:(id)sender
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(acceptButtonTouchedFromCell:)])
    {
        [self.delegate acceptButtonTouchedFromCell:self];
    }
}

-(void)rejectButtonTouched:(id)sender
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(rejectButtonTouchedFromCell:)])
    {
        [self.delegate rejectButtonTouchedFromCell:self];
    }
}

-(void)headImageViewTaped:(UITapGestureRecognizer* )tap{
   
    if (self.delegate != nil && [self.delegate respondsToSelector:@selector(headImageViewTouched:)]) {
        [self.delegate headImageViewTouched:shownUser];
    }
}

-(void)setRequestModel:(AddFriendRequest *)model
{
    _requestMode = model;
    id<IOrayTalkUser> requestUser = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:model.requesterId];
    id<IOrayTalkUser> accepterUser = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:model.accepterId];
    if([requestUser.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
    {
        headImageView.image = [GlobalResourceManager getHeadImageByUser:accepterUser];
        shownUser = accepterUser;
    }
    else
    {
        headImageView.image = [GlobalResourceManager getHeadImageByUser:requestUser];
        shownUser = requestUser;
    }
    [headImageView mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(self.contentView.mas_left).mas_offset(15);
        maker.centerY.mas_equalTo(self.contentView.mas_centerY);
        maker.width.height.mas_equalTo(45);
    }];
    headImageView.layer.cornerRadius = 22.5f;
    headImageView.layer.masksToBounds = YES;
    
    if(model.state == 0)
    {
        if([requestUser.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
        {
            statusLabel.hidden = NO;
            acceptButton.hidden = YES;
            rejectButton.hidden = YES;
            statusLabel.text = @"已发送";
            [statusLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.right.mas_equalTo(self.contentView).mas_offset(-10);
                maker.centerY.mas_equalTo(self.contentView);
                maker.height.mas_equalTo(15);
                maker.width.mas_equalTo(60);
            }];
        }
        else
        {
            statusLabel.hidden = YES;
            acceptButton.hidden = NO;
            rejectButton.hidden = NO;
            [acceptButton mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.right.mas_equalTo(self.contentView.mas_right).mas_offset(-5);
                maker.centerY.mas_equalTo(self.contentView.mas_centerY);
                maker.height.mas_equalTo(30);
                maker.width.mas_equalTo(60);
            }];
            
            [rejectButton mas_remakeConstraints:^(MASConstraintMaker* maker){
                maker.right.mas_equalTo(acceptButton.mas_left).mas_offset(-5);
                maker.centerY.mas_equalTo(self.contentView.mas_centerY);
                maker.height.mas_equalTo(30);
                maker.width.mas_equalTo(60);
            }];
        }
    }
    else
    {
        
        acceptButton.hidden = YES;
        rejectButton.hidden = YES;
        statusLabel.hidden = NO;
        if(model.state == 1)
        {
            if([model.requesterId isEqualToString:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID]) {
                statusLabel.text = @"已同意";
            }
            else {
                statusLabel.text = @"已通过";
            }
            
            
        }
        else
        {
            if([model.requesterId isEqualToString:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID]) {
                statusLabel.text = @"已拒绝";
            }
            else {
                statusLabel.text = @"被拒绝";
            }
            
            
        }
        
        if ([OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache.currentUser isFriend:shownUser.ID]) {
            if (headImageViewTap != nil && [headImageView.gestureRecognizers containsObject: headImageViewTap]) {
                [headImageView removeGestureRecognizer:headImageViewTap];
            }
        }
        else {
            if (headImageViewTap == nil) {
                headImageViewTap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(headImageViewTaped:)];
            }
            if (![headImageView.gestureRecognizers containsObject:headImageViewTap]) {
                [headImageView addGestureRecognizer:headImageViewTap];
            }
        }
        [statusLabel mas_remakeConstraints:^(MASConstraintMaker *maker){
            maker.right.mas_equalTo(self.contentView).mas_offset(-10);
            maker.centerY.mas_equalTo(self.contentView);
            maker.height.mas_equalTo(15);
            maker.width.mas_equalTo(60);
        }];
        
    }

    if([requestUser.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
    {
        userNameLabel.text = accepterUser.name;
    }
    else
    {
        userNameLabel.text = requestUser.name;
    }
    userNameLabel.font = [UIFont systemFontOfSize:14];
    userNameLabel.textColor = RGBCOLOR(34, 34, 34);
    
    [userNameLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(headImageView.mas_right).mas_offset(10);
        maker.top.mas_equalTo(headImageView.mas_top);
        maker.height.mas_equalTo(15);
        if(rejectButton.hidden == NO)
        {
            maker.right.mas_equalTo(rejectButton.mas_left).mas_offset(-5);
        }
        else
        {
            maker.right.mas_equalTo(statusLabel.mas_left).mas_offset(-5);
        }
    }];
    if(model.comment == nil || [model.comment isEqualToString:@""]) commentLabel.text = @"无";
    else commentLabel.text = model.comment;
    
    [commentLabel mas_remakeConstraints:^(MASConstraintMaker* maker){
        maker.left.mas_equalTo(userNameLabel.mas_left);
        maker.right.mas_equalTo(userNameLabel.mas_right);
        maker.bottom.mas_equalTo(headImageView.mas_bottom);
        maker.height.mas_equalTo(13);
    }];
    
}

-(AddFriendRequest*)requestModel
{
    return _requestMode;
}
@end

@interface AddFriendRequestListViewController ()<UITableViewDelegate, UITableViewDataSource, AddFriendRequestTableViewCellDelegate>
{
    UITableView* tableView;
    NSArray<AddFriendRequest*>* requestRecords;
    dispatch_semaphore_t _semaphore;
}
@end

@implementation AddFriendRequestListViewController

-(void)orayTalkViewDidLoad
{
    _semaphore = dispatch_semaphore_create(1);
    
    self.title = @"好友通知";
    tableView = [[UITableView alloc]init];
    tableView.delegate = self;
    tableView.dataSource = self;
    [self.view addSubview:tableView];
    tableView.allowsSelection = NO;
    tableView.separatorInset = UIEdgeInsetsMake(0, 70, 0, 15);
    [tableView mas_makeConstraints:^(MASConstraintMaker* maker){
        maker.top.right.bottom.left.mas_equalTo(self.view);
    }];
    tableView.tableFooterView = [[UIView alloc]init];
    dispatch_semaphore_wait(_semaphore, DISPATCH_TIME_FOREVER);
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter getAddFriendPage];
}

-(void)headImageViewTouched:(id<IOrayTalkUser>)user {
    ApplyFriendViewController* vc = [[ApplyFriendViewController alloc]init];
    vc.selectedUser = user;
    [self.navigationController pushViewController:vc animated:YES];
}
-(void)listAddFriendRequest:(NSArray<AddFriendRequest*>*)records total:(NSUInteger)totalCount
{
    
    requestRecords = records;
    
    [tableView reloadData];
    dispatch_semaphore_signal(_semaphore);
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    if(requestRecords) return requestRecords.count;
    else return  0;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    return 70;
}

-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString* addRequestCellIdentifier = @"addRequestCellIdentifier";
    AddFriendRequestTableViewCell* cell = [tableView dequeueReusableCellWithIdentifier:addRequestCellIdentifier];
    if(!cell)
    {
        cell = [[AddFriendRequestTableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:addRequestCellIdentifier];
        
    }
    cell.requestModel = [requestRecords objectAtIndex:indexPath.row];
    
    cell.delegate = self;
    
    return cell;
}

-(void)acceptButtonTouchedFromCell:(AddFriendRequestTableViewCell *)cell
{
    dispatch_semaphore_wait(_semaphore, DISPATCH_TIME_FOREVER);
    NSIndexPath *indexPath = [tableView indexPathForCell:cell];
    AddFriendRequest* request = [requestRecords objectAtIndex:indexPath.row];
    
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter handleAddFriendRequestFromRequestId:request.requesterId accepterId:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID accepterCatalogName:FunctionOptions.defaultFriendCatalog requesterCatalogName:request.requesterCatalogName agreeFlag:YES];
    request.state = 1;
    
    id<IOrayTalkUser> friend = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:request.requesterId];
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache addFriend:friend];
    [OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser addFriendWithFriendId:request.requesterId to:FunctionOptions.defaultFriendCatalog];
    [tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
    dispatch_semaphore_signal(_semaphore);
}

-(void)rejectButtonTouchedFromCell:(AddFriendRequestTableViewCell *)cell
{
    dispatch_semaphore_wait(_semaphore, DISPATCH_TIME_FOREVER);
    NSIndexPath *indexPath = [tableView indexPathForCell:cell];
    AddFriendRequest* request = [requestRecords objectAtIndex:indexPath.row];
    
    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter handleAddFriendRequestFromRequestId:request.requesterId accepterId:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID accepterCatalogName:@"" requesterCatalogName:request.requesterCatalogName agreeFlag:NO];
    request.state = 2;
    [tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationNone];
    dispatch_semaphore_signal(_semaphore);
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
