//
//  UserDetailViewController.m
//  OrayTalk
//
//  Created by Lawrence Zhang on 2018/4/23.
//  Copyright © 2018 Ping Zhang. All rights reserved.
//

#import "UserDetailViewController.h"
#import <Masonry/Masonry.h>
#import "OrayTalkLoginUtility.h"
#import "UIViewController+XPModal.h"
#import "ModifyUserCommentViewController.h"
#import "AddFriendRequestViewController.h"
#import "OrayTalkLoginUtility.h"
@interface UserDetailViewController ()<UITableViewDelegate, UITableViewDataSource, UITextViewDelegate, ModifyUserCommenctDelegate>
{
    UITableView* _tableView;
    CGFloat keyboardHeight;
    ModifyUserCommentViewController *vc;
    CGRect originRect;
    UITextView* commentNameTextView;
}
@end

@implementation UserDetailViewController
@synthesize unitInfo;
@synthesize readonlyFlag;
@synthesize delegate;
-(void)confirmOrCancelButtonTouched:(id)button confirmed:(BOOL)flag commentName:(NSString *)commentName
{
    if(flag)
    {
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter changeUnitCommentName:self.unitInfo.ID commentName:commentName];
        NSMutableAttributedString *att = [[NSMutableAttributedString alloc]initWithString:commentName];
        [att setAttributes:@{NSForegroundColorAttributeName:[UIColor blueColor],NSFontAttributeName:[UIFont systemFontOfSize:14]} range:NSMakeRange(0, att.length)];
        [att addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleSingle] range:NSMakeRange(0, att.length)];
       
        [att addAttribute:NSLinkAttributeName value:commentName range:NSMakeRange(0, att.length)];
        commentNameTextView.attributedText = att;
    }
    
    [self dismissViewControllerAnimated:YES completion:nil];
    
    
}

-(void)keyboardWillHidden:(NSNotification*)notify{
    
    if(keyboardHeight > 0)
    {
        double duration = [[notify.userInfo objectForKey:UIKeyboardAnimationDurationUserInfoKey] doubleValue];
        
        //视图下沉恢复原状
        [UIView animateWithDuration:duration animations:^{
            [self->vc.view mas_updateConstraints:^(MASConstraintMaker *maker){
                maker.top.mas_equalTo(self->originRect.origin.y);
                maker.left.mas_equalTo(self->originRect.origin.x);
                maker.width.mas_equalTo(self->originRect.size.width);
                maker.height.mas_equalTo(self->originRect.size.height);
            }];
            
            [self.view layoutIfNeeded];
            
        }];
    }
    
    keyboardHeight = 0;
}

-(void)orayTalkViewWillAppear:(BOOL)animated
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
    // 监听键盘即将消失的事件. UIKeyboardWillHideNotification
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHidden:) name:UIKeyboardWillHideNotification object:nil];
}

-(void)orayTalkViewWillDisappear:(BOOL)animated
{
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
}

- (void) keyboardWillShow:(NSNotification *)notify {
    NSDictionary *userInfo = [notify userInfo];
    CGRect rect = [userInfo[UIKeyboardFrameBeginUserInfoKey] CGRectValue];
    CGRect textFrame = [self.view convertRect:vc.text.frame fromView:vc.view];
    keyboardHeight = CGRectGetHeight(rect)-(CGRectGetHeight(self.view.frame)-textFrame.origin.y-CGRectGetHeight(textFrame));
    CGFloat keyboardDuration = [userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    originRect = vc.view.frame;
    //判断视图是否被键盘遮挡住了
    if (keyboardHeight>0) {
        [UIView animateWithDuration:keyboardDuration animations:^{
            [vc.view mas_updateConstraints:^(MASConstraintMaker *maker){
                maker.top.mas_equalTo(originRect.origin.y-keyboardHeight - 10);
                maker.left.mas_equalTo(originRect.origin.x);
                maker.width.mas_equalTo(originRect.size.width);
                maker.height.mas_equalTo(originRect.size.height);
            }];
            [self.view layoutIfNeeded];
        }];
    }
}
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    
    return 8;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if(indexPath.row == 0) return 180;
    else if(indexPath.row == 1) return 50;
        
    
    return 50;
}

-(UITableViewCell*)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell* cell = [[UITableViewCell alloc]init];
    if(indexPath.row == 0)
    {
        UIImageView* headerImageView = [[UIImageView alloc]init];
        [cell.contentView addSubview:headerImageView];
        headerImageView.image = [GlobalResourceManager getHeadImageByUnit:self.unitInfo];
        [headerImageView mas_makeConstraints:^(MASConstraintMaker *maker){
            maker.height.width.mas_equalTo(120);
            maker.centerX.centerY.mas_equalTo(cell.contentView);
        }];
        headerImageView.layer.cornerRadius = 60;
        headerImageView.layer.masksToBounds = YES;
        
        if(unitInfo.signature != nil && ![unitInfo.signature isEqualToString:@""])
        {
            UILabel* label = [[UILabel alloc]init];
            label.font = [UIFont systemFontOfSize:10];
            label.textColor = UIColor.lightGrayColor;
            label.text = unitInfo.signature;
            
            [cell.contentView addSubview:label];
            label.numberOfLines = 0;
            [label mas_makeConstraints:^(MASConstraintMaker *maker){
                maker.centerX.mas_equalTo(cell.contentView);
                maker.top.mas_equalTo(headerImageView.mas_bottom).offset(10);
            }];
            [label setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        }
    }
    else if(indexPath.row == 1)
    {
        UILabel* accountLabel = [[UILabel alloc]init];
        accountLabel.text = @"账号:";
        accountLabel.font = [UIFont systemFontOfSize:14];
        [cell.contentView addSubview:accountLabel];
        [accountLabel mas_makeConstraints:^(MASConstraintMaker *maker){
            maker.top.mas_equalTo(cell.contentView).offset(10);
            maker.left.mas_equalTo(cell.contentView).offset(30);
            maker.bottom.mas_equalTo(cell.contentView).offset(-10);
        }];
        [accountLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        
        UILabel* account = [[UILabel alloc]init];
        account.text = self.unitInfo.ID;
        account.font = [UIFont systemFontOfSize:14];
        [cell.contentView addSubview:account];
        [account mas_makeConstraints:^(MASConstraintMaker *maker){
            maker.top.mas_equalTo(cell.contentView).offset(10);
            maker.bottom.mas_equalTo(cell.contentView).offset(-10);
            maker.left.mas_equalTo(accountLabel.mas_right).offset(20);
        }];
        [account setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    }
    else if(indexPath.row == 2)
    {
        UILabel *nameLabel = [[UILabel alloc]init];
        nameLabel.text = @"姓名:";
        nameLabel.font = [UIFont systemFontOfSize:14];
        [cell.contentView addSubview:nameLabel];
        [nameLabel mas_makeConstraints:^(MASConstraintMaker *maker){
            maker.top.mas_equalTo(cell.contentView).offset(10);
            maker.left.mas_equalTo(cell.contentView).offset(30);
            maker.bottom.mas_equalTo(cell.contentView).offset(-10);
        }];
        [nameLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        
        UILabel *name = [[UILabel alloc]init];
        name.text = self.unitInfo.name;
        name.font = [UIFont systemFontOfSize:14];
        [cell.contentView addSubview:name];
        [name mas_makeConstraints:^(MASConstraintMaker *maker){
            maker.top.mas_equalTo(cell.contentView).offset(10);
            maker.bottom.mas_equalTo(cell.contentView).offset(-10);
            maker.left.mas_equalTo(nameLabel.mas_right).offset(20);
        }];
        [name setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    }
    else if(indexPath.row == 3)
    {
        UILabel *commentLabel = [[UILabel alloc]init];
        commentLabel.text = @"备注:";
        commentLabel.font = [UIFont systemFontOfSize:14];
        [cell.contentView addSubview:commentLabel];
        [commentLabel mas_makeConstraints:^(MASConstraintMaker *maker){
            maker.top.mas_equalTo(cell.contentView).offset(10);
            maker.left.mas_equalTo(cell.contentView).offset(30);
            maker.bottom.mas_equalTo(cell.contentView).offset(-10);
        }];
        [commentLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        
        
        if(self.readonlyFlag == YES)
        {
            UILabel* commentNameLabel= [[UILabel alloc]init];
            commentNameLabel.font = [UIFont systemFontOfSize:14];
            commentNameLabel.text = unitInfo.commentName == nil ? @"" : unitInfo.commentName;
            [cell.contentView addSubview:commentNameLabel];
            [commentNameLabel mas_makeConstraints:^(MASConstraintMaker *maker){
                maker.top.mas_equalTo(cell.contentView).offset(10);
                maker.bottom.mas_equalTo(cell.contentView).offset(-10);
                maker.left.mas_equalTo(commentLabel.mas_right).offset(20);
            }];
            [commentNameLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        }
        else
        {
            commentNameTextView = [[UITextView alloc]init];
            commentNameTextView.delegate = self;
            commentNameTextView.editable = NO;
            commentNameTextView.scrollEnabled = NO;
            NSMutableAttributedString *att = nil;
            if (unitInfo.commentName && ![unitInfo.commentName isEqualToString:@""]) {
                att = [[NSMutableAttributedString alloc]initWithString:unitInfo.commentName];
            }
            else
            {
                att = [[NSMutableAttributedString alloc]initWithString:@"添加备注"];
            }
            
            
            [att setAttributes:@{NSForegroundColorAttributeName:[UIColor blueColor],NSFontAttributeName:[UIFont systemFontOfSize:14]} range:NSMakeRange(0, att.length)];
            [att addAttribute:NSUnderlineStyleAttributeName value:[NSNumber numberWithInteger:NSUnderlineStyleSingle] range:NSMakeRange(0, att.length)];
            if(unitInfo.commentName && ![unitInfo.commentName isEqualToString:@""])
                [att addAttribute:NSLinkAttributeName value:unitInfo.commentName range:NSMakeRange(0, att.length)];
            else
                [att addAttribute:NSLinkAttributeName value:@"添加备注" range:NSMakeRange(0, att.length)];
            commentNameTextView.attributedText = att;
            [cell.contentView addSubview:commentNameTextView];
            [commentNameTextView mas_makeConstraints:^(MASConstraintMaker *maker){
                maker.top.mas_equalTo(cell.contentView).offset(10);
                maker.bottom.mas_equalTo(cell.contentView).offset(-10);
                maker.left.mas_equalTo(commentLabel.mas_right).offset(20);
            }];
        }
    }
    else if(indexPath.row == 4)
    {
        UILabel *departLabel = [[UILabel alloc]init];
        departLabel.text = @"部门:";
        departLabel.font = [UIFont systemFontOfSize:14];
        [cell.contentView addSubview:departLabel];
        [departLabel mas_makeConstraints:^(MASConstraintMaker *maker){
            maker.top.mas_equalTo(cell.contentView).offset(10);
            maker.left.mas_equalTo(cell.contentView).offset(30);
            maker.bottom.mas_equalTo(cell.contentView).offset(-10);
        }];
        
        if(unitInfo.orgId != nil)
        {
            UILabel *depart = [[UILabel alloc]init];
            depart.text = [OrayTalkLoginUtility.sharedInstance.clientClobalCache.organizationManager getOrgFullNameByID:unitInfo.orgId];
            depart.font = [UIFont systemFontOfSize:14];
            [cell.contentView addSubview:depart];
            [depart mas_makeConstraints:^(MASConstraintMaker *maker){
                maker.top.mas_equalTo(cell.contentView).offset(10);
                maker.bottom.mas_equalTo(cell.contentView).offset(-10);
                maker.left.mas_equalTo(departLabel.mas_right).offset(20);
            }];
            [depart setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        }
    }
    else if(indexPath.row == 5)
    {
        UILabel *registerLabel = [[UILabel alloc]init];
        registerLabel.text = @"注册:";
        registerLabel.font = [UIFont systemFontOfSize:14];
        [cell.contentView addSubview:registerLabel];
        [registerLabel mas_makeConstraints:^(MASConstraintMaker* maker){
            maker.top.mas_equalTo(cell.contentView).offset(10);
            maker.left.mas_equalTo(cell.contentView).offset(30);
            maker.bottom.mas_equalTo(cell.contentView).offset(-10);
        }];
        
        OrayTalkUserEntity* userEntity = (OrayTalkUserEntity*)self.unitInfo;
        if(userEntity.createTime != nil)
        {
            UILabel* regist = [[UILabel alloc]init];
            NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
            //设置格式：zzz表示时区
            [dateFormatter setDateFormat:@"yyyy-MM-dd"];
            regist.text = [dateFormatter stringFromDate:userEntity.createTime];
            regist.font = [UIFont systemFontOfSize:14];
            [cell.contentView addSubview:regist];
            [regist mas_makeConstraints:^(MASConstraintMaker* maker){
                maker.top.mas_equalTo(cell.contentView).offset(10);
                maker.bottom.mas_equalTo(cell.contentView).offset(-10);
                maker.left.mas_equalTo(registerLabel.mas_right).offset(20);
            }];
            [regist setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
        }
    }
    else if(indexPath.row == 6)
    {
        UIButton* sendMessageButton = [UIButton buttonWithType:UIButtonTypeCustom];
        sendMessageButton.titleLabel.font = [UIFont systemFontOfSize:14];
        [sendMessageButton setTitle:@"发送消息" forState:UIControlStateNormal];
        sendMessageButton.backgroundColor = [UIColor colorWithRed:90.0f/255 green:142.0f/255 blue:203.0f/255 alpha:1];
        [sendMessageButton setTitleColor:[UIColor greenColor] forState:UIControlStateHighlighted];
        [cell.contentView addSubview:sendMessageButton];
        
        [sendMessageButton mas_makeConstraints:^(MASConstraintMaker *maker){
            maker.top.left.mas_equalTo(cell.contentView).offset(10);
            maker.right.bottom.mas_equalTo(cell.contentView).offset(-10);
        }];
        sendMessageButton.layer.cornerRadius = 5;
        sendMessageButton.layer.masksToBounds = YES;
        [sendMessageButton addTarget:self action:@selector(sendMessageButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
    }
    else if(indexPath.row == 7)
    {
        if([[OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser getAllFriendList] containsObject:unitInfo.ID])
        {
            UIButton* removeFriendButton = [UIButton buttonWithType:UIButtonTypeCustom];
            removeFriendButton.titleLabel.font = [UIFont systemFontOfSize:14];
            [removeFriendButton setTitle:@"移除好友" forState:UIControlStateNormal];
            removeFriendButton.backgroundColor = [UIColor colorWithRed:90.0f/255 green:142.0f/255 blue:203.0f/255 alpha:1];
            [removeFriendButton setTitleColor:[UIColor greenColor] forState:UIControlStateHighlighted];
            [cell.contentView addSubview:removeFriendButton];
            
            [removeFriendButton mas_makeConstraints:^(MASConstraintMaker *maker){
                maker.top.left.mas_equalTo(cell.contentView).offset(10);
                maker.right.bottom.mas_equalTo(cell.contentView).offset(-10);
            }];
            removeFriendButton.layer.cornerRadius = 5;
            removeFriendButton.layer.masksToBounds = YES;
            [removeFriendButton addTarget:self action:@selector(removeFriendButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
        }
        else
        {
            UIButton* addFriendButton = [UIButton buttonWithType:UIButtonTypeCustom];
            addFriendButton.titleLabel.font = [UIFont systemFontOfSize:14];
            [addFriendButton setTitle:@"添加好友" forState:UIControlStateNormal];
            addFriendButton.backgroundColor = [UIColor colorWithRed:90.0f/255 green:142.0f/255 blue:203.0f/255 alpha:1];
            [addFriendButton setTitleColor:[UIColor greenColor] forState:UIControlStateHighlighted];
            [cell.contentView addSubview:addFriendButton];
            
            [addFriendButton mas_makeConstraints:^(MASConstraintMaker *maker){
                maker.top.left.mas_equalTo(cell.contentView).offset(10);
                maker.right.bottom.mas_equalTo(cell.contentView).offset(-10);
            }];
            addFriendButton.layer.cornerRadius = 5;
            addFriendButton.layer.masksToBounds = YES;
            [addFriendButton addTarget:self action:@selector(addFriendButtonTouched:) forControlEvents:UIControlEventTouchUpInside];
        }
    }
    
    return cell;
}

-(void)removeFriendButtonTouched:(id)sender
{
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:@"提示" message:@"要删除这个好友么?" preferredStyle:UIAlertControllerStyleAlert];
    
    UIAlertAction* cancleAction = [UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction* confirmAction = [UIAlertAction actionWithTitle:@"确定" style:UIAlertActionStyleDefault handler:
                                    ^(UIAlertAction* action){
                                        if(OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.userStatus == OrayTalkUserStatusOffline)
                                        {
                                            [self showDetailedMsg:@"当前是离线状态" title:@"消息"
                                                         finished:nil];
                                            return;
                                        }
                                        if([unitInfo.ID isEqualToString:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser.ID])
                                        {
                                            [self showDetailedMsg:@"不能移除自己" title:@"消息"
                                                         finished:nil];
                                            return;
                                        }
                                        if(self.delegate && [self.delegate respondsToSelector:@selector(removeUnitTouched:)])
                                        {
                                            [self showProcessingView];
                                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^(){
                                                    if([self.delegate removeUnitTouched:self.unitInfo])
                                                    {
                                                        [OrayTalkLoginUtility executeToUpdateUI:^{
                                                            [self hideProcessingView];
                                                            [self showDetailedMsg:@"删除成功" title:@"消息" finished:^{
                                                                 [self.navigationController popViewControllerAnimated:YES];
                                                            }];
                                                           
                                                        }];
                                                        
                                                    }
                                                    else
                                                    {
                                                        [OrayTalkLoginUtility executeToUpdateUI:^{
                                                            [self hideProcessingView];
                                                            [self showDetailedMsg:@"删除失败,请联系管理员" title:@"消息" finished:^{
                                                                [self.navigationController popViewControllerAnimated:YES];
                                                            }];
                                                        }];
                                                    }
                                            
                                            
                                            });
                                        }
                                        
                                    }];
    [alert addAction:cancleAction];
    [alert addAction:confirmAction];
    [self presentViewController:alert animated:YES completion:nil];
}

-(void)addFriendButtonTouched:(id)sender
{
    AddFriendRequestViewController* vc = [[AddFriendRequestViewController alloc]init];
    vc.targetUser = self.unitInfo;
   // vc.popToViewController = se;
    [self.navigationController pushViewController:vc animated:YES];
    
}

-(void)sendMessageButtonTouched:(id)sender
{
    if (self.delegate && [self.delegate respondsToSelector:@selector(sendMessageButtonTouched:)]) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [self.delegate sendMessageButtonTouched:self.unitInfo];
        });
        
    }
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    [self initUserInfoView];
    _tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
    
   
}

-(BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange{
    
    XPModalConfiguration *configuration = [XPModalConfiguration defaultConfiguration];
    configuration.direction = XPModalDirectionCenter;
    CGSize contentSize = CGSizeMake(300, 80.0);

    vc = [[ModifyUserCommentViewController alloc] init];
    vc.modifyUserCommentDelegate = self;
    vc.unitInfo = self.unitInfo;
    vc.view.backgroundColor = [UIColor whiteColor];
    [self presentModalWithViewController:vc contentSize:contentSize configuration:configuration completion:nil];
    return YES;
}

-(void)initUserInfoView
{
    _tableView = [[UITableView alloc]init];
    _tableView.dataSource = self;
    _tableView.delegate = self;
    _tableView.allowsSelection = NO;
    [self.view addSubview:_tableView];
    [_tableView mas_makeConstraints:^(MASConstraintMaker *maker){
        maker.top.left.bottom.right.mas_equalTo(self.view);
        //maker.top.mas_equalTo(self.mas_topLayoutGuideBottom);
    }];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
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
